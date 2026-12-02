import 'package:vgreen_mobile/core/error/failures.dart';

/// Discriminated union representing either a [Success] value or a [Failure].
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Err<T>;

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final value) => onSuccess(value),
      Err<T>(:final failure) => onFailure(failure),
    };
  }
}

/// Successful outcome containing [value].
final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

/// Failed outcome containing [failure].
final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
