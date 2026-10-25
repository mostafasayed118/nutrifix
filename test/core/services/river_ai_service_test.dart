import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fitness_workout_app_1/core/models/river_ai_model.dart';
import 'package:fitness_workout_app_1/core/services/river_ai_service.dart';
import 'package:fitness_workout_app_1/core/settings/ai_model_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastRequest = options;
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(String body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Dio _dioWith(HttpClientAdapter adapter) {
  final dio = Dio();
  dio.httpClientAdapter = adapter;
  return dio;
}

RiverAiService _serviceWith(_FakeAdapter adapter) {
  return RiverAiService(dio: _dioWith(adapter), apiKey: 'test-key');
}

Matcher _throwsMessage(String text) {
  return throwsA(
    isA<Exception>().having(
      (error) => error.toString(),
      'message',
      contains(text),
    ),
  );
}

void main() {
  setUp(AiModelStore.resetForTest);
  tearDown(AiModelStore.resetForTest);

  test('generateText returns content and sends the default payload', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'hello'},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);

    final result = await service.generateText('hi');

    expect(result, 'hello');
    final request = adapter.lastRequest!;
    expect(request.path, 'https://api.river.ai/v1/chat/completions');
    expect(request.method, 'POST');

    final payload = request.data as Map<String, dynamic>;
    expect(payload['model'], RiverAiModel.defaultModel.id);
    expect(payload['messages'], [
      {'role': 'user', 'content': 'hi'},
    ]);
    expect(payload['max_tokens'], 16384);
    expect(payload.containsKey('reasoning_effort'), isFalse);
  });

  test('generateText respects maxTokens and a null reasoningEffort', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'ok'},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);

    await service.generateText('hi', maxTokens: 42, reasoningEffort: null);

    final payload = adapter.lastRequest!.data as Map<String, dynamic>;
    expect(payload['max_tokens'], 42);
    expect(payload.containsKey('reasoning_effort'), isFalse);
  });

  test('generateText sends an explicit reasoningEffort', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'ok'},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);

    await service.generateText('hi', reasoningEffort: 'high');

    final payload = adapter.lastRequest!.data as Map<String, dynamic>;
    expect(payload['reasoning_effort'], 'high');
  });

  test('generateText sends an explicit model override', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'ok'},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);
    final model = RiverAiModel.available[1];

    await service.generateText('hi', model: model.id);

    final payload = adapter.lastRequest!.data as Map<String, dynamic>;
    expect(payload['model'], model.id);
  });

  test('generateText throws when there are no choices', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(adapter);

    expect(() => service.generateText('hi'), _throwsMessage('no choices'));
  });

  test('generateText throws on empty content', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': '   '},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);

    expect(() => service.generateText('hi'), _throwsMessage('empty content'));
  });

  test('generateText reports the transport type when there is no response',
      () async {
    final adapter = _FakeAdapter((options) async {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
        message: 'connection timeout',
      );
    });
    final service = _serviceWith(adapter);

    await expectLater(
      service.generateText('hi'),
      _throwsMessage('River request failed (connectionTimeout)'),
    );
  });

  test('generateText wraps a Dio 500 response', () async {
    final adapter = _FakeAdapter((options) async {
      throw DioException(
        requestOptions: options,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 500,
          data: {
            'error': {'message': 'boom'},
          },
        ),
      );
    });
    final service = _serviceWith(adapter);

    expect(
      () => service.generateText('hi'),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          allOf(
            contains('River request failed (500)'),
            contains('boom'),
          ),
        ),
      ),
    );
  });

  test('analyzeImage uses the selected model and sends a data URL', () async {
    AiModelStore.select(RiverAiModel.available[2]);
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'a picture'},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);
    final file = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      mimeType: 'image/png',
      name: 'x.png',
    );

    final result = await service.analyzeImage(file, 'describe');

    expect(result, 'a picture');
    final payload = adapter.lastRequest!.data as Map<String, dynamic>;
    expect(payload['model'], RiverAiModel.available[2].id);
    expect(payload['max_tokens'], 4096);
    expect(payload.containsKey('reasoning_effort'), isFalse);

    final content = payload['messages'][0]['content'] as List;
    expect(content[0]['type'], 'text');
    expect(content[0]['text'], 'describe');
    expect(content[1]['type'], 'image_url');
    final url = (content[1]['image_url'] as Map)['url'] as String;
    expect(url, startsWith('data:image/png;base64,'));
  });

  test('generateText throws when the API key is missing', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = RiverAiService(dio: _dioWith(adapter), apiKey: '');

    expect(
      () => service.generateText('hi'),
      _throwsMessage('River API key not configured'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText sends the Authorization header when a key is present',
      () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'ok'},
            },
          ],
        }),
      ),
    );
    final service = _serviceWith(adapter);

    await service.generateText('hi');

    expect(
      adapter.lastRequest!.headers['Authorization'],
      'Bearer test-key',
    );
  });

  test('generateText calls a proxy base URL without an API key', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'proxied'},
            },
          ],
        }),
      ),
    );
    final service = RiverAiService(
      dio: _dioWith(adapter),
      apiKey: '',
      baseUrl: 'https://proxy.example/v1/chat/completions',
    );

    final result = await service.generateText('hi');

    expect(result, 'proxied');
    final request = adapter.lastRequest!;
    expect(request.path, 'https://proxy.example/v1/chat/completions');
    expect(request.method, 'POST');
    expect(request.headers.containsKey('Authorization'), isFalse);
  });

  test('generateText sends the proxy token to a proxy base URL', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'proxied'},
            },
          ],
        }),
      ),
    );
    final service = RiverAiService(
      dio: _dioWith(adapter),
      apiKey: '',
      proxyToken: 'proxy-token',
      baseUrl: 'https://proxy.example/v1/chat/completions',
    );

    await service.generateText('hi');

    expect(
      adapter.lastRequest!.headers['Authorization'],
      'Bearer proxy-token',
    );
  });

  test('the proxy token takes precedence over a direct API key', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'proxied'},
            },
          ],
        }),
      ),
    );
    final service = RiverAiService(
      dio: _dioWith(adapter),
      apiKey: 'direct-key',
      proxyToken: 'proxy-token',
      baseUrl: 'https://proxy.example/v1/chat/completions',
    );

    await service.generateText('hi');

    expect(
      adapter.lastRequest!.headers['Authorization'],
      'Bearer proxy-token',
    );
  });

  test('refuses to send a proxy token to the public River endpoint', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = RiverAiService(
      dio: _dioWith(adapter),
      apiKey: 'direct-key',
      proxyToken: 'proxy-token',
    );

    expect(
      () => service.generateText('hi'),
      _throwsMessage('proxy token'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('direct API keys are rejected when allowDirectKey is false', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = RiverAiService(
      dio: _dioWith(adapter),
      apiKey: 'direct-key',
      allowDirectKey: false,
    );

    expect(
      () => service.generateText('hi'),
      _throwsMessage('allowDirectKey'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText surfaces a string error body with the status', () async {
    final adapter = _FakeAdapter((options) async {
      throw DioException(
        requestOptions: options,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 500,
          data: {'error': 'boom'},
        ),
      );
    });
    final service = _serviceWith(adapter);

    expect(
      () => service.generateText('hi'),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          allOf(
            contains('River request failed (500)'),
            contains('boom'),
          ),
        ),
      ),
    );
  });

  for (final body in <Map<String, dynamic>>[
    {'choices': 'x'},
    {},
    {
      'choices': ['x'],
    },
    {
      'choices': [
        {'message': 'x'},
      ],
    },
    {
      'choices': [
        {
          'message': {'content': 5},
        },
      ],
    },
  ]) {
    test('generateText rejects a malformed 200 response: $body', () async {
      final adapter = _FakeAdapter(
        (_) async => _jsonResponse(jsonEncode(body)),
      );
      final service = _serviceWith(adapter);

      expect(
        () => service.generateText('hi'),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('River returned'),
          ),
        ),
      );
    });
  }
}
