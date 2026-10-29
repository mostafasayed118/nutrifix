import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:fitness_workout_app_1/core/models/river_ai_model.dart';
import 'package:fitness_workout_app_1/core/services/river_ai_service.dart';
import 'package:fitness_workout_app_1/core/settings/ai_model_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

/// A proxy endpoint that satisfies the https guard.
const String _baseUrl = 'https://proxy.example/v1/chat/completions';

/// A 1x1 PNG, small enough to prove the re-encode path runs for tiny images.
final Uint8List _png1x1 = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGOot5cHAAIeAN7o'
  '2POHAAAAAElFTkSuQmCC',
);

/// A 2x2 JPEG, far under the old 500 KB bypass threshold.
final Uint8List _jpeg2x2 = base64Decode(
  '/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAAMCAgMCAgMDAwMEAwMEBQgFBQQEBQoHBwYIDAoM'
  'DAsKCwsNDhIQDQ4RDgsLEBYQERMUFRUVDA8XGBYUGBIUFRT/2wBDAQMEBAUEBQkFBQkUDQsN'
  'FBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBT/wAAR'
  'CAACAAIDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAA'
  'AgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkK'
  'FhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWG'
  'h4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl'
  '5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREA'
  'AgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYk'
  'NOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOE'
  'hYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk'
  '5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD7h+APw58J6l8CPhxd3fhfRrq7uPDemyzT'
  'z6fE8kjtaxlmZiuSSSSSeuaKKK/PsV/Hqer/ADPyzGf7zV/xP8z/2Q==',
);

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

RiverAiService _serviceWith(
  _FakeAdapter adapter, {
  RiverAuthTokenProvider? tokenProvider,
  String baseUrl = _baseUrl,
}) {
  return RiverAiService(
    dio: _dioWith(adapter),
    tokenProvider: tokenProvider ?? () async => 'test-token',
    baseUrl: baseUrl,
  );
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

/// The image payload carried by the last recorded request.
Map<dynamic, dynamic> _imagePart(_FakeAdapter adapter) {
  final payload = adapter.lastRequest!.data as Map<String, dynamic>;
  final content = payload['messages'][0]['content'] as List;
  return content[1] as Map<dynamic, dynamic>;
}

/// Decodes [bytes] so a test can assert the real image dimensions.
Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    return frame.image;
  } finally {
    codec.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
    expect(request.path, _baseUrl);
    expect(request.method, 'POST');
    expect(request.headers['Authorization'], 'Bearer test-token');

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

  test('generateText reports a 500 without leaking the upstream body',
      () async {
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
            contains('upstream service error'),
            isNot(contains('boom')),
          ),
        ),
      ),
    );
  });

  test('generateText reports a 500 string body without leaking it', () async {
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
            isNot(contains('boom')),
          ),
        ),
      ),
    );
  });

  test('generateText reports a 401 as an authentication failure', () async {
    final adapter = _FakeAdapter((options) async {
      throw DioException(
        requestOptions: options,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 401,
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
            contains('River request failed (401)'),
            contains('authentication failed'),
            isNot(contains('boom')),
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
      _png1x1,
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

    final encoded =
        base64Decode(url.substring('data:image/png;base64,'.length));
    expect(encoded, isNot(equals(_png1x1)));

    final decoded = await _decode(encoded);
    try {
      expect(decoded.width, 1);
      expect(decoded.height, 1);
    } finally {
      decoded.dispose();
    }
  });

  test('analyzeImage re-encodes a small JPEG to PNG and strips its bytes',
      () async {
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
      _jpeg2x2,
      mimeType: 'image/jpeg',
      name: 'x.jpg',
    );

    await service.analyzeImage(file, 'describe');

    final part = _imagePart(adapter);
    final url = (part['image_url'] as Map)['url'] as String;
    expect(url, startsWith('data:image/png;base64,'));

    final encoded =
        base64Decode(url.substring('data:image/png;base64,'.length));
    expect(encoded, isNot(equals(_jpeg2x2)));

    final decoded = await _decode(encoded);
    try {
      expect(decoded.width, 2);
      expect(decoded.height, 2);
    } finally {
      decoded.dispose();
    }
  });

  test('analyzeImage rejects bytes that are not an image', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(adapter);
    final file = XFile.fromData(
      Uint8List.fromList([1, 2, 3, 4]),
      mimeType: 'image/png',
      name: 'x.png',
    );

    expect(
      () => service.analyzeImage(file, 'describe'),
      _throwsMessage('Could not read that image.'),
    );
    expect(adapter.lastRequest, isNull);
  });

  for (final entry in <(String, String?)>[
    ('absent', null),
    ('empty', ''),
  ]) {
    test('generateText refuses to call River when the token is ${entry.$1}',
        () async {
      final adapter = _FakeAdapter(
        (_) async => _jsonResponse(jsonEncode({'choices': []})),
      );
      final service =
          _serviceWith(adapter, tokenProvider: () async => entry.$2);

      expect(
        () => service.generateText('hi'),
        _throwsMessage('Sign in to use AI features'),
      );
      expect(adapter.lastRequest, isNull);
    });
  }

  test('generateText refuses to run without a configured base URL', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(adapter, baseUrl: '');

    expect(
      () => service.generateText('hi'),
      _throwsMessage('RIVER_API_BASE_URL'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText rejects a plain-http non-loopback base URL', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(
      adapter,
      baseUrl: 'http://evil.example/v1/chat/completions',
    );

    expect(
      () => service.generateText('hi'),
      _throwsMessage('must use https'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText rejects the River host so the token never leaves',
      () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(
      adapter,
      baseUrl: 'https://api.river.ai/v1/chat/completions',
    );

    expect(
      () => service.generateText('hi'),
      _throwsMessage('proxy'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText rejects the River host with a trailing FQDN dot',
      () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(
      adapter,
      baseUrl: 'https://api.river.ai./v1/chat/completions',
    );

    expect(
      () => service.generateText('hi'),
      _throwsMessage('proxy'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText rejects a non-http scheme', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(jsonEncode({'choices': []})),
    );
    final service = _serviceWith(
      adapter,
      baseUrl: 'ftp://proxy.example/v1/chat/completions',
    );

    expect(
      () => service.generateText('hi'),
      _throwsMessage('must use https'),
    );
    expect(adapter.lastRequest, isNull);
  });

  test('generateText allows plain http for a loopback host in debug', () async {
    final adapter = _FakeAdapter(
      (_) async => _jsonResponse(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'local'},
            },
          ],
        }),
      ),
    );
    const loopback = 'http://127.0.0.1:8787/v1/chat/completions';
    final service = _serviceWith(adapter, baseUrl: loopback);

    final result = await service.generateText('hi');

    expect(result, 'local');
    expect(adapter.lastRequest!.path, loopback);
    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer test-token');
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
