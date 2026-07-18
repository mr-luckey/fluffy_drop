abstract class Failure {
  const Failure(this.message);
  final String message;
}

class LevelLoadFailure extends Failure {
  const LevelLoadFailure(super.message);
}

class PersistenceFailure extends Failure {
  const PersistenceFailure(super.message);
}
