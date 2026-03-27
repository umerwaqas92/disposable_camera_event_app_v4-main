import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../buttons/icon_button.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final VoidCallback? onBackPressed;
  final bool centerTitle;
  final Color? backgroundColor;

  const AppAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.onBackPressed,
    this.centerTitle = true,
    this.backgroundColor,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = backgroundColor ??
        (isDark ? AppColors.backgroundDark : Colors.white);

    return AppBar(
      title: title != null
          ? Text(
              title!,
              style: AppTextStyles.headingSmall.copyWith(
                color: isDark
                    ? AppColors.textMainDark
                    : AppColors.textMainLight,
              ),
            )
          : null,
      centerTitle: centerTitle,
      leading: leading ??
          (automaticallyImplyLeading && Navigator.canPop(context)
              ? AppIconButton(
                  icon: Icons.arrow_back,
                  onPressed: onBackPressed ?? () => Get.back(),
                )
              : null),
      actions: actions,
      backgroundColor: bgColor,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }
}
