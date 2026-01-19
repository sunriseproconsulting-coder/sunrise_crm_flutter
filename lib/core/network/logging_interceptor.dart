import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logging interceptor for debugging API calls
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('');
      print('╔══════════════════════════════════════════════════════════════');
      print('║ 🚀 REQUEST');
      print('╠══════════════════════════════════════════════════════════════');
      print('║ ${options.method} ${options.uri}');
      print('║ Headers: ${_formatHeaders(options.headers)}');
      if (options.data != null) {
        print('║ Body: ${_formatBody(options.data)}');
      }
      if (options.queryParameters.isNotEmpty) {
        print('║ Query: ${options.queryParameters}');
      }
      print('╚══════════════════════════════════════════════════════════════');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('');
      print('╔══════════════════════════════════════════════════════════════');
      print('║ ✅ RESPONSE [${response.statusCode}]');
      print('╠══════════════════════════════════════════════════════════════');
      print('║ ${response.requestOptions.method} ${response.requestOptions.uri}');

      // Check for new token header
      final newToken = response.headers.value('X-New-Token');
      if (newToken != null) {
        print('║ 🔄 New Token Received');
      }

      print('║ Data: ${_formatBody(response.data)}');
      print('╚══════════════════════════════════════════════════════════════');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('');
      print('╔══════════════════════════════════════════════════════════════');
      print('║ ❌ ERROR [${err.response?.statusCode ?? 'N/A'}]');
      print('╠══════════════════════════════════════════════════════════════');
      print('║ ${err.requestOptions.method} ${err.requestOptions.uri}');
      print('║ Type: ${err.type}');
      print('║ Message: ${err.message}');
      if (err.response?.data != null) {
        print('║ Response: ${_formatBody(err.response?.data)}');
      }
      print('╚══════════════════════════════════════════════════════════════');
    }
    handler.next(err);
  }

  String _formatHeaders(Map<String, dynamic> headers) {
    final sanitized = Map<String, dynamic>.from(headers);
    // Hide sensitive headers
    if (sanitized.containsKey('Authorization')) {
      final auth = sanitized['Authorization'] as String?;
      if (auth != null && auth.length > 20) {
        sanitized['Authorization'] = '${auth.substring(0, 20)}...';
      }
    }
    return sanitized.toString();
  }

  String _formatBody(dynamic data) {
    if (data == null) return 'null';

    try {
      if (data is Map || data is List) {
        final encoded = const JsonEncoder.withIndent('  ').convert(data);
        // Limit output length for large responses
        if (encoded.length > 500) {
          return '${encoded.substring(0, 500)}... (truncated)';
        }
        return encoded;
      }
      return data.toString();
    } catch (e) {
      return data.toString();
    }
  }
}
