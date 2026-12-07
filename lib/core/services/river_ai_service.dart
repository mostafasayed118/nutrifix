import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:nutrifix/core/settings/ai_model_store.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

/// Returns the credential for the next River request, or `null` when the
/// current user cannot produce one.
typedef RiverAuthTokenProvider = Future<String?> Function();

/// The service every AI feature shares; tests override it with a fake.
final Provider<RiverAiService> riverAiServiceProvider =
    Provider<RiverAiService>(
  (ref) => RiverAiService(),
);

class RiverAiService {
  static const String _envBaseUrl =
      String.fromEnvironment('RIVER_API_BASE_URL');

  static const int _maxImageBytes = 500000;

  static const Set<String> _loopbackHosts = {
    'localhost',
    '127.0.0.1',
    '10.0.2.2',
  };

  /// River's own endpoint. The app only ever holds a Firebase ID token, so a
  /// build pointing here would hand that token to a third party.
  static const String _riverHost = 'api.river.ai';
  static const String _riverSuffix = '.river.ai';

  final String _baseUrl;
  final RiverAuthTokenProvider _tokenProvider;
  final Dio _dio;

  RiverAiService({
    Dio? dio,
    RiverAuthTokenProvider? tokenProvider,
    String? baseUrl,
  })  : _baseUrl = baseUrl ?? _envBaseUrl,
        _tokenProvider = tokenProvider ?? _firebaseIdToken,
        _dio = dio ?? _buildDio();

  static Dio _buildDio() => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(minutes: 3),
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

  /// The signed-in user's Firebase ID token; `null` when unavailable.
  static Future<String?> _firebaseIdToken() async {
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    } catch (error) {
      AppLogger.error('RiverAiService._firebaseIdToken', error);
      return null;
    }
  }

  Future<String> generateText(
    String prompt, {
    String? model,
    int maxTokens = 16384,
    String? reasoningEffort,
  }) {
    return _chat({
      'model': model ?? AiModelStore.selected.id,
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
      'max_tokens': maxTokens,
      if (reasoningEffort != null) 'reasoning_effort': reasoningEffort,
    });
  }

  Future<String> analyzeImage(
    XFile file,
    String prompt, {
    String? model,
    int maxTokens = 4096,
    String? reasoningEffort,
  }) async {
    final image = await _prepareImage(await file.readAsBytes());
    final dataUrl = 'data:${image.$2};base64,${base64Encode(image.$1)}';
    return _chat({
      'model': model ?? AiModelStore.selected.id,
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': prompt},
            {
              'type': 'image_url',
              'image_url': {'url': dataUrl},
            },
          ],
        },
      ],
      'max_tokens': maxTokens,
      if (reasoningEffort != null) 'reasoning_effort': reasoningEffort,
    });
  }

  Future<String> _chat(Map<String, dynamic> payload) async {
    final baseUrl = _resolveBaseUrl();
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      throw Exception('Sign in to use AI features.');
    }
    try {
      final response = await _dio.post<dynamic>(
        baseUrl,
        data: payload,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final body = response.data;
      if (body is! Map) {
        throw Exception(
          'River returned a non-JSON response (HTTP ${response.statusCode}).',
        );
      }
      final choices = body['choices'];
      if (choices is! List) {
        throw Exception(
          'River returned an unexpected response shape '
          '(choices is not a list).',
        );
      }
      if (choices.isEmpty) {
        throw Exception('River returned no choices.');
      }
      final first = choices.first;
      if (first is! Map) {
        throw Exception(
          'River returned an unexpected response shape '
          '(choices[0] is not an object).',
        );
      }
      final message = first['message'];
      if (message is! Map) {
        throw Exception(
          'River returned an unexpected response shape '
          '(message is not an object).',
        );
      }
      final content = message['content'];
      if (content is! String) {
        throw Exception(
          'River returned an unexpected response shape '
          '(content is not text).',
        );
      }
      if (content.trim().isEmpty) {
        throw Exception(
          'River returned empty content. Increase max_tokens or retry.',
        );
      }
      return content;
    } on DioException catch (e) {
      final code = e.response?.statusCode?.toString() ?? e.type.name;
      throw Exception('River request failed ($code): ${_failureReason(e)}');
    }
  }

  /// Validates the configured endpoint; throws before any network call.
  String _resolveBaseUrl() {
    final url = _baseUrl.trim();
    if (url.isEmpty) {
      throw Exception(
        'RIVER_API_BASE_URL is not configured. Build with '
        '--dart-define=RIVER_API_BASE_URL=<your proxy URL>.',
      );
    }
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      throw Exception('RIVER_API_BASE_URL must be an absolute URL.');
    }
    if (uri.scheme == 'https') {
      // A trailing dot is a valid FQDN root and resolves to the same host.
      final host = uri.host.toLowerCase().replaceFirst(RegExp(r'\.+$'), '');
      if (host == _riverHost || host.endsWith(_riverSuffix)) {
        throw Exception(
          'RIVER_API_BASE_URL must point at your own proxy, not River '
          'directly: the app sends a Firebase ID token and it must never '
          'reach a third-party host.',
        );
      }
      return url;
    }
    if (uri.scheme == 'http' &&
        kDebugMode &&
        _loopbackHosts.contains(uri.host)) {
      return url;
    }
    throw Exception(
      'RIVER_API_BASE_URL must use https. Plain http is allowed in debug '
      'builds only for localhost, 127.0.0.1 and 10.0.2.2.',
    );
  }

  /// Maps a transport failure to a fixed reason; never echoes the body.
  static String _failureReason(DioException error) {
    final status = error.response?.statusCode;
    if (status != null) {
      if (status == 401 || status == 403) {
        return 'authentication failed';
      }
      if (status == 404) {
        return 'service unavailable';
      }
      if (status == 429) {
        return 'too many requests';
      }
      if (status >= 500) {
        return 'upstream service error';
      }
      return 'invalid request';
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'request timed out';
    }
    if (error.type == DioExceptionType.badResponse) {
      return 'upstream service error';
    }
    return 'network error';
  }

  /// Decodes and re-encodes every image so EXIF metadata never leaves the
  /// device, even for small files.
  Future<(Uint8List, String)> _prepareImage(Uint8List raw) async {
    final ui.Image image;
    try {
      final codec = await ui.instantiateImageCodec(raw);
      try {
        final frame = await codec.getNextFrame();
        image = frame.image;
      } finally {
        codec.dispose();
      }
    } on Exception {
      throw Exception('Could not read that image.');
    }
    try {
      const target = 768.0;
      final largest = math.max(image.width, image.height).toDouble();
      final scale = largest > target ? target / largest : 1.0;
      var width = math.max(1, (image.width * scale).round());
      var height = math.max(1, (image.height * scale).round());
      for (var attempt = 0; attempt < 4; attempt++) {
        final encoded = await _encodePng(image, width, height);
        if (encoded.lengthInBytes <= _maxImageBytes) {
          return (encoded, 'image/png');
        }
        width = math.max(1, (width * 0.75).round());
        height = math.max(1, (height * 0.75).round());
      }
      throw Exception(
        'Image is still larger than $_maxImageBytes bytes after downscaling.',
      );
    } finally {
      image.dispose();
    }
  }

  Future<Uint8List> _encodePng(ui.Image image, int width, int height) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      ui.Paint(),
    );
    final picture = recorder.endRecording();
    final ui.Image resized;
    try {
      resized = await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
    try {
      final data = await resized.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw Exception('Failed to process image for River request.');
      }
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      resized.dispose();
    }
  }
}
