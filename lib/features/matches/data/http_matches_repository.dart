import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_mapper.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_mapper.dart';
import 'package:prono_hockey/features/matches/data/source/local_feed_cache.dart';
import 'package:prono_hockey/features/matches/data/source/remote_feed_source.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';

class HttpMatchesRepository implements MatchesRepository {
  HttpMatchesRepository({required RemoteFeedSource remote, required LocalFeedCache cache})
    : _remote = remote,
      _cache = cache;

  static const _file = 'upcoming.json';

  final RemoteFeedSource _remote;
  final LocalFeedCache _cache;

  @override
  TaskEither<Failure, MatchFeed> loadUpcoming() => _remote
      .fetch(_file)
      .flatMap((body) => _parse(body, fromCache: false).flatMap((feed) => _cache.save(_file, body).map((_) => feed)))
      .orElse((failure) => _fromCache(failure));

  TaskEither<Failure, MatchFeed> _fromCache(Failure original) => _cache
      .read(_file)
      .flatMap((cached) => cached.match(() => TaskEither.left(original), (body) => _parse(body, fromCache: true)));

  TaskEither<Failure, MatchFeed> _parse(String body, {required bool fromCache}) =>
      TaskEither<Failure, UpcomingDto>.fromEither(
        Either.tryCatch(() => UpcomingDto.fromJson(jsonDecode(body) as Json), (error, _) => mapError(error)),
      ).flatMap(
        (dto) => dto.schemaVersion > UpcomingDto.supportedSchema
            ? TaskEither.left(DataFormatFailure('schema_version ${dto.schemaVersion} non géré'))
            : TaskEither.right(dto.toDomain(fromCache: fromCache)),
      );
}
