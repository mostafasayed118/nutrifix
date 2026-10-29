import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fitness_workout_app_1/core/services/river_ai_service.dart';

/// Minimal Dio adapter so River-backed code can run without a network call.
class FakeRiverAdapter implements HttpClientAdapter {
  FakeRiverAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastRequest = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(String body, int statusCode) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

/// An https endpoint that satisfies the [RiverAiService] scheme guard.
const String testRiverBaseUrl = 'https://proxy.example/v1/chat/completions';

RiverAiService _testService(Dio dio) {
  return RiverAiService(
    dio: dio,
    tokenProvider: () async => 'test-token',
    baseUrl: testRiverBaseUrl,
  );
}

/// A [RiverAiService] that answers every request with [content], paired with
/// the adapter so tests can inspect the request that was sent.
(RiverAiService, FakeRiverAdapter) riverRecording(String content) {
  final adapter = FakeRiverAdapter(
    (_) async => _body(
      jsonEncode({
        'choices': [
          {
            'message': {'content': content},
          },
        ],
      }),
      200,
    ),
  );
  final dio = Dio()..httpClientAdapter = adapter;
  return (_testService(dio), adapter);
}

/// A [RiverAiService] that answers every request with [content].
RiverAiService riverReturning(String content) {
  final (service, _) = riverRecording(content);
  return service;
}

/// The single user prompt carried by the last recorded request.
String lastPrompt(FakeRiverAdapter adapter) {
  final data = adapter.lastRequest?.data;
  if (data is! Map) return '';
  final messages = data['messages'];
  if (messages is! List || messages.isEmpty) return '';
  final first = messages.first;
  return first is Map ? first['content'] as String? ?? '' : '';
}

/// A [RiverAiService] whose responses contain no choices, so callers throw.
RiverAiService riverWithNoChoices() {
  final dio = Dio()
    ..httpClientAdapter = FakeRiverAdapter(
      (_) async => _body(jsonEncode({'choices': <Object>[]}), 200),
    );
  return _testService(dio);
}
