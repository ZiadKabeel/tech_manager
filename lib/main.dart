import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'domain/cubits/employee_cubit.dart';
import 'domain/cubits/theme_cubit.dart'; // Import the new cubit
import 'presentation/screens/login_screen.dart';

void main() {
  runApp(const TechManagerApp());
}

class TechManagerApp extends StatelessWidget {
  const TechManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Use MultiBlocProvider to provide both Cubits
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => EmployeeCubit()..loadEmployees()),
        BlocProvider(create: (context) => ThemeCubit()), 
      ],
      // 2. Wrap MaterialApp in BlocBuilder to listen to ThemeMode changes
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Tech Manager',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
              useMaterial3: true,
            ),
            themeMode: themeMode, // 3. Apply the state from the Cubit
            home: LoginScreen(),
          );
        },
      ),
    );
  }
}