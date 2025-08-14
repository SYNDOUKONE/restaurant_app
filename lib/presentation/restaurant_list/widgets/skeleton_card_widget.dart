import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class SkeletonCardWidget extends StatefulWidget {
  const SkeletonCardWidget({Key? key}) : super(key: key);

  @override
  State<SkeletonCardWidget> createState() => _SkeletonCardWidgetState();
}

class _SkeletonCardWidgetState extends State<SkeletonCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: EdgeInsets.all(3.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSkeletonImage(),
            SizedBox(width: 3.w),
            Expanded(
              child: _buildSkeletonContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonImage() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 20.w,
          height: 15.h,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.outline
                .withValues(alpha: _animation.value * 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonLine(width: 60.w, height: 2.h),
        SizedBox(height: 0.5.h),
        _buildSkeletonLine(width: 40.w, height: 1.5.h),
        SizedBox(height: 1.h),
        Row(
          children: [
            _buildSkeletonLine(width: 20.w, height: 1.5.h),
            SizedBox(width: 2.w),
            _buildSkeletonLine(width: 15.w, height: 1.5.h),
          ],
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            _buildSkeletonLine(width: 15.w, height: 1.5.h),
            SizedBox(width: 3.w),
            _buildSkeletonLine(width: 20.w, height: 1.5.h),
          ],
        ),
        SizedBox(height: 1.h),
        _buildSkeletonLine(width: 50.w, height: 1.5.h),
      ],
    );
  }

  Widget _buildSkeletonLine({required double width, required double height}) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.outline
                .withValues(alpha: _animation.value * 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      },
    );
  }
}
