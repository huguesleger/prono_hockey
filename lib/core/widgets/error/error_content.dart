import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';

class ErrorContent {
  const ErrorContent({required this.title, required this.message});

  final String title;
  final String message;
}

extension FailureErrorContent on Failure {
  ErrorContent get errorContent => switch (this) {
    NetworkFailure() => ErrorContent(
      title: t.common.errorPage.network.title,
      message: t.common.errorPage.network.message,
    ),
    ServerFailure() || DataFormatFailure() || UnexpectedFailure() => ErrorContent(
      title: t.common.errorPage.generic.title,
      message: t.common.errorPage.generic.message,
    ),
  };
}
