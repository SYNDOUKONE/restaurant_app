import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StarRatingWidget extends StatefulWidget {
  final int rating;
  final Function(int) onRatingChanged;

  const StarRatingWidget({
    Key? key,
    required this.rating,
    required this.onRatingChanged,
  }) : super(key: key);

  @override
  State<StarRatingWidget> createState() => _StarRatingWidgetState();
}

class _StarRatingWidgetState extends State<StarRatingWidget> {
  int _hoveredStar = 0;

  void _onStarTap(int starIndex) {
    HapticFeedback.lightImpact();
    widget.onRatingChanged(starIndex);
  }

  void _onStarHover(int starIndex) {
    setState(() {
      _hoveredStar = starIndex;
    });
  }

  void _onStarHoverExit() {
    setState(() {
      _hoveredStar = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Votre note",
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final starIndex = index + 1;
            final isSelected = starIndex <= widget.rating;
            final isHovered = _hoveredStar > 0 && starIndex <= _hoveredStar;

            return GestureDetector(
              onTap: () => _onStarTap(starIndex),
              child: MouseRegion(
                onEnter: (_) => _onStarHover(starIndex),
                onExit: (_) => _onStarHoverExit(),
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  child: CustomIconWidget(
                    iconName:
                        (isSelected || isHovered) ? 'star' : 'star_border',
                    color: (isSelected || isHovered)
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 10.w,
                  ),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 1.h),
        Center(
          child: Text(
            widget.rating == 0
                ? "Appuyez sur une étoile pour noter"
                : _getRatingText(widget.rating),
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return "Très décevant";
      case 2:
        return "Décevant";
      case 3:
        return "Correct";
      case 4:
        return "Très bien";
      case 5:
        return "Excellent";
      default:
        return "";
    }
  }
}
