import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../settings/ai_model_store.dart';

class RiverAiService {
  static const String _envApiKey = String.fromEnvironment('RIVER_API_KEY');

  static const String _envProxyToken =
      String.fromEnvironment('RIVER_PROXY_TOKEN');

  static const String _envBaseUrl =
      String.fromEnvironment('RIVER_API_BASE_URL');

  static const String _defaultBaseUrl =
      'https://api.river.ai/v1/chat/completions';

  static const int _maxImageBytes = 500000;

  final String _apiKey;
  final String _proxyToken;
  final String _baseUrl;
  final bool _allowDirectKey;
  final Dio _dio;

  RiverAiService({
    Dio? dio,
    String? apiKey,
    String? proxyToken,
    String? baseUrl,
    bool allowDirectKey = !kReleaseMode,
  })  : _apiKey = apiKey ?? _envApiKey,
        _proxyToken = proxyToken ?? _envProxyToken,
        _baseUrl = baseUrl != null && baseUrl.isNotEmpty
            ? baseUrl
            : (_envBaseUrl.isNotEmpty ? _envBaseUrl : _defaultBaseUrl),
        _allowDirectKey = allowDirectKey,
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
    final image = await _prepareImage(
      await file.readAsBytes(),
      file.mimeType ?? 'image/jpeg',
    );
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
    if (_proxyToken.isNotEmpty && _baseUrl == _defaultBaseUrl) {
      throw Exception(
        'RIVER_PROXY_TOKEN is set but RIVER_API_BASE_URL still points at the '
        'public River endpoint. Refusing to send the proxy token upstream; '
        'set RIVER_API_BASE_URL to your proxy.',
      );
    }
    if (_proxyToken.isEmpty && _apiKey.isNotEmpty && !_allowDirectKey) {
      throw Exception(
        'Direct RIVER_API_KEY use is disabled in release builds. Configure '
        'RIVER_API_BASE_URL + RIVER_PROXY_TOKEN, or pass allowDirectKey: true '
        'for local builds.',
      );
    }
    if (_apiKey.isEmpty && _baseUrl == _defaultBaseUrl) {
      throw Exception(
        'River API key not configured. Set RIVER_API_KEY or point '
        'RIVER_API_BASE_URL at a proxy.',
      );
    }
    try {
      final authToken = _proxyToken.isNotEmpty ? _proxyToken : _apiKey;
      final response = await _dio.post<dynamic>(
        _baseUrl,
        data: payload,
        options: authToken.isEmpty
            ? null
            : Options(headers: {'Authorization': 'Bearer $authToken'}),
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
      final reason = e.response?.statusCode?.toString() ?? e.type.name;
      throw Exception(
        'River request failed ($reason): '
        '${_errorDetail(e.response?.data, e.message)}',
      );
    }
  }

  static String _errorDetail(Object? data, String? fallback) {
    if (data is Map) {
      final error = data['error'];
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) {
          return _truncate(message);
        }
      } else if (error is String && error.isNotEmpty) {
        return _truncate(error);
      }
      if (data.isNotEmpty) {
        return _truncate(data.toString());
      }
    } else if (data is String && data.isNotEmpty) {
      return _truncate(data);
    }
    return _truncate(fallback ?? 'unknown error');
  }

  static String _truncate(String value) {
    const maxLength = 200;
    return value.length <= maxLength
        ? value
        : '${value.substring(0, maxLength)}…';
  }

  Future<(Uint8List, String)> _prepareImage(
    Uint8List raw,
    String originalMime,
  ) async {
    if (raw.lengthInBytes <= _maxImageBytes) {
      return (raw, originalMime);
    }
    final codec = await ui.instantiateImageCodec(raw);
    final ui.FrameInfo frame;
    try {
      frame = await codec.getNextFrame();
    } finally {
      codec.dispose();
    }
    final image = frame.image;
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
      return data.buffer.asUint8List();
    } finally {
      resized.dispose();
    }
  }
}
