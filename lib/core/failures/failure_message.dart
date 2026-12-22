import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';

String failureMessage(Failure failure) => switch (failure) {
  NetworkFailure() => t.common.error.network,
  ServerFailure() || DataFormatFailure() || UnexpectedFailure() => t.common.error.generic,
};
