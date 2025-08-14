import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SortBottomSheetWidget extends StatefulWidget {
  final String currentSortOption;
  final Function(String) onSortSelected;

  const SortBottomSheetWidget({
    Key? key,
    required this.currentSortOption,
    required this.onSortSelected,
  }) : super(key: key);

  @override
  State<SortBottomSheetWidget> createState() => _SortBottomSheetWidgetState();
}

class _SortBottomSheetWidgetState extends State<SortBottomSheetWidget> {
  late String _selectedSort;

  final List<Map<String, dynamic>> _sortOptions = [
    {
      'key': 'distance',
      'title': 'Distance',
      'subtitle': 'Plus proche en premier',
      'icon': 'location_on',
    },
    {
      'key': 'rating',
      'title': 'Note',
      'subtitle': 'Mieux notés en premier',
      'icon': 'star',
    },
    {
      'key': 'price_low',
      'title': 'Prix croissant',
      'subtitle': 'Moins cher en premier',
      'icon': 'arrow_upward',
    },
    {
      'key': 'price_high',
      'title': 'Prix décroissant',
      'subtitle': 'Plus cher en premier',
      'icon': 'arrow_downward',
    },
    {
      'key': 'alphabetical',
      'title': 'Alphabétique',
      'subtitle': 'A à Z',
      'icon': 'sort_by_alpha',
    },
    {
      'key': 'newest',
      'title': 'Nouveautés',
      'subtitle': 'Récemment ajoutés',
      'icon': 'new_releases',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.currentSortOption;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              itemCount: _sortOptions.length,
              separatorBuilder: (context, index) => Divider(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                height: 1,
              ),
              itemBuilder: (context, index) {
                final option = _sortOptions[index];
                return _buildSortOption(option);
              },
            ),
          ),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            "Trier par",
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: CustomIconWidget(
              iconName: 'close',
              size: 24,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortOption(Map<String, dynamic> option) {
    final isSelected = _selectedSort == option['key'];

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      leading: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: CustomIconWidget(
          iconName: option['icon'] as String,
          size: 20,
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        option['title'] as String,
        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        option['subtitle'] as String,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: isSelected
          ? CustomIconWidget(
              iconName: 'check_circle',
              size: 24,
              color: AppTheme.lightTheme.colorScheme.primary,
            )
          : null,
      onTap: () {
        setState(() {
          _selectedSort = option['key'] as String;
        });
      },
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text("Annuler"),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                widget.onSortSelected(_selectedSort);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text("Appliquer"),
            ),
          ),
        ],
      ),
    );
  }
}
