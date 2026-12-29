import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// 100% offline loopback HTTP server serving the vendored 3D Anatomy Atlas
/// (`assets/3d/*` — Écorché 634-mesh GLB + Three.js ES modules) on `127.0.0.1`.
///
/// Using an ephemeral loopback port (`127.0.0.1:0`) avoids Android/iOS WebView
/// `file://` CORS restrictions on ES module imports (`<script type="importmap">`)
/// and binary `.glb` fetches while keeping all traffic strictly local to the
/// device with zero internet access required.
class LocalAnatomyAssetServer {
  LocalAnatomyAssetServer._();

  static final LocalAnatomyAssetServer instance = LocalAnatomyAssetServer._();

  static const Set<String> _allowedFiles = <String>{
    'viewer.html',
    'ecorche.meshopt.glb',
    'ecorche.structures.json',
    'three.module.min.js',
    'three.core.min.js',
    'OrbitControls.js',
    'GLTFLoader.js',
    'RoomEnvironment.js',
    'BufferGeometryUtils.js',
    'SkeletonUtils.js',
    'meshopt_decoder.module.js',
  };

  HttpServer? _server;
  Future<Uri>? _starting;
  final Map<String, Uint8List> _cache = <String, Uint8List>{};

  /// Starts the loopback server (idempotent) and returns the viewer entry URL.
  Future<Uri> ensureStarted() {
    if (_server != null) {
      return Future<Uri>.value(
        Uri.parse('http://127.0.0.1:${_server!.port}/viewer.html'),
      );
    }
    return _starting ??= _startInternal();
  }

  Future<Uri> _startInternal() async {
    final HttpServer server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
      shared: false,
    );
    _server = server;
    server.listen(_handleRequest);
    return Uri.parse('http://127.0.0.1:${server.port}/viewer.html');
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      String name = request.uri.path;
      if (name.startsWith('/')) {
        name = name.substring(1);
      }
      if (name.isEmpty) {
        name = 'viewer.html';
      }

      if (!_allowedFiles.contains(name)) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }

      Uint8List? bytes = _cache[name];
      if (bytes == null) {
        final ByteData data = await rootBundle.load('assets/3d/$name');
        bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        // Cache lightweight JS/JSON/HTML assets in memory; stream large GLB directly
        if (bytes.length < 512 * 1024) {
          _cache[name] = bytes;
        }
      }

      request.response
        ..statusCode = HttpStatus.ok
        ..headers.set(HttpHeaders.contentTypeHeader, _mimeTypeFor(name))
        ..headers.set(HttpHeaders.cacheControlHeader, 'public, max-age=3600')
        ..headers.set('Access-Control-Allow-Origin', '*')
        ..contentLength = bytes.length
        ..add(bytes);
      await request.response.close();
    } catch (_) {
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {
        // Ignore already-closed response
      }
    }
  }

  String _mimeTypeFor(String name) {
    if (name.endsWith('.html')) return 'text/html; charset=utf-8';
    if (name.endsWith('.js')) return 'application/javascript; charset=utf-8';
    if (name.endsWith('.json')) return 'application/json; charset=utf-8';
    if (name.endsWith('.glb')) return 'model/gltf-binary';
    return 'application/octet-stream';
  }

  /// Shuts down the loopback server (primarily for tests).
  Future<void> stop() async {
    final HttpServer? s = _server;
    _server = null;
    _starting = null;
    _cache.clear();
    if (s != null) {
      await s.close(force: true);
    }
  }
}
