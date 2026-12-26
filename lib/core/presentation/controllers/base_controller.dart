import 'package:flutter/foundation.dart';

import '../../di/injection_container.dart';
import '../../domain/errors/codes_error.dart';
import '../../domain/errors/custom_error.dart';
import '../../domain/errors/error_logger.dart';
import '../../infrastructure/errors/error_normalizer.dart';

typedef ValidationErrorMap = Map<String, String>;

abstract class BaseController<T> extends ChangeNotifier {
  final ErrorLogger _errorLogger;

  bool _isLoading = false;
  String? _errorMessage;
  T? _data;
  bool _isDisposed = false;

  final ValidationErrorMap _validationErrors = {};

  BaseController({ErrorLogger? errorLogger})
    : _errorLogger = errorLogger ?? sl<ErrorLogger>();

  /// Una carga que termina después de cerrar la pantalla (o la app) no
  /// debe avisar a un controller ya destruido.
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  T? get data => _data;

  ValidationErrorMap get validationErrors =>
      Map.unmodifiable(_validationErrors);

  @protected
  void setLoading({required bool isLoading}) {
    _isLoading = isLoading;
    notifyListeners();
  }

  @protected
  void setError(String message) {
    _errorMessage = message;
    _isLoading = false;
    notifyListeners();
  }

  @protected
  void setData(T data) {
    _data = data;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearFieldError(String path) {
    if (_validationErrors.containsKey(path)) {
      _validationErrors.remove(path);
      notifyListeners();
    }
  }

  void clearValidationErrors() {
    if (_validationErrors.isNotEmpty) {
      _validationErrors.clear();
      notifyListeners();
    }
  }

  @protected
  Future<void> executeUseCase(Future<void> Function() action) async {
    setLoading(isLoading: true);
    _validationErrors.clear();
    _errorMessage = null;

    try {
      await action();
    } catch (error, stackTrace) {
      final CustomError customError = toCustomError(error);

      _recordIfUnexpected(
        error: error,
        stackTrace: stackTrace,
        shownMessage: customError.message,
      );
      _showError(customError);
    }
  }

  /// Un [CustomError] ya fue registrado por quien ocultó el error original
  /// (p. ej. la base) o es un error de negocio; solo se registra lo inesperado.
  void _recordIfUnexpected({
    required Object error,
    required StackTrace stackTrace,
    required String shownMessage,
  }) {
    if (error is CustomError) {
      return;
    }

    _errorLogger.record(
      error,
      stackTrace,
      source: ErrorSource.controller,
      shownMessage: shownMessage,
    );
  }

  void _showError(CustomError error) {
    final bool isValidation =
        error.statusCode == kErrorCodes.badRequest && error.errors.isNotEmpty;

    if (isValidation) {
      _setValidationErrors(error);
    }

    if (_validationErrors.isNotEmpty) {
      setLoading(isLoading: false);
    } else {
      setError(error.message);
    }
  }

  void _setValidationErrors(CustomError error) {
    for (final errorRecord in error.errors) {
      if (errorRecord.path.isNotEmpty) {
        _validationErrors[errorRecord.path] = errorRecord.message;
      }
    }
  }
}
