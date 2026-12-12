import 'package:dio/dio.dart';

/// The JSON fetch seam every WGER call goes through. Production uses
/// [dioFetchJson]; tests inject a fake, so no test touches the network.
typedef WgerFetchJson = Future<Map<String, dynamic>> Function(Uri uri);

/// WGER API v2 base. Every request carries `format=json`, `language=2`
/// (English) and `status=2` (approved entries only); pagination follows
/// the `next` URL the API returns verbatim.
const String wgerApiBase = 'https://wger.de/api/v2';

Uri wgerListUri({String search = ''}) {
  return Uri.parse('$wgerApiBase/exerciseinfo/').replace(
    queryParameters: <String, String>{
      'format': 'json',
      'language': '2',
      'status': '2',
      if (search.isNotEmpty) 'search': search,
    },
  );
}

Uri wgerDetailUri(int id) {
  return Uri.parse('$wgerApiBase/exerciseinfo/$id/').replace(
    queryParameters: <String, String>{
      'format': 'json',
      'language': '2',
      'status': '2',
    },
  );
}

/// Production [WgerFetchJson] over dio (already an app dependency).
/// Dio throws on non-2xx responses, which the repository treats as a
/// fetch failure and answers from the local cache.
Future<Map<String, dynamic>> dioFetchJson(Uri uri) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: const <String, String>{'Accept': 'application/json'},
    ),
  );
  final response = await dio.getUri<dynamic>(uri);
  final data = response.data;
  if (data is Map<String, dynamic>) {
    return data;
  }
  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }
  throw StateError('WGER response for $uri was not a JSON object.');
}
