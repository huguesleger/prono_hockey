import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/performance/domain/entity/performance_report.dart';

abstract interface class PerformanceRepository {
  TaskEither<Failure, PerformanceReport> loadPerformance();
}
