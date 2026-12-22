import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_mapper.dart';

class RemoteFeedSource {
  RemoteFeedSource({required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 15);

  final String baseUrl;
  final http.Client _client;

  TaskEither<Failure, String> fetch(String file) =>
      TaskEither.tryCatch(
        () => _client.get(Uri.parse('$baseUrl/$file')).timeout(_timeout),
        (error, _) => mapError(error),
      ).flatMap(
        (response) => response.statusCode == 200
            ? TaskEither.right(response.body)
            : TaskEither.left(ServerFailure('HTTP ${response.statusCode} sur $file')),
      );
}
