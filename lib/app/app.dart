import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/features/plan/blocs/learn_plan_bloc.dart';
import 'package:practae/routing/app_routes.dart';
import 'package:practae/utils/theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LearnPlanBloc>(
      create: (_) => LearnPlanBloc()..loadPlans(),
      child: MaterialApp.router(
        title: 'Practae',
        routerConfig: AppRoutes().router,
        theme: AppTheme().lightTheme(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
