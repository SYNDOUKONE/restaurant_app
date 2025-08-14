import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import './widgets/benefit_card_widget.dart';
import './widgets/location_illustration_widget.dart';
import './widgets/page_indicator_widget.dart';
import './widgets/privacy_assurance_widget.dart';

class LocationPermissionOnboarding extends StatefulWidget {
  const LocationPermissionOnboarding({Key? key}) : super(key: key);

  @override
  State<LocationPermissionOnboarding> createState() =>
      _LocationPermissionOnboardingState();
}

class _LocationPermissionOnboardingState
    extends State<LocationPermissionOnboarding> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Find Restaurants Near You',
      'subtitle':
          'Discover amazing dining experiences in your neighborhood with personalized recommendations.',
      'illustration': 'restaurant_search',
    },
    {
      'title': 'Location-Based Recommendations',
      'subtitle':
          'Get precise restaurant suggestions based on your current location and preferences.',
      'illustration': 'location_pin',
    },
    {
      'title': 'Your Privacy Matters',
      'subtitle':
          'We only use your location to show nearby restaurants. Your data is secure and never shared.',
      'illustration': 'privacy_shield',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isLoading = true;
    });

    try {
      PermissionStatus permission = await Permission.location.request();

      if (permission.isGranted) {
        // Permission granted, check authentication
        _checkAuthenticationAndProceed();
      } else if (permission.isDenied) {
        // Permission denied, but still allow to proceed with limited functionality
        _showPermissionDialog();
      } else if (permission.isPermanentlyDenied) {
        // Permission permanently denied, show settings dialog
        _showSettingsDialog();
      }
    } catch (error) {
      // Handle permission request error
      _checkAuthenticationAndProceed();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _checkAuthenticationAndProceed() {
    if (AuthService.instance.isAuthenticated) {
      // User is authenticated, go to restaurant list
      Navigator.pushReplacementNamed(context, AppRoutes.restaurantList);
    } else {
      // User not authenticated, show auth options
      _showAuthOptionsDialog();
    }
  }

  void _showAuthOptionsDialog() {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text('Get Started',
                  style: GoogleFonts.inter(
                      fontSize: 20.sp, fontWeight: FontWeight.bold)),
              content: Text(
                  'Sign in to save your favorite restaurants and get personalized recommendations.',
                  style: GoogleFonts.inter(
                      fontSize: 14.sp, color: Colors.grey[600])),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacementNamed(
                          context, AppRoutes.restaurantList);
                    },
                    child: Text('Continue as Guest',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp, color: Colors.grey[600]))),
                ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.signIn);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8))),
                    child: Text('Sign In',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white))),
              ]);
        });
  }

  void _showPermissionDialog() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(children: [
                Icon(Icons.location_off, color: Colors.orange, size: 24.sp),
                SizedBox(width: 2.w),
                Text('Limited Features',
                    style: GoogleFonts.inter(
                        fontSize: 18.sp, fontWeight: FontWeight.bold)),
              ]),
              content: Text(
                  'Without location access, you can still browse restaurants but won\'t get personalized nearby recommendations.',
                  style: GoogleFonts.inter(
                      fontSize: 14.sp, color: Colors.grey[600])),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _requestLocationPermission();
                    },
                    child: Text('Try Again',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp, color: Colors.deepOrange))),
                ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _checkAuthenticationAndProceed();
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8))),
                    child: Text('Continue',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white))),
              ]);
        });
  }

  void _showSettingsDialog() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(children: [
                Icon(Icons.settings, color: Colors.red, size: 24.sp),
                SizedBox(width: 2.w),
                Text('Permission Required',
                    style: GoogleFonts.inter(
                        fontSize: 18.sp, fontWeight: FontWeight.bold)),
              ]),
              content: Text(
                  'Location permission has been permanently denied. Please enable it in Settings to get personalized restaurant recommendations.',
                  style: GoogleFonts.inter(
                      fontSize: 14.sp, color: Colors.grey[600])),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _checkAuthenticationAndProceed();
                    },
                    child: Text('Continue Without',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp, color: Colors.grey[600]))),
                ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      openAppSettings();
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8))),
                    child: Text('Open Settings',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white))),
              ]);
        });
  }

  void _nextPage() {
    if (_currentPage < _onboardingData.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _requestLocationPermission();
    }
  }

  void _skipToEnd() {
    _pageController.animateToPage(_onboardingData.length - 1,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
            child: Column(children: [
          // Skip Button
          Padding(
              padding: EdgeInsets.only(top: 2.h, right: 4.w),
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (_currentPage < _onboardingData.length - 1)
                  TextButton(
                      onPressed: _skipToEnd,
                      child: Text('Skip',
                          style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500))),
              ])),

          // Page View
          Expanded(
              child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _onboardingData.length,
                  itemBuilder: (context, index) {
                    final data = _onboardingData[index];
                    return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Illustration
                              LocationIllustrationWidget(),

                              SizedBox(height: 6.h),

                              // Title
                              Text(data['title']!,
                                  style: GoogleFonts.inter(
                                      fontSize: 26.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black),
                                  textAlign: TextAlign.center),

                              SizedBox(height: 2.h),

                              // Subtitle
                              Text(data['subtitle']!,
                                  style: GoogleFonts.inter(
                                      fontSize: 15.sp,
                                      color: Colors.grey[600],
                                      height: 1.4),
                                  textAlign: TextAlign.center),

                              SizedBox(height: 6.h),

                              // Benefits or Privacy Assurance
                              if (index == 0) ...[
                                BenefitCardWidget(
                                  title: 'Quick Discovery',
                                  description: 'Find restaurants instantly based on your location',
                                  iconName: 'search',
                                ),
                              ] else if (index == 2) ...[
                                PrivacyAssuranceWidget(),
                              ],
                            ]));
                  })),

          // Bottom Section
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              child: Column(children: [
                // Page Indicators
                PageIndicatorWidget(
                    currentPage: _currentPage,
                    totalPages: _onboardingData.length),

                SizedBox(height: 4.h),

                // Action Button
                SizedBox(
                    width: double.infinity,
                    height: 6.h,
                    child: ElevatedButton(
                        onPressed: _isLoading ? null : _nextPage,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0),
                        child: _isLoading
                            ? SizedBox(
                                width: 20.sp,
                                height: 20.sp,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white)))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                    Text(
                                        _currentPage ==
                                                _onboardingData.length - 1
                                            ? 'Enable Location'
                                            : 'Continue',
                                        style: GoogleFonts.inter(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white)),
                                    if (_currentPage ==
                                        _onboardingData.length - 1) ...[
                                      SizedBox(width: 2.w),
                                      Icon(Icons.location_on,
                                          color: Colors.white, size: 18.sp),
                                    ] else ...[
                                      SizedBox(width: 2.w),
                                      Icon(Icons.arrow_forward,
                                          color: Colors.white, size: 18.sp),
                                    ],
                                  ]))),

                // Auth buttons for non-authenticated users
                if (!AuthService.instance.isAuthenticated) ...[
                  SizedBox(height: 2.h),
                  Row(children: [
                    Expanded(
                        child: TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.signIn);
                            },
                            child: Text('Sign In',
                                style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    color: Colors.deepOrange,
                                    fontWeight: FontWeight.w500)))),
                    Text('•',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp, color: Colors.grey[400])),
                    Expanded(
                        child: TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.signUp);
                            },
                            child: Text('Sign Up',
                                style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    color: Colors.deepOrange,
                                    fontWeight: FontWeight.w500)))),
                  ]),
                ],
              ])),
        ])));
  }
}