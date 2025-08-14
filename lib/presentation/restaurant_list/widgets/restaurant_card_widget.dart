import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RestaurantCardWidget extends StatelessWidget {
  final Map<String, dynamic> restaurant;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onShare;
  final VoidCallback onCall;

  const RestaurantCardWidget({
    Key? key,
    required this.restaurant,
    required this.onTap,
    required this.onFavorite,
    required this.onShare,
    required this.onCall,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(restaurant["id"].toString()),
      direction: DismissDirection.startToEnd,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildActionButton(
              icon: 'favorite',
              color: Colors.red,
              onTap: onFavorite,
            ),
            SizedBox(width: 3.w),
            _buildActionButton(
              icon: 'share',
              color: AppTheme.lightTheme.colorScheme.primary,
              onTap: onShare,
            ),
            SizedBox(width: 3.w),
            _buildActionButton(
              icon: 'phone',
              color: Colors.green,
              onTap: onCall,
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return false; // Prevent actual dismissal, just show actions
      },
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(3.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRestaurantImage(),
                SizedBox(width: 3.w),
                Expanded(
                  child: _buildRestaurantInfo(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CustomImageWidget(
        imageUrl: restaurant["image"] as String,
        width: 20.w,
        height: 15.h,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildRestaurantInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          restaurant["name"] as String,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 0.5.h),
        Text(
          restaurant["cuisine"] as String,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            _buildRatingStars(restaurant["rating"] as double),
            SizedBox(width: 2.w),
            Text(
              "${restaurant["rating"]}",
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 1.w),
            Text(
              "(${restaurant["reviewCount"]})",
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Text(
              restaurant["priceRange"] as String,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 3.w),
            CustomIconWidget(
              iconName: 'location_on',
              size: 16,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: 1.w),
            Text(
              "${restaurant["distance"]} km",
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            CustomIconWidget(
              iconName: 'access_time',
              size: 16,
              color: restaurant["isOpen"] as bool ? Colors.green : Colors.red,
            ),
            SizedBox(width: 1.w),
            Text(
              restaurant["isOpen"] as bool ? "Ouvert" : "Fermé",
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: restaurant["isOpen"] as bool ? Colors.green : Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              restaurant["hours"] as String,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return CustomIconWidget(
          iconName: index < rating.floor()
              ? 'star'
              : (index < rating ? 'star_half' : 'star_border'),
          size: 16,
          color: Colors.amber,
        );
      }),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomIconWidget(
          iconName: icon,
          size: 20,
          color: color,
        ),
      ),
    );
  }
}
