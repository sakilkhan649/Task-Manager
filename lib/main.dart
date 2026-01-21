import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

import 'core/app_theme.dart';
import 'data/datasources/database_helper.dart';
import 'data/repositories/task_repository_impl.dart';
import 'presentation/blocs/task_bloc.dart';
import 'presentation/blocs/task_event.dart';
import 'presentation/pages/home_screen.dart';
import 'presentation/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Ensure DB is initialized
  await DatabaseHelper.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        RepositoryProvider(
          create: (_) => TaskRepositoryImpl(databaseHelper: DatabaseHelper.instance),
        ),
      ],
      child: Builder(
        builder: (context) {
          return BlocProvider(
            create: (context) => TaskBloc(
              taskRepository: RepositoryProvider.of<TaskRepositoryImpl>(context),
            )..add(LoadTasks()),
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return MaterialApp(
                  title: 'Task Manager',
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeProvider.themeMode,
                  home: const HomeScreen(),
                );
              },
            ),
          );
        }
      ),
    );
  }
}
