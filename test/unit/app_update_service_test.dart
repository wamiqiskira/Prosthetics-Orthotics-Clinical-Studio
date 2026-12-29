import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:po_clinical_studio/core/services/app_update_service.dart';

void main() {
  group('AppVersionComparator', () {
    test(
      'compares major, minor, patch, and prerelease segments accurately',
      () {
        expect(
          AppVersionComparator.compare('1.7.0-beta.1', '1.6.0-beta.1'),
          greaterThan(0),
        );
        expect(
          AppVersionComparator.compare('1.7.0', '1.7.0-beta.1'),
          greaterThan(0),
        );
        expect(
          AppVersionComparator.compare('1.7.0-beta.2', '1.7.0-beta.1'),
          greaterThan(0),
        );
        expect(
          AppVersionComparator.compare('v1.7.0-beta.1', '1.7.0-beta.1'),
          0,
        );
        expect(
          AppVersionComparator.compare('1.6.0-beta.1', '1.7.0-beta.1'),
          lessThan(0),
        );
        expect(
          AppVersionComparator.isNewer('v1.7.0-beta.1', '1.6.0-beta.1'),
          isTrue,
        );
        expect(
          AppVersionComparator.isNewer('1.6.0-beta.1', '1.7.0-beta.1'),
          isFalse,
        );
      },
    );
  });

  group('AppUpdateInfo.fromGitHubReleaseJson', () {
    test('extracts signed APK asset and GitHub sha256 digest', () {
      final Map<String, Object?> payload = <String, Object?>{
        'tag_name': 'v1.7.0-beta.1',
        'name': 'P&O Clinical Studio v1.7.0-beta.1',
        'body': 'Release notes',
        'html_url':
            'https://github.com/wamiqiskira/STUMP/releases/tag/v1.7.0-beta.1',
        'prerelease': true,
        'draft': false,
        'published_at': '2026-12-29T10:00:00Z',
        'assets': <Object?>[
          <String, Object?>{
            'name': 'po-clinical-studio-v1.7.0-beta.1-signed-cloud-release.apk',
            'size': 82345678,
            'browser_download_url':
                'https://github.com/wamiqiskira/STUMP/releases/download/v1.7.0-beta.1/po-clinical-studio-v1.7.0-beta.1-signed-cloud-release.apk',
            'digest':
                'sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
          },
        ],
      };

      final AppUpdateInfo? info = AppUpdateInfo.fromGitHubReleaseJson(payload);
      expect(info, isNotNull);
      expect(info!.version, '1.7.0-beta.1');
      expect(info.apkSizeBytes, 82345678);
      expect(
        info.expectedSha256,
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
      );
    });

    test(
      'falls back to SHA-256 in release body when asset digest is absent',
      () {
        const String hash =
            'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
        final Map<String, Object?> payload = <String, Object?>{
          'tag_name': 'v1.8.0',
          'body': 'SHA-256: `$hash`',
          'draft': false,
          'assets': <Object?>[
            <String, Object?>{
              'name': 'po-clinical-studio-v1.8.0-signed-cloud-release.apk',
              'size': 1024,
              'browser_download_url': 'https://example.org/app.apk',
            },
          ],
        };

        final AppUpdateInfo? info = AppUpdateInfo.fromGitHubReleaseJson(
          payload,
        );
        expect(info, isNotNull);
        expect(info!.expectedSha256, hash);
      },
    );
  });

  group('AppUpdateService.downloadAndVerifyApk', () {
    late HttpServer server;
    late Directory tempDir;
    final List<int> validBytes = List<int>.generate(4096, (int i) => i % 251);
    late String validHash;

    setUp(() async {
      validHash = sha256.convert(validBytes).toString().toLowerCase();
      tempDir = await Directory.systemTemp.createTemp('po_updater_test_');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((HttpRequest req) async {
        if (req.uri.path == '/valid.apk') {
          req.response.statusCode = HttpStatus.ok;
          req.response.contentLength = validBytes.length;
          req.response.add(validBytes);
        } else if (req.uri.path == '/corrupt.apk') {
          final List<int> corrupted = List<int>.from(validBytes);
          corrupted[512] ^= 0xFF; // flip 1 byte — exact same size!
          req.response.statusCode = HttpStatus.ok;
          req.response.contentLength = corrupted.length;
          req.response.add(corrupted);
        } else {
          req.response.statusCode = HttpStatus.notFound;
        }
        await req.response.close();
      });
    });

    tearDown(() async {
      await server.close(force: true);
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('accepts intact APK matching size and SHA-256', () async {
      final AppUpdateService service = AppUpdateService();
      final AppUpdateInfo info = AppUpdateInfo(
        tagName: 'v9.9.9',
        version: '9.9.9',
        title: 'Test Release',
        releaseNotes: '',
        htmlUrl: '',
        apkName: 'test-release.apk',
        apkDownloadUrl: 'http://127.0.0.1:${server.port}/valid.apk',
        apkSizeBytes: validBytes.length,
        expectedSha256: validHash,
      );

      final File downloaded = await service.downloadAndVerifyApk(
        info,
        targetDirOverride: tempDir,
      );
      expect(downloaded.existsSync(), isTrue);
      expect(await downloaded.length(), validBytes.length);
    });

    test('rejects and deletes same-size APK corrupted in transit', () async {
      final AppUpdateService service = AppUpdateService();
      final AppUpdateInfo info = AppUpdateInfo(
        tagName: 'v9.9.9',
        version: '9.9.9',
        title: 'Test Release',
        releaseNotes: '',
        htmlUrl: '',
        apkName: 'corrupt-release.apk',
        apkDownloadUrl: 'http://127.0.0.1:${server.port}/corrupt.apk',
        apkSizeBytes: validBytes.length,
        expectedSha256: validHash,
      );

      await expectLater(
        service.downloadAndVerifyApk(info, targetDirOverride: tempDir),
        throwsA(
          isA<StateError>().having(
            (StateError e) => e.message,
            'message',
            contains('SHA-256'),
          ),
        ),
      );
      final File target = File(
        '${tempDir.path}${Platform.pathSeparator}updates${Platform.pathSeparator}corrupt-release.apk',
      );
      expect(target.existsSync(), isFalse);
    });
  });
}
