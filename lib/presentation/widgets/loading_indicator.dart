import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

class LoadingIndicator extends StatelessWidget {
  final bool isList;
  final int itemCount;

  const LoadingIndicator({super.key, this.isList = false, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isList) {
      return Shimmer.fromColors(
        baseColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        highlightColor: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            );
          },
        ),
      );
    }

    return Center(
      child: CircularProgressIndicator(
        color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      ),
    );
  }
}
