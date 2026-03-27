import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import 'app_text_field.dart';

class AppPasswordField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;

  const AppPasswordField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.textInputAction,
    this.onEditingComplete,
    this.onSubmitted,
  });

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  late final RxBool obscureText;

  @override
  void initState() {
    super.initState();
    obscureText = true.obs;
  }

  void toggleVisibility() {
    obscureText.value = !obscureText.value;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(
      () => AppTextField(
        label: widget.label,
        hint: widget.hint,
        controller: widget.controller,
        obscureText: obscureText.value,
        validator: widget.validator,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction,
        onEditingComplete: widget.onEditingComplete,
        onSubmitted: widget.onSubmitted,
        suffixIcon: GestureDetector(
          onTap: toggleVisibility,
          child: Container(
            margin: const EdgeInsets.all(AppDimensions.spaceS),
            child: Icon(
              obscureText.value ? Icons.visibility_off : Icons.visibility,
              color: isDark ? AppColors.gray500 : AppColors.gray400,
              size: AppDimensions.iconMedium,
            ),
          ),
        ),
      ),
    );
  }
}
