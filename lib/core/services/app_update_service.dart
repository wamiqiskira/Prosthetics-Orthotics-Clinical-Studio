import 'dart:async' show unawaited;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';
import 'resilient_http_client.dart';

/// Semantic + prerelease version comparator supporting `v1.7.0-beta.1`, `1.7.0`, etc.
class AppVersionComparator {
  AppVersionComparator._();

  static final RegExp _pattern = RegExp(
    r'^v?(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?(?:\+.*)?$',
  );

  /// Returns `> 0` if [a] is newer than [b], `0` if equal, `< 0` if older.
  static int compare(String a, String b) {
    final RegExpMatch? ma = _pattern.firstMatch(a.trim());
    final RegExpMatch? mb = _pattern.firstMatch(b.trim());
    if (ma == null || mb == null) {
      return a.trim().compareTo(b.trim());
    }
    for (int i = 1; i <= 3; i++) {
      final int va = int.parse(ma.group(i)!);
      final int vb = int.parse(mb.group(i)!);
      if (va != vb) return va.compareTo(vb);
    }
    final String? pa = ma.group(4);
    final String? pb = mb.group(4);
    if (pa == null && pb == null) return 0;
    if (pa == null) {
      return 1; // Stable release beats prerelease of same core version
    }
    if (pb == null) {
      return -1;
    }

    final List<String> segA = pa.split('.');
    final List<String> segB = pb.split('.');
    final int maxLen = segA.length > segB.length ? segA.length : segB.length;
    for (int i = 0; i < maxLen; i++) {
      if (i >= segA.length) return -1;
      if (i >= segB.length) return 1;
      final int? na = int.tryParse(segA[i]);
      final int? nb = int.tryParse(segB[i]);
      if (na != null && nb != null) {
        if (na != nb) return na.compareTo(nb);
      } else {
        final int cmp = segA[i].compareTo(segB[i]);
        if (cmp != 0) return cmp;
      }
    }
    return 0;
  }

  static bool isNewer(String remoteTag, String currentVersion) =>
      compare(remoteTag, currentVersion) > 0;
}

/// Metadata for a newer P&O Clinical Studio GitHub Release.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.tagName,
    required this.version,
    required this.title,
    required this.releaseNotes,
    required this.apkName,
    required this.apkDownloadUrl,
    required this.apkSizeBytes,
    required this.htmlUrl,
    this.expectedSha256,
  });

  final String tagName;
  final String version;
  final String title;
  final String releaseNotes;
  final String apkName;
  final String apkDownloadUrl;
  final int apkSizeBytes;
  final String htmlUrl;
  final String? expectedSha256;

  String get sizeLabel =>
      apkSizeBytes > 0
          ? '${(apkSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
          : 'APK';

  /// Parses a GitHub Releases API JSON object into [AppUpdateInfo] if it
  /// contains a downloadable `.apk` asset.
  static AppUpdateInfo? fromGitHubReleaseJson(Map<String, Object?> json) {
    final bool isDraft = (json['draft'] as bool?) ?? false;
    if (isDraft) return null;

    final String tag = (json['tag_name'] as String?)?.trim() ?? '';
    if (tag.isEmpty) return null;

    final List<Object?> rawAssets =
        (json['assets'] as List<Object?>?) ?? const <Object?>[];
    Map<String, Object?>? apkAsset;
    for (final Object? item in rawAssets) {
      if (item is Map<String, Object?>) {
        final String name = (item['name'] as String?) ?? '';
        if (name.toLowerCase().endsWith('.apk')) {
          apkAsset = item;
          break;
        }
      }
    }
    if (apkAsset == null) return null;

    final String apkUrl =
        (apkAsset['browser_download_url'] as String?)?.trim() ?? '';
    if (apkUrl.isEmpty) return null;

    final String body = (json['body'] as String?) ?? '';
    String? sha256Hex;
    final String? rawDigest = apkAsset['digest'] as String?;
    if (rawDigest != null && rawDigest.toLowerCase().startsWith('sha256:')) {
      final String candidate = rawDigest.substring(7).trim().toLowerCase();
      if (RegExp(r'^[0-9a-f]{64}$').hasMatch(candidate)) {
        sha256Hex = candidate;
      }
    }
    if (sha256Hex == null && body.isNotEmpty) {
      final RegExpMatch? m =
          RegExp(
            r'APK\s*SHA-?256[^\n`]*`?([0-9a-fA-F]{64})`?',
            caseSensitive: false,
          ).firstMatch(body) ??
          RegExp(
            r'SHA-?256[^\n`]*`?([0-9a-fA-F]{64})`?',
            caseSensitive: false,
          ).firstMatch(body);
      if (m != null) {
        sha256Hex = m.group(1)!.toLowerCase();
      }
    }

    return AppUpdateInfo(
      tagName: tag,
      version: tag.startsWith('v') ? tag.substring(1) : tag,
      title:
          ((json['name'] as String?)?.trim().isNotEmpty ?? false)
              ? (json['name'] as String).trim()
              : tag,
      releaseNotes: body,
      apkName: (apkAsset['name'] as String?) ?? 'po-clinical-studio-$tag.apk',
      apkDownloadUrl: apkUrl,
      apkSizeBytes: (apkAsset['size'] as num?)?.toInt() ?? 0,
      htmlUrl:
          (json['html_url'] as String?) ??
          'https://github.com/wamiqiskira/Prosthetics-Orthotics-Clinical-Studio/releases/tag/$tag',
      expectedSha256: sha256Hex,
    );
  }
}

