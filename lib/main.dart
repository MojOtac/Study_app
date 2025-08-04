import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:study_app/database/local_database.dart';
import 'package:study_app/models/pomodoro_timer.dart';
import 'package:study_app/notifications/notification_service.dart';
import 'package:study_app/pages/clock_page.dart';
import 'package:study_app/pages/settings_page.dart';
import 'package:study_app/models/theme_provider.dart';

void main()  async{
    // Ensuer that data is initialized before running the app
    WidgetsFlutterBinding.ensureInitialized();
    final LocalDatabase db = LocalDatabase();
    await db.database;

    // Reset completed hours if needed
    await db.resetCompletedTimeIfNewDay(true);

    // Reset streak if needed
    await db.resetStreakIfNeeded();

    // Initialize theme
    final themeProvider = ThemeProvider();
    await themeProvider.initTheme();

    // Initialize timer
    final timer = PomodoroTimer();
    await timer.initializeFromDB();

    // Initialize notifications
    await NotificationService().init(); 

    // ask for notification permission
    await Permission.notification.request();

    runApp(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: timer,),
        ChangeNotifierProvider(create: (context) => themeProvider,),
        ChangeNotifierProvider.value(value: db,)
      ],
      child: const MyApp()
    ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ClockPage(),
      theme: themeProvider.themeData,
      routes: {
        '/clock_page' : (context) => ClockPage(),
        '/settings_page' : (context) => SettingsPage(),
      },
    );
  }
}