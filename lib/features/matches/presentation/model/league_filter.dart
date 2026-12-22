import 'package:prono_hockey/features/matches/domain/entity/league.dart';

sealed class LeagueFilter {
  const LeagueFilter();

  static const values = [AllLeagues(), OnlyNhl(), OnlyMagnus()];

  bool accepts(League league) => switch (this) {
    AllLeagues() => true,
    OnlyNhl() => league is Nhl,
    OnlyMagnus() => league is Magnus,
  };
}

class AllLeagues extends LeagueFilter {
  const AllLeagues();

  @override
  bool operator ==(Object other) => other is AllLeagues;

  @override
  int get hashCode => 1;
}

class OnlyNhl extends LeagueFilter {
  const OnlyNhl();

  @override
  bool operator ==(Object other) => other is OnlyNhl;

  @override
  int get hashCode => 2;
}

class OnlyMagnus extends LeagueFilter {
  const OnlyMagnus();

  @override
  bool operator ==(Object other) => other is OnlyMagnus;

  @override
  int get hashCode => 3;
}