/// Checks GitHub Releases for newer builds and downloads/verifies APKs via SHA-256.
class AppUpdateService {
  AppUpdateService({
    Dio? dio,
    String releasesEndpoint =
        'https://api.github.com/repos/wamiqiskira/Prosthetics-Orthotics-Clinical-Studio/releases?per_page=5',
  }) : _dio = dio ?? ResilientHttpClient.createDio(),
       _releasesEndpoint = releasesEndpoint;

  static const MethodChannel _channel = MethodChannel(
    'org.poclinicalstudio.app/updater',
  );

  final Dio _dio;
  final String _releasesEndpoint;

  /// Fetches the newest published GitHub Release (including beta prereleases)
  /// and returns it if newer than [currentVersion], else `null`.
  Future<AppUpdateInfo?> checkForUpdate({
    String currentVersion = AppConstants.appVersion,
  }) async {
    final Response<Object?> resp = await _dio.get<Object?>(
      _releasesEndpoint,
      options: Options(
        headers: const <String, String>{
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'PO-Clinical-Studio/${AppConstants.appVersion}',
        },
        receiveTimeout: const Duration(seconds: 12),
        sendTimeout: const Duration(seconds: 10),
      ),
    );
    final Object? data = resp.data;
    if (data is! List<Object?>) return null;

    AppUpdateInfo? best;
    for (final Object? entry in data) {
      if (entry is! Map<String, Object?>) continue;
      final AppUpdateInfo? info = AppUpdateInfo.fromGitHubReleaseJson(entry);
      if (info == null) continue;
      if (!AppVersionComparator.isNewer(info.version, currentVersion)) {
        continue;
      }
      if (best == null ||
          AppVersionComparator.isNewer(info.version, best.version)) {
        best = info;
      }
    }
    return best;
  }

