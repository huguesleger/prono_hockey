import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';

class MatchFeed extends Equatable {
  const MatchFeed({required this.generatedAt, required this.matches, required this.fromCache});

  final DateTime generatedAt;
  final List<HockeyMatch> matches;
  final bool fromCache;

  @override
  List<Object?> get props => [generatedAt, matches, fromCache];
}
