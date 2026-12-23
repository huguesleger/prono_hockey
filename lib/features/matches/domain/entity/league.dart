sealed class League {
  const League();
}

class Nhl extends League {
  const Nhl();

  @override
  bool operator ==(Object other) => other is Nhl;

  @override
  int get hashCode => 1;
}

class Del extends League {
  const Del();

  @override
  bool operator ==(Object other) => other is Del;

  @override
  int get hashCode => 3;
}

class Magnus extends League {
  const Magnus();

  @override
  bool operator ==(Object other) => other is Magnus;

  @override
  int get hashCode => 2;
}
