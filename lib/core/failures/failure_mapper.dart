import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:prono_hockey/core/failures/failure.dart';

Failure mapError(Object error) => switch (error) {
  Failure() => error,
  SocketException() || TimeoutException() || http.ClientException() => NetworkFailure('$error'),
  FormatException() || TypeError() => DataFormatFailure('$error'),
  Object() => UnexpectedFailure('$error'),
};
