import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

class AppEmptyDataLayout extends StatelessWidget {
  final String title;

  const AppEmptyDataLayout({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.hourglass_empty),
          const SizedBox(height: AppDimensions.paddingOrMargin16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryLight,
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.fontSize16,
            ),
          ),
        ],
      ),
    );
  }
}
