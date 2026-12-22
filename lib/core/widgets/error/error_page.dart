import 'package:flutter/material.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/widgets/error/error_view.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key, required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ErrorView(failure: failure, onRetry: onRetry),
  );
}
