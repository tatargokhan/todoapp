import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'providers/task_provider.dart';
import 'providers/notification_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/name_input_screen.dart';
import 'screens/main_navigation.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Add global error handler for shadow-related errors
  FlutterError.onError = (FlutterErrorDetails details) {
    // Check if this is a shadow blur radius error
    if (details.exception.toString().contains('Text shadow blur radius should be non-negative') ||
        details.exception.toString().contains('dart:ui/painting.dart')) {
      debugPrint('Shadow error caught and handled: ${details.exception}');
      debugPrint('Error context: ${details.context}');
      debugPrint('Stack trace: ${details.stack}');
      // Don't crash the app for shadow errors
      return;
    }
    // For other errors, use default handling
    FlutterError.presentError(details);
  };
  
  // Initialize notification provider
  final notificationProvider = NotificationProvider();
  await notificationProvider.loadNotificationSettings();
  
  // Initialize task provider and link notification provider
  final taskProvider = TaskProvider();
  taskProvider.setNotificationProvider(notificationProvider);
  
  await NotificationService().initialize(notificationProvider);
  runApp(MyApp(
    notificationProvider: notificationProvider,
    taskProvider: taskProvider,
  ));
}

class MyApp extends StatelessWidget {
  final NotificationProvider notificationProvider;
  final TaskProvider taskProvider;
  
  const MyApp({
    super.key, 
    required this.notificationProvider,
    required this.taskProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider.value(value: taskProvider),
        ChangeNotifierProvider.value(value: notificationProvider),
      ],
      child: MaterialApp(
        title: 'TaskFlow',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AppNavigator(),
        routes: {
          '/name-input': (context) => const NameInputScreen(),
          '/home': (context) => const MainNavigationScreen(),
        },
      ),
    );
  }
}

class AppNavigator extends StatefulWidget {
  const AppNavigator({super.key});

  @override
  State<AppNavigator> createState() => _AppNavigatorState();
}

class _AppNavigatorState extends State<AppNavigator> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  Future<void> _checkUserStatus() async {
    await Future.delayed(const Duration(seconds: 2)); // Splash screen duration
    
    if (mounted) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.loadUser();
      
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SplashScreen();
    }

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        if (userProvider.hasUser) {
          return const MainNavigationScreen();
        } else {
          return const NameInputScreen();
        }
      },
    );
  }
}
