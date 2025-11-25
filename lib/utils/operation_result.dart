sealed class Result<S, E> {
  const Result();

  bool get isSuccess => this is Success<S, E>;
  bool get isFailure => this is Failure<S, E>;

  S get success => (this as Success<S, E>).value;
  E get failure => (this as Failure<S, E>).error;
}

class Success<S, E> extends Result<S, E> {
  final S value;
  const Success(this.value);
}

class Failure<S, E> extends Result<S, E> {
  final E error;
  const Failure(this.error);
}