  /// Downloads [info] to a local cache directory, verifies SHA-256 when
  /// available (rejecting corrupted chunks!), and returns the verified [File].
  Future<File> downloadAndVerifyApk(
    AppUpdateInfo info, {
    void Function(int received, int total)? onProgress,
    Directory? targetDirOverride,
  }) async {
    final Directory baseDir =
        targetDirOverride ?? await getTemporaryDirectory();
    final Directory updatesDir = Directory(p.join(baseDir.path, 'updates'));
    if (!updatesDir.existsSync()) {
      await updatesDir.create(recursive: true);
    }

    final String safeName = info.apkName.replaceAll(
      RegExp(r'[^0-9A-Za-z._-]'),
      '_',
    );
    final File dest = File(p.join(updatesDir.path, safeName));
    final File partial = File('${dest.path}.part');
    if (partial.existsSync()) {
      await partial.delete();
    }

    await _dio.download(
      info.apkDownloadUrl,
      partial.path,
      options: Options(
        receiveTimeout: const Duration(minutes: 6),
        followRedirects: true,
      ),
      onReceiveProgress: (int received, int total) {
        final int effectiveTotal = total > 0 ? total : info.apkSizeBytes;
        onProgress?.call(received, effectiveTotal);
      },
    );

    if (info.apkSizeBytes > 0) {
      final int actualBytes = await partial.length();
      if (actualBytes != info.apkSizeBytes) {
        await partial.delete();
        throw StateError(
          'Download incomplete ($actualBytes of ${info.apkSizeBytes} bytes). '
          'Please retry on a stable connection.',
        );
      }
    }

    if (info.expectedSha256 != null && info.expectedSha256!.isNotEmpty) {
      final String actualHash = await computeFileSha256(partial);
      if (actualHash != info.expectedSha256!.toLowerCase()) {
        await partial.delete();
        throw StateError(
          'Downloaded APK failed SHA-256 integrity check (corrupted in transit). '
          'Deleted corrupted file — tap Retry to download cleanly.',
        );
      }
    }

    if (dest.existsSync()) {
      await dest.delete();
    }
    return partial.rename(dest.path);
  }

  /// Launches Android's native package installer for a verified local APK.
  Future<String> launchAndroidInstaller(File apkFile) async {
    if (!Platform.isAndroid) {
      return 'UNSUPPORTED_PLATFORM';
    }
    final String? res = await _channel.invokeMethod<String>(
      'installApk',
      <String, Object?>{'path': apkFile.path},
    );
    return res ?? 'LAUNCHED';
  }

  @visibleForTesting
  static Future<String> computeFileSha256(File file) async {
    final Digest digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }
}

/// Live UI state for auto-update checks and verified APK download/install.
class AppUpdateState {
  const AppUpdateState({
    this.checking = false,
    this.downloading = false,
    this.progress = 0.0,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.availableUpdate,
    this.bannerDismissed = false,
    this.lastCheckedAt,
    this.statusMessage,
    this.errorMessage,
    this.downloadedApkPath,
  });

  final bool checking;
  final bool downloading;
  final double progress;
  final int receivedBytes;
  final int totalBytes;
  final AppUpdateInfo? availableUpdate;
  final bool bannerDismissed;
  final DateTime? lastCheckedAt;
  final String? statusMessage;
  final String? errorMessage;
  final String? downloadedApkPath;

  bool get hasUpdate => availableUpdate != null;

  AppUpdateState copyWith({
    bool? checking,
    bool? downloading,
    double? progress,
    int? receivedBytes,
    int? totalBytes,
    AppUpdateInfo? availableUpdate,
    bool clearUpdate = false,
    bool? bannerDismissed,
    DateTime? lastCheckedAt,
    String? statusMessage,
    bool clearStatus = false,
    String? errorMessage,
    bool clearError = false,
    String? downloadedApkPath,
  }) {
    return AppUpdateState(
      checking: checking ?? this.checking,
      downloading: downloading ?? this.downloading,
      progress: progress ?? this.progress,
      receivedBytes: receivedBytes ?? this.receivedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      availableUpdate:
          clearUpdate ? null : (availableUpdate ?? this.availableUpdate),
      bannerDismissed: bannerDismissed ?? this.bannerDismissed,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      downloadedApkPath: downloadedApkPath ?? this.downloadedApkPath,
    );
  }
}

