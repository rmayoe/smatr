abstract class _Fail {
  String message;
  _Fail(this.message);
}

class Failure extends _Fail {
  Failure(String message) : super(message);

  @override
  String toString() => message;
}

class NotFoundError extends Failure {
  NotFoundError(String message) : super(message);
}
