import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import 'api_exception.dart';

/// Client HTTP bersama untuk semua fitur. Token Bearer diisi oleh AuthSession.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final http.Client _client = http.Client();

  /// Token Bearer aktif. Null = belum login.
  String? token;

  Future<Map<String, dynamic>> get(String path, {String? tokenOverride}) {
    return _guard(() async {
      final response = await _client
          .get(_uri(path), headers: _headers(tokenOverride))
          .timeout(ApiConfig.timeout);
      return _parse(response);
    });
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? tokenOverride,
  }) {
    return _guard(() async {
      final response = await _client
          .post(
            _uri(path),
            headers: _headers(tokenOverride, json: body != null),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
      return _parse(response);
    });
  }

  Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
  }) {
    return _guard(() async {
      final response = await _client
          .put(
            _uri(path),
            headers: _headers(null, json: true),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
      return _parse(response);
    });
  }

  Future<Map<String, dynamic>> delete(String path) {
    return _guard(() async {
      final response = await _client
          .delete(_uri(path), headers: _headers(null))
          .timeout(ApiConfig.timeout);
      return _parse(response);
    });
  }

  /// Kirim form + berkas. [files] berisi nama field → path berkas lokal.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    Map<String, String> files = const {},
    String? tokenOverride,
  }) {
    return _guard(() async {
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(_headers(tokenOverride))
        ..fields.addAll(fields);

      for (final entry in files.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value),
        );
      }

      final streamed =
          await _client.send(request).timeout(ApiConfig.uploadTimeout);
      return _parse(await http.Response.fromStream(streamed));
    });
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Map<String, String> _headers(String? tokenOverride, {bool json = false}) {
    final bearer = tokenOverride ?? token;
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      if (bearer != null) 'Authorization': 'Bearer $bearer',
    };
  }

  Future<Map<String, dynamic>> _guard(
    Future<Map<String, dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on TimeoutException {
      throw const ApiException('Server tidak merespons. Coba lagi.');
    } on FileSystemException {
      throw const ApiException('Berkas tidak dapat dibaca. Ambil ulang lalu coba lagi.');
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    }
  }

  Map<String, dynamic> _parse(http.Response response) {
    var json = <String, dynamic>{};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) json = decoded;
    } catch (_) {
      // Body kosong / bukan JSON: ditangani lewat status code.
    }

    final code = response.statusCode;
    if (code >= 200 && code < 300) return json;
    throw ApiException(_messageFor(code, json), statusCode: code);
  }

  String _messageFor(int code, Map<String, dynamic> json) {
    if (code == 422) {
      final errors = json['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
    }
    if (code == 413) return 'Ukuran berkas terlalu besar.';
    if (code == 429) {
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
    }
    if (code >= 500) {
      return 'Terjadi kesalahan di server. Coba lagi nanti.';
    }
    final message = json['message'];
    if (message is String && message.isNotEmpty) return message;
    return 'Permintaan gagal (kode $code).';
  }
}