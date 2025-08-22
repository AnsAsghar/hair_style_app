sealed class Result<T> {
  const Result();
  R when<R>(
      {required R Function(T data) ok, required R Function(Failure err) err});
}

class Ok<T> extends Result<T> {
  const Ok(this.data);
  final T data;
  @override
  R when<R>(
          {required R Function(T data) ok,
          required R Function(Failure err) err}) =>
      ok(data);
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
  @override
  R when<R>(
          {required R Function(T data) ok,
          required R Function(Failure err) err}) =>
      err(failure);
}

class Failure {
  const Failure(this.message, {this.code});
  final String message;
  final String? code;
  @override
  String toString() => 'Failure($code): $message';
}
