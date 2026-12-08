import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/app/wrapper.dart';
import 'package:sleepypos/screens/auth/login_screen.dart';
import 'package:sleepypos/screens/dashboard/dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (context) =>
            const LoginScreen(), // Add const to screen widgets
        '/dashboard': (context) =>
            const Wrapper(content: DashboardScreen(), pageTitle: "Dashboard"),
      },
    );
  }
}
