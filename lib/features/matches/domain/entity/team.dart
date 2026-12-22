import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class Team extends Equatable {
  const Team({required this.id, required this.abbrev, required this.name, required this.logoUrl});

  final int id;
  final String abbrev;
  final String name;
  final Option<String> logoUrl;

  @override
  List<Object?> get props => [id, abbrev, name, logoUrl];
}
