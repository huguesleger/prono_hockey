sealed class MatchStatus {
  const MatchStatus();
}

class Upcoming extends MatchStatus {
  const Upcoming();
}

class Live extends MatchStatus {
  const Live();
}

class Finished extends MatchStatus {
  const Finished();
}

sealed class MatchEnd {
  const MatchEnd();
}

class Regulation extends MatchEnd {
  const Regulation();
}

class Overtime extends MatchEnd {
  const Overtime();
}

class Shootout extends MatchEnd {
  const Shootout();
}
