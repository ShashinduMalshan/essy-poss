/// Typed domain result wrapper preventing unhandled exceptions across UI/repository boundaries.
sealed class PosResult<T> {
  const PosResult();
}

final class PosSuccess<T> extends PosResult<T> {
  const PosSuccess(this.data);

  final T data;
}

final class PosError<T> extends PosResult<T> {
  const PosError(this.message, {this.code});

  final String message;
  final String? code;
}
