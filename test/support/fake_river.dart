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

/// A [RiverAiService] that answers every request with [content].
RiverAiService riverReturning(String content) {
  final dio = Dio()
    ..httpClientAdapter = FakeRiverAdapter(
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
  return RiverAiService(dio: dio, apiKey: 'test-key');
}

/// A [RiverAiService] whose responses contain no choices, so callers throw.
RiverAiService riverWithNoChoices() {
  final dio = Dio()
    ..httpClientAdapter = FakeRiverAdapter(
      (_) async => _body(jsonEncode({'choices': <Object>[]}), 200),
    );
  return RiverAiService(dio: dio, apiKey: 'test-key');
}
