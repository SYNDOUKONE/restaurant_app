import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ReviewTextWidget extends StatefulWidget {
  final String text;
  final Function(String) onTextChanged;

  const ReviewTextWidget({
    Key? key,
    required this.text,
    required this.onTextChanged,
  }) : super(key: key);

  @override
  State<ReviewTextWidget> createState() => _ReviewTextWidgetState();
}

class _ReviewTextWidgetState extends State<ReviewTextWidget> {
  late TextEditingController _controller;
  final int _maxCharacters = 500;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Votre avis (optionnel)",
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2.w),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline,
              width: 1,
            ),
          ),
          child: TextField(
            controller: _controller,
            maxLines: 6,
            maxLength: _maxCharacters,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            style: AppTheme.lightTheme.textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: "Partagez votre expérience dans ce restaurant...",
              hintStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.6),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(4.w),
              counterText: "",
            ),
            onChanged: (value) {
              widget.onTextChanged(value);
            },
          ),
        ),
        SizedBox(height: 1.h),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "${_controller.text.length}/$_maxCharacters",
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: _controller.text.length > _maxCharacters * 0.9
                  ? AppTheme.lightTheme.colorScheme.error
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
