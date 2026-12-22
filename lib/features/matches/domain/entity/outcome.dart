sealed class Outcome {
  const Outcome();
}

class Home extends Outcome {
  const Home();

  @override
  bool operator ==(Object other) => other is Home;

  @override
  int get hashCode => 1;
}

class Draw extends Outcome {
  const Draw();

  @override
  bool operator ==(Object other) => other is Draw;

  @override
  int get hashCode => 2;
}

class Away extends Outcome {
  const Away();

  @override
  bool operator ==(Object other) => other is Away;

  @override
  int get hashCode => 3;
}

sealed class DoubleChance {
  const DoubleChance();
}

class HomeOrDraw extends DoubleChance {
  const HomeOrDraw();

  @override
  bool operator ==(Object other) => other is HomeOrDraw;

  @override
  int get hashCode => 1;
}

class DrawOrAway extends DoubleChance {
  const DrawOrAway();

  @override
  bool operator ==(Object other) => other is DrawOrAway;

  @override
  int get hashCode => 2;
}
