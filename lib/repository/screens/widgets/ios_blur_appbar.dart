import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:chatapp/domain/constants/appcolors.dart';

PreferredSizeWidget iosBlurAppBar({
  required BuildContext context,
  required String title,
  List<Widget>? actions,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return PreferredSize(
    preferredSize: const Size.fromHeight(56),
    child: ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AppBar(
          elevation: 0,
          backgroundColor:
              (isDark ? AppColors.scaffolddark : AppColors.scaffoldlight)
                  .withOpacity(0.85),
          title: Text(
            title,
            style: TextStyle(
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: actions,
        ),
      ),
    ),
  );
}
