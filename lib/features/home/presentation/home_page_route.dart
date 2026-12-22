import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/features/home/presentation/home_screen.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/performance/domain/repository/performance_repository.dart';
import 'package:prono_hockey/features/performance/presentation/cubit/performance_cubit.dart';

class HomePageRoute extends StatelessWidget {
  const HomePageRoute({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (context) => MatchesCubit(repository: context.read<MatchesRepository>())..load()),
      BlocProvider(create: (context) => PerformanceCubit(repository: context.read<PerformanceRepository>())..load()),
    ],
    child: const HomeScreen(),
  );
}
