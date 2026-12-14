import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:safe_drive/core/constants/api_constants.dart';
import 'package:safe_drive/core/exceptions/api_exception.dart';

/// Thin HTTP client for the future ASP.NET Core Web API.
///
/// This class intentionally contains no demo fallback. When the backend is not
/// running, callers receive a descriptive [NetworkException] rather than
/// fabricated data. Feature screens do not call it in this preview build.
class ApiService {
  ApiService({
    String? baseUrl,
    http.Client? client,
    Duration? timeout,
  })  : _baseUrl = _normaliseBaseUrl(baseUrl ?? ApiConstants.baseUrl),
        _client = client ?? http.Client(),
        _timeout = timeout ?? ApiConstants.requestTimeout;

  final String _baseUrl;
  final http.Client _client;
  final Duration _timeout;

  String get baseUrl => _baseUrl;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    String? token,
  }) {
    return _request(
      'GET',
      path,
      queryParameters: queryParameters,
      token: token,
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    String? token,
  }) {
    return _request(
      'POST',
      path,
      body: body,
      queryParameters: queryParameters,
      token: token,
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    String? token,
  }) {
    return _request(
      'PUT',
      path,
      body: body,
      queryParameters: queryParameters,
      token: token,
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    String? token,
  }) {
    return _request(
      'PATCH',
      path,
      body: body,
      queryParameters: queryParameters,
      token: token,
    );
  }

  Future<dynamic> delete(
    String path, {
    Map<String, String>? queryParameters,
    String? token,
  }) {
    return _request(
      'DELETE',
      path,
      queryParameters: queryParameters,
      token: token,
    );
  }

  /// Uploads an image or file via `multipart/form-data`.
  Future<dynamic> uploadBytes(
    String path, {
    required Uint8List bytes,
    required String filename,
    String fieldName = 'file',
    String? token,
  }) async {
    final uri = _buildUri(path, null);
    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json';
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(
      http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
    );

    http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException catch (error) {
      throw NetworkException(
        'Uploading the image took too long. Please try again.',
        cause: error,
      );
    } catch (error) {
      throw NetworkException(
        'Unable to upload image to Safe Drive service.',
        cause: error,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodeBody(response.body);
    }

    final message = _messageFromBody(response.body) ??
        'Upload failed (${response.statusCode}).';
    throw ApiException(message, statusCode: response.statusCode);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    String? token,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    http.Response response;
    try {
      if (method == 'GET') {
        response = await _client.get(uri, headers: headers).timeout(_timeout);
      } else if (method == 'POST') {
        response = await _client
            .post(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            )
            .timeout(_timeout);
      } else if (method == 'PUT') {
        response = await _client
            .put(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            )
            .timeout(_timeout);
      } else if (method == 'PATCH') {
        response = await _client
            .patch(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            )
            .timeout(_timeout);
      } else if (method == 'DELETE') {
        response = await _client
            .delete(uri, headers: headers)
            .timeout(_timeout);
      } else {
        throw ArgumentError.value(method, 'method', 'Unsupported HTTP method');
      }
    } on TimeoutException catch (error) {
      throw NetworkException(
        'The Safe Drive service took too long to respond. Please try again.',
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw NetworkException(
        'Unable to reach the Safe Drive service. Check your connection.',
        cause: error,
      );
    } catch (error) {
      throw NetworkException(
        'Unable to reach the Safe Drive service. Check your connection.',
        cause: error,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodeBody(response.body);
    }

    final message = _messageFromBody(response.body) ??
        'The service returned an unexpected response '
            '(${response.statusCode}).';

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ApiException(
        'Your session is not authorized. Please sign in again.',
        statusCode: response.statusCode,
        details: decodeBody(response.body),
      );
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
      details: decodeBody(response.body),
    );
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final suffix = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$suffix');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(
      queryParameters: {...uri.queryParameters, ...queryParameters},
    );
  }

  /// Decodes JSON when possible, otherwise returns the raw response body.
  static dynamic decodeBody(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(trimmed);
    } on FormatException {
      return trimmed;
    }
  }

  static String? _messageFromBody(String body) {
    final decoded = decodeBody(body);
    if (decoded is Map) {
      for (final key in ['message', 'title', 'detail', 'error']) {
        final value = decoded[key];
        if (value is String && value.trim().isNotEmpty) {
          return value;
        }
      }
    }
    return null;
  }

  static String _normaliseBaseUrl(String value) {
    if (value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }

  void dispose() {
    _client.close();
  }
}
