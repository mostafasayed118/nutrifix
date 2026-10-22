import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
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

  static const int _maxImageBytes = 2500000;

  final String _apiKey;
  final String _proxyToken;
  final String _baseUrl;
  final Dio _dio;

  RiverAiService(
      {Dio? dio, String? apiKey, String? proxyToken, String? baseUrl})
      : _apiKey = apiKey ?? _envApiKey,
        _proxyToken = proxyToken ?? _envProxyToken,
        _baseUrl = baseUrl != null && baseUrl.isNotEmpty
            ? baseUrl
            : (_envBaseUrl.isNotEmpty ? _envBaseUrl : _defaultBaseUrl),
        _dio = dio ?? _buildDio();

  static Dio _buildDio() => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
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
    if (_apiKey.isEmpty && _baseUrl == _defaultBaseUrl) {
      throw Exception(
        'River API key not configured. Set RIVER_API_KEY or point '
        'RIVER_API_BASE_URL at a proxy.',
      );
    }
    try {
      final authToken = _proxyToken.isNotEmpty ? _proxyToken : _apiKey;
      final response = await _dio.post<Map<String, dynamic>>(
        _baseUrl,
        data: payload,
        options: authToken.isEmpty
            ? null
            : Options(headers: {'Authorization': 'Bearer $authToken'}),
      );
      final choices = response.data?['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        throw Exception('River returned no choices.');
      }
      final message = choices[0]['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;
      if (content == null || content.trim().isEmpty) {
        throw Exception(
          'River returned empty content. Increase max_tokens or retry.',
        );
      }
      return content;
    } on DioException catch (e) {
      final data = e.response?.data;
      final detail = data is Map
          ? (data['error']?['message'] ?? data.toString())
          : e.message;
      throw Exception(
        'River request failed (${e.response?.statusCode}): $detail',
      );
    }
  }

  Future<(Uint8List, String)> _prepareImage(
    Uint8List raw,
    String originalMime,
  ) async {
    if (raw.lengthInBytes <= _maxImageBytes) {
      return (raw, originalMime);
    }
    final codec = await ui.instantiateImageCodec(raw);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    const target = 1024.0;
    final largest = math.max(image.width, image.height).toDouble();
    final scale = largest > target ? target / largest : 1.0;
    final width = math.max(1, (image.width * scale).round());
    final height = math.max(1, (image.height * scale).round());
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      ui.Paint(),
    );
    final picture = recorder.endRecording();
    final resized = await picture.toImage(width, height);
    final data = await resized.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    resized.dispose();
    if (data == null) {
      throw Exception('Failed to process image for River request.');
    }
    return (data.buffer.asUint8List(), 'image/png');
  }
}
