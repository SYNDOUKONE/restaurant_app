import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/location_permission_onboarding/location_permission_onboarding.dart';
import '../presentation/user_favorites/user_favorites.dart';
import '../presentation/restaurant_list/restaurant_list.dart';
import '../presentation/write_review/write_review.dart';
// Auth imports
import '../presentation/auth/signin_screen.dart';
import '../presentation/auth/signup_screen.dart';
import '../presentation/auth/forgot_password_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String locationPermissionOnboarding =
      '/location-permission-onboarding';
  static const String userFavorites = '/user-favorites';
  static const String restaurantList = '/restaurant-list';
  static const String writeReview = '/write-review';

  // Auth routes
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String forgotPassword = '/forgot-password';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    locationPermissionOnboarding: (context) =>
        const LocationPermissionOnboarding(),
    userFavorites: (context) => const UserFavorites(),
    restaurantList: (context) => const RestaurantList(),
    writeReview: (context) => const WriteReview(),

    // Auth routes
    signIn: (context) => const SignInScreen(),
    signUp: (context) => const SignUpScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    // TODO: Add your other routes here
  };
}
