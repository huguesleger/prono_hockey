import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_mapper.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';
import 'package:prono_hockey/features/matches/data/source/local_feed_cache.dart';
import 'package:prono_hockey/features/matches/data/source/remote_feed_source.dart';
import 'package:prono_hockey/features/performance/data/dto/performance_dto.dart';
import 'package:prono_hockey/features/performance/data/dto/performance_mapper.dart';
import 'package:prono_hockey/features/performance/domain/entity/performance_report.dart';
import 'package:prono_hockey/features/performance/domain/repository/performance_repository.dart';

class HttpPerformanceRepository implements PerformanceRepository {
  HttpPerformanceRepository({required RemoteFeedSource remote, required LocalFeedCache cache})
    : _remote = remote,
      _cache = cache;

  static const _file = 'performance.json';

  final RemoteFeedSource _remote;
  final LocalFeedCache _cache;

  @override
  TaskEither<Failure, PerformanceReport> loadPerformance() => _remote
      .fetch(_file)
      .flatMap(
        (body) => _parse(body, fromCache: false).flatMap((report) => _cache.save(_file, body).map((_) => report)),
      )
      .orElse(
        (failure) => _cache
            .read(_file)
            .flatMap((cached) => cached.match(() => TaskEither.left(failure), (body) => _parse(body, fromCache: true))),
      );

  TaskEither<Failure, PerformanceReport> _parse(String body, {required bool fromCache}) =>
      TaskEither<Failure, PerformanceDto>.fromEither(
        Either.tryCatch(() => PerformanceDto.fromJson(jsonDecode(body) as Json), (error, _) => mapError(error)),
      ).flatMap(
        (dto) => dto.schemaVersion > PerformanceDto.supportedSchema
            ? TaskEither.left(DataFormatFailure('schema_version ${dto.schemaVersion} non géré'))
            : TaskEither.right(dto.toDomain(fromCache: fromCache)),
      );
}
