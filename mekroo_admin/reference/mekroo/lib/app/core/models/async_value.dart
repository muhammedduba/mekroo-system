import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/layouts/app_status/app_loading_layout.dart';
import 'package:mekroo/app/core/error/app_exception_handler.dart';
import 'package:mekroo/app/core/error/app_exceptions.dart';

abstract class AsyncValue<T> {
  const AsyncValue._();

  const factory AsyncValue.data(T value) = AsyncData<T>;
  const factory AsyncValue.loading() = AsyncLoading<T>;
  const factory AsyncValue.error(Object error, StackTrace stackTrace) =
      AsyncError<T>;

  static Future<AsyncValue<T>> guard<T>(
    Future<T> Function() future, [
    bool Function(Object)? test,
  ]) async {
    try {
      return AsyncValue.data(await future());
    } catch (err, stack) {
      if (test == null || test(err)) {
        return AsyncValue.error(err, stack);
      }
      Error.throwWithStackTrace(err, stack);
    }
  }

  R map<R>({
    required R Function(AsyncData<T> data) data,
    required R Function(AsyncError<T> error) error,
    required R Function(AsyncLoading<T> loading) loading,
  });

  bool get isLoading;
  bool get hasValue;
  T? get value;
  Object? get error;
  StackTrace? get stackTrace;

  T get requireValue {
    if (hasValue) return value as T;
    throw StateError(
      'Tried to call `requireValue` on an `AsyncValue` that has no value: $this',
    );
  }

  T? get valueOrNull {
    if (hasValue) return value;
    return null;
  }

  bool get isRefreshing =>
      isLoading && (hasValue || hasError) && this is! AsyncLoading;

  bool get isReloading => (hasValue || hasError) && this is AsyncLoading;

  bool get hasError => error != null;

  AsyncData<T>? get asData {
    return map(data: (d) => d, error: (e) => null, loading: (l) => null);
  }

  AsyncError<T>? get asError =>
      map(data: (_) => null, error: (e) => e, loading: (_) => null);

  R when<R>({
    bool skipLoadingOnReload = false,
    bool skipLoadingOnRefresh = true,
    bool skipError = false,
    required R Function(T data) data,
    required R Function(Object error, StackTrace stackTrace) error,
    required R Function() loading,
  }) {
    if (isLoading) {
      bool skip;
      if (isRefreshing) {
        skip = skipLoadingOnRefresh;
      } else if (isReloading) {
        skip = skipLoadingOnReload;
      } else {
        skip = false;
      }
      if (!skip) return loading();
    }

    if (hasError && (!hasValue || !skipError)) {
      return error(this.error!, stackTrace!);
    }

    return data(requireValue);
  }

  Widget whenWithStateHandling({
    required Widget Function(T data) data,
    Widget Function()? loading,
  }) {
    return when(
      data: data,
      loading: loading ?? () => const AppLoadingLayout(),
      error: (err, stack) {
        AppException appException = AppExceptionHandler.handleError(
          err,
          stack,
        );
        return Center(child: Text(appException.message));
      },
    );
  }
}

class AsyncData<T> extends AsyncValue<T> {
  const AsyncData(T value)
      : this._(value, isLoading: false, error: null, stackTrace: null);

  const AsyncData._(
    this.value, {
    required this.isLoading,
    required this.error,
    required this.stackTrace,
  }) : super._();

  @override
  final T value;

  @override
  bool get hasValue => true;

  @override
  final bool isLoading;

  @override
  final Object? error;

  @override
  final StackTrace? stackTrace;

  @override
  R map<R>({
    required R Function(AsyncData<T> data) data,
    required R Function(AsyncError<T> error) error,
    required R Function(AsyncLoading<T> loading) loading,
  }) {
    return data(this);
  }
}

class AsyncLoading<T> extends AsyncValue<T> {
  const AsyncLoading()
      : hasValue = false,
        value = null,
        error = null,
        stackTrace = null,
        super._();

  @override
  bool get isLoading => true;

  @override
  final bool hasValue;

  @override
  final T? value;

  @override
  final Object? error;

  @override
  final StackTrace? stackTrace;

  @override
  R map<R>({
    required R Function(AsyncData<T> data) data,
    required R Function(AsyncError<T> error) error,
    required R Function(AsyncLoading<T> loading) loading,
  }) {
    return loading(this);
  }
}

class AsyncError<T> extends AsyncValue<T> {
  const AsyncError(Object error, StackTrace stackTrace)
      : this._(
          error,
          stackTrace: stackTrace,
          isLoading: false,
          hasValue: false,
          value: null,
        );

  const AsyncError._(
    this.error, {
    required this.stackTrace,
    T? value,
    required this.hasValue,
    required this.isLoading,
    // ignore: prefer_initializing_formals
  })  : _value = value,
        super._();

  @override
  final bool isLoading;

  @override
  final bool hasValue;

  // ignore: prefer_initializing_formals
  final T? _value;

  @override
  T? get value {
    if (!hasValue) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    return _value;
  }

  @override
  final Object error;

  @override
  final StackTrace stackTrace;

  @override
  R map<R>({
    required R Function(AsyncData<T> data) data,
    required R Function(AsyncError<T> error) error,
    required R Function(AsyncLoading<T> loading) loading,
  }) {
    return error(this);
  }
}
