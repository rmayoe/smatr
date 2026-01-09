import 'package:practae/routing/app_routes.dart';
import 'package:practae/utils/theme.dart';
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Practae',
      routerConfig: AppRoutes().router,
      theme: AppTheme().lightTheme(),
      debugShowCheckedModeBanner: false,
    );
  }
}
