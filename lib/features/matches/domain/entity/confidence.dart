sealed class Confidence {
  const Confidence();

  int get rank;
}

class High extends Confidence {
  const High();

  @override
  int get rank => 3;

  @override
  bool operator ==(Object other) => other is High;

  @override
  int get hashCode => rank;
}

class Medium extends Confidence {
  const Medium();

  @override
  int get rank => 2;

  @override
  bool operator ==(Object other) => other is Medium;

  @override
  int get hashCode => rank;
}

class Low extends Confidence {
  const Low();

  @override
  int get rank => 1;

  @override
  bool operator ==(Object other) => other is Low;

  @override
  int get hashCode => rank;
}
