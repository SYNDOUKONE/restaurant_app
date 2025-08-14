import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_export.dart';
import '../widgets/custom_error_widget.dart';
import './services/auth_service.dart';
import './services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  try {
    await SupabaseService.initialize();
  } catch (e) {
    debugPrint('Failed to initialize Supabase: $e');
  }

  // 🚨 CRITICAL: Custom error handling - DO NOT REMOVE
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return CustomErrorWidget(
      errorDetails: details,
    );
  };
  // 🚨 CRITICAL: Device orientation lock - DO NOT REMOVE
  Future.wait([
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
  ]).then((value) {
    runApp(MyApp());
  });
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, screenType) {
      return MaterialApp(
        title: 'restaurantfinder',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        // 🚨 CRITICAL: NEVER REMOVE OR MODIFY
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(1.0),
            ),
            child: AuthListener(child: child!),
          );
        },
        // 🚨 END CRITICAL SECTION
        debugShowCheckedModeBanner: false,
        routes: AppRoutes.routes,
        initialRoute: AppRoutes.initial,
      );
    });
  }
}

class AuthListener extends StatefulWidget {
  final Widget child;

  const AuthListener({Key? key, required this.child}) : super(key: key);

  @override
  State<AuthListener> createState() => _AuthListenerState();
}

class _AuthListenerState extends State<AuthListener> {
  @override
  void initState() {
    super.initState();
    _setupAuthListener();
  }

  void _setupAuthListener() {
    AuthService.instance.authStateStream.listen((AuthState state) {
      final event = state.event;
      if (!mounted) return;

      switch (event) {
        case AuthChangeEvent.signedIn:
          // User signed in successfully
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.restaurantList,
            (route) => false,
          );
          break;
        case AuthChangeEvent.signedOut:
          // User signed out
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.locationPermissionOnboarding,
            (route) => false,
          );
          break;
        case AuthChangeEvent.tokenRefreshed:
          // Token refreshed - no action needed
          break;
        default:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
