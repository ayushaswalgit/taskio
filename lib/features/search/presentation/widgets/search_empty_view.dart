import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

enum SearchEmptyType { initial, noResults, error }

class SearchEmptyView extends StatelessWidget {
  final SearchEmptyType type;
  final String query;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const SearchEmptyView.initial({
    super.key,
  })  : type = SearchEmptyType.initial,
        query = '',
        errorMessage = null,
        onRetry = null;

  const SearchEmptyView.noResults({
    super.key,
    required this.query,
  })  : type = SearchEmptyType.noResults,
        errorMessage = null,
        onRetry = null;

  const SearchEmptyView.error({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  })  : type = SearchEmptyType.error,
        query = '';

  @override
  Widget build(BuildContext context) {
    IconData icon;
    String title;
    String description;

    switch (type) {
      case SearchEmptyType.initial:
        icon = Icons.search_rounded;
        title = 'Find anything';
        description = 'Search your goals and tasks in one place.';
        break;
      case SearchEmptyType.noResults:
        icon = Icons.search_off_rounded;
        title = 'No results found';
        description = 'We couldn\'t find any goals or tasks matching \'$query\'.';
        break;
      case SearchEmptyType.error:
        icon = Icons.error_outline_rounded;
        title = 'Something went wrong';
        description = errorMessage ?? 'Failed to perform local search.';
        break;
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: AppColors.greenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 38.r,
                color: AppColors.green,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              title,
              style: AppTextStyles.h2.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              description,
              style: AppTextStyles.muted.copyWith(
                fontSize: 13.sp,
              ),
              textAlign: TextAlign.center,
            ),
            if (type == SearchEmptyType.error && onRetry != null) ...[
              SizedBox(height: 20.h),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
