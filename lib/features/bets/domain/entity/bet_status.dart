sealed class BetStatus {
  const BetStatus();

  static const values = [Pending(), Won(), Lost(), Refunded()];
}

class Pending extends BetStatus {
  const Pending();

  @override
  bool operator ==(Object other) => other is Pending;

  @override
  int get hashCode => 1;
}

class Won extends BetStatus {
  const Won();

  @override
  bool operator ==(Object other) => other is Won;

  @override
  int get hashCode => 2;
}

class Lost extends BetStatus {
  const Lost();

  @override
  bool operator ==(Object other) => other is Lost;

  @override
  int get hashCode => 3;
}

class Refunded extends BetStatus {
  const Refunded();

  @override
  bool operator ==(Object other) => other is Refunded;

  @override
  int get hashCode => 4;
}
