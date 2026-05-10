/// Đơn vị cho Result không trả về giá trị.
class Unit {
  const Unit._();
  static const unit = Unit._();
}

/// Kiểu Result để chuẩn hóa xử lý lỗi thay vì dùng exception.
/// Giúp buộc caller xử lý cả trường hợp thành công và thất bại.
sealed class Result<T, E> {
  const Result();

  R when<R>({
    required R Function(T value) success,
    required R Function(E error) failure,
  });

  bool get isSuccess => this is Success<T, E>;
  bool get isFailure => this is Failure<T, E>;

  T? get valueOrNull => switch (this) {
        Success(:final value) => value,
        Failure() => null,
      };

  E? get errorOrNull => switch (this) {
        Success() => null,
        Failure(:final error) => error,
      };
}

final class Success<T, E> extends Result<T, E> {
  final T value;

  const Success(this.value);

  @override
  R when<R>({
    required R Function(T value) success,
    required R Function(E error) failure,
  }) =>
      success(value);
}

final class Failure<T, E> extends Result<T, E> {
  final E error;

  const Failure(this.error);

  @override
  R when<R>({
    required R Function(T value) success,
    required R Function(E error) failure,
  }) =>
      failure(error);
}