class AppUpdateController extends StateNotifier<AppUpdateState> {
  AppUpdateController(this._service) : super(const AppUpdateState());

  final AppUpdateService _service;
  bool _autoChecked = false;

  /// Silently checks once per app launch when online (safe no-op if offline).
  void autoCheckOnceIfOnline({required bool isOnline}) {
    if (_autoChecked || !isOnline || state.checking || state.downloading) {
      return;
    }
    _autoChecked = true;
    unawaited(checkForUpdates(silentOnError: true));
  }

  Future<void> checkForUpdates({bool silentOnError = false}) async {
    if (state.checking || state.downloading) return;
    state = state.copyWith(
      checking: true,
      clearError: true,
      statusMessage: 'Checking GitHub Releases...',
    );
    try {
      final AppUpdateInfo? update = await _service.checkForUpdate();
      state = state.copyWith(
        checking: false,
        availableUpdate: update,
        clearUpdate: update == null,
        bannerDismissed: false,
        lastCheckedAt: DateTime.now(),
        statusMessage:
            update == null
                ? 'Up to date (v${AppConstants.appVersion})'
                : 'Update v${update.version} available (${update.sizeLabel})',
      );
    } catch (e) {
      state = state.copyWith(
        checking: false,
        lastCheckedAt: DateTime.now(),
        clearStatus: silentOnError,
        errorMessage: silentOnError ? null : 'Could not check for updates: $e',
      );
    }
  }

  Future<void> downloadAndInstall() async {
    final AppUpdateInfo? info = state.availableUpdate;
    if (info == null || state.downloading) return;
    state = state.copyWith(
      downloading: true,
      progress: 0.0,
      receivedBytes: 0,
      totalBytes: info.apkSizeBytes,
      clearError: true,
      statusMessage: 'Downloading v${info.version} (${info.sizeLabel})...',
    );
    try {
      final File apk = await _service.downloadAndVerifyApk(
        info,
        onProgress: (int received, int total) {
          final double pct = total > 0 ? (received / total).clamp(0.0, 1.0) : 0;
          state = state.copyWith(
            progress: pct,
            receivedBytes: received,
            totalBytes: total,
            statusMessage:
                total > 0
                    ? 'Downloading ${(received / (1024 * 1024)).toStringAsFixed(1)} / ${(total / (1024 * 1024)).toStringAsFixed(1)} MB (${(pct * 100).toStringAsFixed(0)}%)'
                    : 'Downloading ${(received / (1024 * 1024)).toStringAsFixed(1)} MB...',
          );
        },
      );
      state = state.copyWith(
        downloading: false,
        progress: 1.0,
        downloadedApkPath: apk.path,
        statusMessage: 'SHA-256 verified! Launching Android installer...',
      );
      final String installResult = await _service.launchAndroidInstaller(apk);
      if (installResult == 'PERMISSION_REQUIRED') {
        state = state.copyWith(
          statusMessage:
              'Allow "Install unknown apps" for P&O Clinical Studio, then tap Install again.',
        );
      } else if (installResult == 'UNSUPPORTED_PLATFORM') {
        state = state.copyWith(
          statusMessage: 'Verified APK saved to ${apk.path}',
        );
      } else {
        state = state.copyWith(
          statusMessage: 'Installer opened for v${info.version}.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        downloading: false,
        clearStatus: true,
        errorMessage: e.toString(),
      );
    }
  }

  void dismissBanner() {
    state = state.copyWith(bannerDismissed: true);
  }
}

final Provider<AppUpdateService> appUpdateServiceProvider =
    Provider<AppUpdateService>((Ref ref) => AppUpdateService());

final StateNotifierProvider<AppUpdateController, AppUpdateState>
appUpdateControllerProvider =
    StateNotifierProvider<AppUpdateController, AppUpdateState>(
      (Ref ref) => AppUpdateController(ref.watch(appUpdateServiceProvider)),
    );
