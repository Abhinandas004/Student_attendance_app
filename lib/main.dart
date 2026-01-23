import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/student_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Student Attendance',
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const InitialScreen(),
          );
        },
      ),
    );
  }
}

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  bool _isLoading = true;
  bool _splashDone = false;
  bool _onboardingComplete = false;
  String? _teacherName;
  String? _teacherEmail;
  int? _assignedClass;

  @override
  void initState() {
    super.initState();
    _checkAppStatus();
  }

  Future<void> _checkAppStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
    final teacherName = prefs.getString('teacher_name');
    final teacherEmail = prefs.getString('teacher_email');
    final assignedClass = prefs.getInt('assigned_class');

    setState(() {
      _onboardingComplete = onboardingComplete;
      _teacherName = teacherName;
      _teacherEmail = teacherEmail;
      _assignedClass = assignedClass;
      _isLoading = false;
    });
  }

  void _finishOnboarding() {
    setState(() {
      _onboardingComplete = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || !_splashDone) {
      return SplashScreen(
        onInitializationComplete: () {
          setState(() {
            _splashDone = true;
          });
        },
      );
    }

    if (!_onboardingComplete) {
      return OnboardingScreen(onComplete: _finishOnboarding);
    }

    if (_teacherName != null && _assignedClass != null) {
      return MainScreen(
        teacherName: _teacherName!,
        teacherEmail: _teacherEmail ?? '',
        assignedClass: _assignedClass!,
      );
    } else {
      return const AuthScreen();
    }
  }
}
