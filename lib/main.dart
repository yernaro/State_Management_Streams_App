import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'services/task_event_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final TaskEventService _taskEventService;
  late final TaskProvider _taskProvider;

  @override
  void initState() {
    super.initState();
    _taskEventService = TaskEventService();
    _taskProvider = TaskProvider(_taskEventService);
    _taskProvider.initialize();
  }

  @override
  void dispose() {
    _taskProvider.dispose();
    _taskEventService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TaskEventService>.value(value: _taskEventService),
        ChangeNotifierProvider<TaskProvider>.value(value: _taskProvider),
      ],
      child: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'State Management Streams App',
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.deepPurple,
              scaffoldBackgroundColor: const Color(0xFFF7F7FB),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
