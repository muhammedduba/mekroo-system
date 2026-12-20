import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class NetworkLogger {
  static final Logger instance = Logger(printer: NetworkLogPrinter());

  static void request({
    required String method,
    required String url,
    Map<String, dynamic> headers = const {},
    Map<String, dynamic> queryParameters = const {},
    dynamic body,
  }) {
    instance.i(
      NetworkLogFormatter.request(
        method: method,
        url: url,
        headers: headers,
        queryParameters: queryParameters,
        body: body,
      ),
    );
  }

  static void response(Response response) {
    instance.i(
      NetworkLogFormatter.response(
        method: response.requestOptions.method,
        url: response.requestOptions.uri.toString(),
        statusCode: response.statusCode,
        body: response.data,
      ),
    );
  }

  static void error(DioException err, {String? message}) {
    instance.e(
      NetworkLogFormatter.error(
        method: err.requestOptions.method,
        url: err.requestOptions.uri.toString(),
        statusCode: err.response?.statusCode,
        message: message ?? err.message,
        body: err.response?.data,
      ),
    );
  }

  static void errorResponse({
    required String method,
    required String url,
    required int? statusCode,
    String? message,
    dynamic body,
  }) {
    instance.e(
      NetworkLogFormatter.error(
        method: method,
        url: url,
        statusCode: statusCode,
        message: message,
        body: body,
      ),
    );
  }
}

class NetworkLogPrinter extends LogPrinter {
  @override
  List<String> log(LogEvent event) {
    final message = event.message.toString();
    return message.split('\n');
  }
}

class NetworkLogFormatter {
  static const _reset = '\x1B[0m';
  static const _bold = '\x1B[1m';
  static const _cyan = '\x1B[36m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _red = '\x1B[31m';
  static const _blue = '\x1B[34m';
  static const _gray = '\x1B[90m';
  static const _white = '\x1B[97m';

  static String extractMessage(dynamic body) {
    if (body is Map) {
      final responseData = body.cast<String, dynamic>();
      if (responseData['message'] != null) {
        return responseData['message'].toString();
      }
      if (responseData['error'] != null) {
        final error = responseData['error'];
        if (error is String) return error;
        if (error is Map && error['message'] != null) {
          return error['message'].toString();
        }
      }
      if (responseData['errors'] != null) {
        final errors = responseData['errors'];
        if (errors is Map) {
          final messages = <String>[];
          errors.forEach((_, value) {
            if (value is List) {
              messages.addAll(value.map((e) => e.toString()));
            } else {
              messages.add(value.toString());
            }
          });
          if (messages.isNotEmpty) return messages.join(', ');
        }
        if (errors is List && errors.isNotEmpty) {
          return errors.map((e) => e.toString()).join(', ');
        }
      }
    }
    return 'Request failed';
  }

  static String request({
    required String method,
    required String url,
    Map<String, dynamic> headers = const {},
    Map<String, dynamic> queryParameters = const {},
    dynamic body,
  }) {
    return _frame(
      title: '$_bold${_cyan}REQUEST$_reset',
      lines: [
        'Method: $_white$method$_reset',
        'URL: $_blue$url$_reset',
        ..._sectionLines('Headers', headers),
        if (queryParameters.isNotEmpty)
          ..._sectionLines('Query', queryParameters)
        else
          '${_gray}Query: {}$_reset',
        ..._sectionLines('Body', body),
      ],
    );
  }

  static String response({
    required String method,
    required String url,
    required int? statusCode,
    dynamic body,
  }) {
    return _frame(
      title: '$_bold${_cyan}RESPONSE$_reset',
      lines: [
        'Method: $_white$method$_reset',
        'URL: $_gray$url$_reset',
        'Status code: $_green${statusCode ?? 'unknown'}$_reset',
        '${_cyan}Data:$_reset',
        ..._splitLines(_formatValue(body, indentLevel: 1)),
      ],
    );
  }

  static String error({
    required String method,
    required String url,
    required int? statusCode,
    String? message,
    dynamic body,
  }) {
    return _frame(
      title: '$_bold${_red}ERROR$_reset',
      lines: [
        'Method: $_white$method$_reset',
        'URL: $_gray$url$_reset',
        'Status code: $_red${statusCode ?? 'unknown'}$_reset',
        'Message: $_yellow${message ?? 'Unknown error'}$_reset',
        if (body != null) ...[
          '${_cyan}Body:$_reset',
          ..._splitLines(_formatValue(body, indentLevel: 1)),
        ],
      ],
    );
  }

  static String _frame({required String title, required List<String> lines}) {
    final contentWidth = lines.fold<int>(_stripAnsi(title).length, (
      maxWidth,
      line,
    ) {
      final length = _stripAnsi(line).length;
      return length > maxWidth ? length : maxWidth;
    });
    final horizontal = '-' * (contentWidth + 2);
    final buffer = StringBuffer();

    buffer.writeln('+$horizontal+');
    buffer.writeln('| $title');
    for (final line in lines) {
      buffer.writeln('| $line');
    }
    buffer.writeln('+$horizontal+');
    return buffer.toString().trimRight();
  }

  static List<String> _sectionLines(String title, dynamic value) {
    return [
      '$_cyan$title:$_reset',
      ..._splitLines(_formatValue(value, indentLevel: 1)),
    ];
  }

  static List<String> _splitLines(String value) {
    return value.split('\n');
  }

  static String _stripAnsi(String value) {
    return value.replaceAll(RegExp(r'\x1B\[[0-9;]*m'), '');
  }

  static String _formatValue(dynamic value, {required int indentLevel}) {
    final indent = _indent(indentLevel);

    if (value == null) {
      return '$indent${_gray}null$_reset';
    }

    if (value is Map) {
      if (value.isEmpty) {
        return '$indent$_gray{}$_reset';
      }

      final buffer = StringBuffer();
      value.forEach((key, item) {
        if (_isScalar(item)) {
          buffer.writeln('$indent$_cyan$key$_reset: ${_formatScalar(item)}');
        } else {
          buffer.writeln('$indent$_cyan$key$_reset:');
          buffer.writeln(_formatValue(item, indentLevel: indentLevel + 1));
        }
      });
      return buffer.toString().trimRight();
    }

    if (value is FormData) {
      return _formatFormData(value, indentLevel: indentLevel);
    }

    if (value is Iterable) {
      final items = value.toList();
      if (items.isEmpty) {
        return '$indent$_gray[]$_reset';
      }

      final buffer = StringBuffer();
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final label = '$indent$_cyan[$i]$_reset';
        if (_isScalar(item)) {
          buffer.writeln('$label: ${_formatScalar(item)}');
        } else {
          buffer.writeln('$label:');
          buffer.writeln(_formatValue(item, indentLevel: indentLevel + 1));
        }
      }
      return buffer.toString().trimRight();
    }

    return '$indent${_formatScalar(value)}';
  }

