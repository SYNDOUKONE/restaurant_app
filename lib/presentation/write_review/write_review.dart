import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/photo_upload_widget.dart';
import './widgets/privacy_toggle_widget.dart';
import './widgets/restaurant_header_widget.dart';
import './widgets/review_text_widget.dart';
import './widgets/star_rating_widget.dart';
import './widgets/visit_date_widget.dart';

class WriteReview extends StatefulWidget {
  const WriteReview({Key? key}) : super(key: key);

  @override
  State<WriteReview> createState() => _WriteReviewState();
}

class _WriteReviewState extends State<WriteReview>
    with TickerProviderStateMixin {
  // Form data
  int _rating = 0;
  String _reviewText = "";
  List<XFile> _photos = [];
  DateTime? _visitDate;
  bool _isAnonymous = false;
  bool _isLoading = false;

  // Animation controllers
  late AnimationController _successAnimationController;
  late Animation<double> _successAnimation;

  // Mock restaurant data
  final Map<String, dynamic> _restaurant = {
    "id": 1,
    "name": "Le Petit Bistrot",
    "address": "15 Rue de la Paix, 75001 Paris",
    "image":
        "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    "cuisine": "Française",
    "rating": 4.2,
    "priceRange": "€€",
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadDraft();
  }

  void _initializeAnimations() {
    _successAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _successAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _successAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _successAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftKey = 'review_draft_${_restaurant["id"]}';
      final draftJson = prefs.getString(draftKey);

      if (draftJson != null) {
        final draft = json.decode(draftJson) as Map<String, dynamic>;
        setState(() {
          _rating = draft['rating'] as int? ?? 0;
          _reviewText = draft['reviewText'] as String? ?? "";
          _isAnonymous = draft['isAnonymous'] as bool? ?? false;
          if (draft['visitDate'] != null) {
            _visitDate = DateTime.parse(draft['visitDate'] as String);
          }
        });
      }
    } catch (e) {
      // Silent fail - draft loading is not critical
    }
  }

  Future<void> _saveDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftKey = 'review_draft_${_restaurant["id"]}';
      final draft = {
        'rating': _rating,
        'reviewText': _reviewText,
        'isAnonymous': _isAnonymous,
        'visitDate': _visitDate?.toIso8601String(),
        'timestamp': DateTime.now().toIso8601String(),
      };
      await prefs.setString(draftKey, json.encode(draft));
    } catch (e) {
      // Silent fail - draft saving is not critical
    }
  }

  Future<void> _clearDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftKey = 'review_draft_${_restaurant["id"]}';
      await prefs.remove(draftKey);
    } catch (e) {
      // Silent fail
    }
  }

  bool get _canSubmit => _rating > 0 && !_isLoading;

  void _onRatingChanged(int rating) {
    setState(() {
      _rating = rating;
    });
    _saveDraft();
  }

  void _onTextChanged(String text) {
    setState(() {
      _reviewText = text;
    });
    _saveDraft();
  }

  void _onPhotosChanged(List<XFile> photos) {
    setState(() {
      _photos = photos;
    });
  }

  void _onDateChanged(DateTime? date) {
    setState(() {
      _visitDate = date;
    });
    _saveDraft();
  }

  void _onPrivacyToggled(bool isAnonymous) {
    setState(() {
      _isAnonymous = isAnonymous;
    });
    _saveDraft();
  }

  Future<void> _submitReview() async {
    if (!_canSubmit) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Mock review data
      final reviewData = {
        'restaurantId': _restaurant["id"],
        'rating': _rating,
        'reviewText': _reviewText.trim(),
        'photos': _photos.map((photo) => photo.path).toList(),
        'visitDate': _visitDate?.toIso8601String(),
        'isAnonymous': _isAnonymous,
        'timestamp': DateTime.now().toIso8601String(),
        'userId': _isAnonymous ? null : 'user_123',
        'userName': _isAnonymous ? null : 'Marie Dubois',
      };

      // Save review locally for demo
      final prefs = await SharedPreferences.getInstance();
      final reviewsKey = 'restaurant_reviews_${_restaurant["id"]}';
      final existingReviews = prefs.getStringList(reviewsKey) ?? [];
      existingReviews.add(json.encode(reviewData));
      await prefs.setStringList(reviewsKey, existingReviews);

      // Clear draft
      await _clearDraft();

      // Show success animation
      await _showSuccessAnimation();

      // Navigate back with success
      if (mounted) {
        Navigator.pop(context, {
          'success': true,
          'review': reviewData,
        });
      }
    } catch (e) {
      _showErrorDialog(
          "Une erreur est survenue lors de la publication de votre avis. Veuillez réessayer.");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showSuccessAnimation() async {
    HapticFeedback.mediumImpact();
    await _successAnimationController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Erreur"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    if (_rating == 0 && _reviewText.trim().isEmpty && _photos.isEmpty) {
      Navigator.pop(context);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Annuler l'avis"),
        content: Text(
            "Voulez-vous vraiment annuler ? Vos modifications seront sauvegardées comme brouillon."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Continuer"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close review screen
            },
            child: Text(
              "Annuler",
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: AppTheme.lightTheme.appBarTheme.elevation,
        leading: TextButton(
          onPressed: _showCancelDialog,
          child: Text(
            "Annuler",
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        leadingWidth: 20.w,
        title: Text(
          "Nouvel avis",
          style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 4.w),
            child: ElevatedButton(
              onPressed: _canSubmit ? _submitReview : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _canSubmit
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.3),
                foregroundColor: _canSubmit
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.6),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2.w),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 4.w,
                      height: 4.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      "Publier",
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                RestaurantHeaderWidget(restaurant: _restaurant),
                SizedBox(height: 4.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Column(
                    children: [
                      StarRatingWidget(
                        rating: _rating,
                        onRatingChanged: _onRatingChanged,
                      ),
                      SizedBox(height: 6.h),
                      ReviewTextWidget(
                        text: _reviewText,
                        onTextChanged: _onTextChanged,
                      ),
                      SizedBox(height: 4.h),
                      PhotoUploadWidget(
                        photos: _photos,
                        onPhotosChanged: _onPhotosChanged,
                      ),
                      SizedBox(height: 4.h),
                      VisitDateWidget(
                        selectedDate: _visitDate,
                        onDateChanged: _onDateChanged,
                      ),
                      SizedBox(height: 4.h),
                      PrivacyToggleWidget(
                        isAnonymous: _isAnonymous,
                        onToggleChanged: _onPrivacyToggled,
                      ),
                      SizedBox(height: 8.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: AppTheme.lightTheme.scaffoldBackgroundColor
                  .withValues(alpha: 0.8),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(4.w),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightTheme.colorScheme.shadow,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        "Publication en cours...",
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          AnimatedBuilder(
            animation: _successAnimation,
            builder: (context, child) {
              if (_successAnimation.value == 0) return const SizedBox.shrink();

              return Container(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.9),
                child: Center(
                  child: Transform.scale(
                    scale: _successAnimation.value,
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        shape: BoxShape.circle,
                      ),
                      child: CustomIconWidget(
                        iconName: 'check',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 16.w,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
