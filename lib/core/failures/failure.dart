sealed class Failure {
  final String debugMessage;

  const Failure(this.debugMessage);

  @override
  String toString() => debugMessage;
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.debugMessage);
}

class ServerFailure extends Failure {
  const ServerFailure(super.debugMessage);
}

class DataFormatFailure extends Failure {
  const DataFormatFailure(super.debugMessage);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.debugMessage);
}
