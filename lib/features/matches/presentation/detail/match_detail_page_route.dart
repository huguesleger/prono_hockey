import 'package:flutter/material.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/presentation/detail/match_detail_screen.dart';

class MatchDetailPageRoute extends StatelessWidget {
  const MatchDetailPageRoute({super.key, required this.match});

  static Route<void> route(HockeyMatch match) => MaterialPageRoute(builder: (_) => MatchDetailPageRoute(match: match));

  final HockeyMatch match;

  @override
  Widget build(BuildContext context) => MatchDetailScreen(match: match);
}