  static String _formatFormData(FormData formData, {required int indentLevel}) {
    final indent = _indent(indentLevel);
    final buffer = StringBuffer();

    if (formData.fields.isEmpty && formData.files.isEmpty) {
      return '$indent${_gray}FormData{}$_reset';
    }

    if (formData.fields.isNotEmpty) {
      buffer.writeln('$indent${_cyan}fields$_reset:');
      for (final field in formData.fields) {
        buffer.writeln(
          '${_indent(indentLevel + 1)}$_cyan${field.key}$_reset: ${_formatScalar(field.value)}',
        );
      }
    }

    if (formData.files.isNotEmpty) {
      buffer.writeln('$indent${_cyan}files$_reset:');
      for (final file in formData.files) {
        buffer.writeln('${_indent(indentLevel + 1)}$_cyan${file.key}$_reset:');
        buffer.writeln(
          '${_indent(indentLevel + 2)}$_gray${file.value.filename ?? file.value.contentType?.toString() ?? 'file'}$_reset',
        );
      }
    }

    return buffer.toString().trimRight();
  }

  static bool _isScalar(dynamic value) {
    return value == null ||
        value is String ||
        value is num ||
        value is bool ||
        value is DateTime;
  }

  static String _formatScalar(dynamic value) {
    if (value == null) return '${_gray}null$_reset';
    if (value is bool) return '${value ? _green : _yellow}$value$_reset';
    if (value is num) return '$_blue$value$_reset';
    if (value is DateTime) return '$_blue${value.toIso8601String()}$_reset';
    return '$_white$value$_reset';
  }

  static String _indent(int level) => '  ' * level;
}
