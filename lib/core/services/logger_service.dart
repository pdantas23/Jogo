import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Serviço de logs estruturado do aplicativo.
///
/// - [debug]: apenas em modo debug (removido em release via kDebugMode)
/// - [info]: eventos relevantes de fluxo
/// - [warning]: situações inesperadas mas recuperáveis
/// - [error]: falhas — sempre com stackTrace, enviado ao Sentry em produção
///
/// Formato: `[FEATURE][ACTION] mensagem — {extra}`
abstract final class AppLogger {
  static final _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: kDebugMode ? Level.debug : Level.warning,
  );

  /// Log de debug — visível apenas em modo debug.
  static void debug(String message, {Object? extra}) {
    if (kDebugMode) _logger.d(_format(message, extra));
  }

  /// Log informativo.
  static void info(String message, {Object? extra}) {
    _logger.i(_format(message, extra));
  }

  /// Log de aviso — situação inesperada mas recuperável.
  static void warning(String message, {Object? extra}) {
    _logger.w(_format(message, extra));
  }

  /// Log de erro — sempre acompanhado de stackTrace.
  static void error(
    String message, {
    Object? extra,
    StackTrace? stackTrace,
  }) {
    _logger.e(_format(message, extra), stackTrace: stackTrace);
    // TODO(T04): capturar com Sentry.captureException em produção
  }

  static String _format(String message, Object? extra) =>
      extra != null ? '$message — $extra' : message;
}
