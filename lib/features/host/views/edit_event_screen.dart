import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../controllers/edit_event_controller.dart';
import 'package:intl/intl.dart';

import '../../../data/models/event_model.dart';

class EditEventScreen extends StatefulWidget {
  final EventModel event;
  const EditEventScreen({super.key, required this.event});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  late final EditEventController controller;

  final List<Map<String, dynamic>> filmStocks = [
    {
      'name': 'Vintage 90s',
      'image':
          'https://lh3.googleusercontent.com/aida-public/AB6AXuClyKkg1nKFX85Ke65nrT_5RpOFy6yvg7Hk057020BGFasr3iF3MKPlKYSu0YAr1mQhNPFLBMqB0AfcISaSuI2T2acGvCpj2l9RoTbWN6mKuqpnu8BrJIKXBRkei2Oe3hfXnsF98fr8NH1zfsZqVoSh0wnuL4ie11_YbTRN5HTResFa7mWS4hV0nCnN8WfOXLwuBIvxbgOqDdJXRbjyIaFhsSfFMvK7ynRQS1xwwykiJt9kvdrRQxv16z6ZiYUpJvaOlL_KudLCefY',
    },
    {
      'name': 'Noir B&W',
      'image':
          'https://lh3.googleusercontent.com/aida-public/AB6AXuD21pSrr6tBo58yYwrOesOZt2HU6b89o_sVmnCuCiQUcR8OFqxN9NXTyzgXQbHftA_w9I4uou2ZJLp9G4wSy-OQ6i7bCo39D3gxUq7W08Ntes_fFml6NIO6wqwq6hqq4DGUu7Z4WI1T7xSSgGsBpbuN0QN8huUrscH43910kHd1Uag72y6Vb8OkLznO-GxbaYIl8oi4zLwb5tgUtBp_ZedT8WUDwZPXxd0sMpAknNThAhuRJkpJXQeoVf_Ea2i2YGc6zE4VcCxBD-M',
    },
    {
      'name': 'Vivid Pop',
      'image':
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCKT0BM9ew_g7IcsW_VoLUKpRLD9QPOsxHIUzoN-mC3hLIQRvl6aRW7NEolTnuoGNoeSywNPoaNaPmKEBQ55GE4NjN_hYPH6iG-xIsaNy62JO2VoJ30EElF-z2aOgY_femlFB2R7KC-AW-K0nIghCZYJ5xA2NpM6IXZz-ttPfxQ0Qv8_WWUESDcEwUR_DkYUQwxmzDM58jzScFGiNSSAcaIl8IUFtjyXeRO0pChr9X07Kc6dkUy89q4pWoT2slyiQUbuFIrnVDmryU',
    },
    {
      'name': 'Disposable',
      'image':
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBpKwqVWHyDa4PFwXjEuYmuLrgO3pCQV7vVZhfDmkvsTMfpjBt2Jy2igtiFWiMcPWfICTG2qAcbfWZw_JWv3XdHv5NMJSi_Q8JzNAHJYdMdYRiMfM2NtYEctF0Yt8e5p_l-ZpqyGJa16PcCweljOqpu7QjA8Io2EWizs__GWTbNi2ILzhHgT9ipTqbOKRip6LbykWJbyNfcXC1Evyjf3gFOOjcPvjb6RU9CgFjaamrZdybIXKcmucPht46WWNwWiztGUZU76fODqrw',
    },
  ];

  @override
  void initState() {
    super.initState();
    controller = Get.put(EditEventController(), tag: 'editEvent');
    controller.loadEventData(widget.event);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Column(
        children: [
          _buildHeader(isDark),
          Expanded(
            child: Obx(
              () => controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceM,
                        vertical: AppDimensions.spaceL,
                      ),
                      children: [
                        _CoverImagePicker(isDark: isDark),
                        const SizedBox(height: AppDimensions.spaceL),
                        _EventNameInput(isDark: isDark),
                        const SizedBox(height: AppDimensions.spaceL),
                        _TimingSection(isDark: isDark),
                        const SizedBox(height: AppDimensions.spaceL),
                        _CameraRulesSection(isDark: isDark),
                        const SizedBox(height: AppDimensions.spaceL),
                        _FoldersSection(isDark: isDark),
                        const SizedBox(height: AppDimensions.spaceL),
                        _FilmStockSelector(isDark: isDark),
                        const SizedBox(height: 100),
                      ],
                    ),
            ),
          ),
          _FixedBottomButton(isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceM,
        vertical: AppDimensions.spaceS,
      ),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(
          0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: Icon(
                  Icons.close,
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Edit Event',
                style: AppTextStyles.headingSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            GestureDetector(
              onTap: _validateAndSave,
              child: SizedBox(
                width: 48,
                child: Text(
                  'Save',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _CoverImagePicker({required bool isDark}) {
    return GestureDetector(
      onTap: () => controller.pickCoverImage(),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                controller.coverImage.value != null
                    ? Image.file(
                        controller.coverImage.value!,
                        fit: BoxFit.cover,
                      )
                    : (controller.event.value?.coverUrl != null &&
                          controller.event.value!.coverUrl!.isNotEmpty)
                    ? Image.network(
                        controller.event.value!.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: isDark
                                ? AppColors.gray800
                                : AppColors.gray200,
                          );
                        },
                      )
                    : Image.network(
                        'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?auto=format&fit=crop&q=80&w=800',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: isDark
                                ? AppColors.gray800
                                : AppColors.gray200,
                          );
                        },
                      ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_a_photo,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Change Cover',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _EventNameInput({required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller.nameController,
          style: AppTextStyles.headingLarge.copyWith(
            color: isDark ? Colors.white : AppColors.textMainLight,
          ),
          decoration: InputDecoration(
            hintText: 'Name your event...',
            hintStyle: AppTextStyles.headingLarge.copyWith(
              color: isDark ? AppColors.gray700 : AppColors.gray300,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              borderSide: const BorderSide(color: AppColors.primary, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceM,
              vertical: AppDimensions.spaceS,
            ),
            isDense: true,
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'Example: Saturday Night Fever, Roadtrip \'24',
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark ? AppColors.gray400 : AppColors.gray500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _TimingSection({required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Timing',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.gray400,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2C2219) : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.black.withOpacity(0.05),
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Column(
            children: [
              _TimingRow(
                icon: Icons.calendar_today,
                label: 'Starts',
                value: DateFormat(
                  'MMM dd, hh:mm a',
                ).format(controller.startTime.value),
                valueColor: AppColors.primary,
                isDark: isDark,
                showBorder: true,
                onTap: () => _showDateTimePicker(
                  context,
                  initialDate: controller.startTime.value,
                  onDateTimeChanged: (dt) => controller.updateStartTime(dt),
                  isDark: isDark,
                  label: 'Event Starts',
                ),
              ),
              _TimingRow(
                icon: Icons.event_busy,
                label: 'Ends',
                value: DateFormat(
                  'MMM dd, hh:mm a',
                ).format(controller.endTime.value),
                valueColor: isDark ? AppColors.gray400 : AppColors.gray500,
                isDark: isDark,
                showBorder: false,
                onTap: () => _showDateTimePicker(
                  context,
                  initialDate: controller.endTime.value,
                  onDateTimeChanged: (dt) => controller.updateEndTime(dt),
                  isDark: isDark,
                  label: 'Event Ends',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDateTimePicker(
    BuildContext context, {
    required DateTime initialDate,
    required Function(DateTime) onDateTimeChanged,
    required bool isDark,
    required String label,
  }) {
    DateTime selected = initialDate;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 400,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2219) : Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXXLarge),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.gray700 : AppColors.gray200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceM,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.headingSmall.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      onDateTimeChanged(selected);
                      Get.back();
                    },
                    child: Text(
                      'Done',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: isDark ? Brightness.dark : Brightness.light,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: AppTextStyles.labelLarge.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.dateAndTime,
                  initialDateTime: initialDate,
                  onDateTimeChanged: (DateTime dt) {
                    selected = dt;
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _TimingRow({
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
    required bool isDark,
    required bool showBorder,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spaceM),
        decoration: BoxDecoration(
          border: showBorder
              ? Border(
                  bottom: BorderSide(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : AppColors.gray100,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: label == 'Starts'
                    ? AppColors.primary.withOpacity(0.1)
                    : (isDark
                          ? Colors.white.withOpacity(0.1)
                          : AppColors.gray100),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: label == 'Starts'
                    ? AppColors.primary
                    : (isDark ? AppColors.gray400 : AppColors.gray500),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),
            Text(
              value,
              style: AppTextStyles.labelLarge.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: isDark ? AppColors.gray600 : AppColors.gray300,
            ),
          ],
        ),
      ),
    );
  }

  Widget _CameraRulesSection({required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Camera Rules',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.gray400,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Obx(
          () => _CameraRuleCard(
            isDark: isDark,
            icon: Icons.shutter_speed,
            title: 'Reveal Photos',
            badge: controller.revealTiming.value == RevealTiming.instant
                ? 'Instant'
                : controller.revealTiming.value == RevealTiming.nextDay
                ? 'Next Morning'
                : 'Custom Time',
            child: Column(
              children: [
                Row(
                  children: [
                    _RevealButton(
                      label: 'Instant',
                      isSelected:
                          controller.revealTiming.value == RevealTiming.instant,
                      onTap: () =>
                          controller.revealTiming.value = RevealTiming.instant,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _RevealButton(
                      label: 'Next Day',
                      isSelected:
                          controller.revealTiming.value == RevealTiming.nextDay,
                      onTap: () =>
                          controller.revealTiming.value = RevealTiming.nextDay,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _RevealButton(
                      label: 'Custom',
                      isSelected:
                          controller.revealTiming.value == RevealTiming.custom,
                      onTap: () {
                        controller.revealTiming.value = RevealTiming.custom;
                        if (controller.revealAt.value == null) {
                          controller.revealAt.value = controller.endTime.value
                              .add(const Duration(days: 1));
                        }
                        _showDateTimePicker(
                          context,
                          initialDate: controller.revealAt.value!,
                          onDateTimeChanged: (dt) =>
                              controller.updateRevealAt(dt),
                          isDark: isDark,
                          label: 'Reveal Photos At',
                        );
                      },
                      isDark: isDark,
                    ),
                  ],
                ),
                if (controller.revealTiming.value == RevealTiming.custom) ...[
                  const SizedBox(height: AppDimensions.spaceM),
                  GestureDetector(
                    onTap: () => _showDateTimePicker(
                      context,
                      initialDate:
                          controller.revealAt.value ??
                          controller.endTime.value.add(const Duration(days: 1)),
                      onDateTimeChanged: (dt) => controller.updateRevealAt(dt),
                      isDark: isDark,
                      label: 'Reveal Photos At',
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceS),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : AppColors.gray50,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : AppColors.gray200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time_filled,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Reveal At:',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.gray600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            controller.revealAt.value != null
                                ? DateFormat(
                                    'MMM dd, hh:mm a',
                                  ).format(controller.revealAt.value!)
                                : 'Select Date',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceM),
        _CameraRuleCard(
          isDark: isDark,
          icon: Icons.camera_roll,
          title: 'Roll Size',
          trailing: Obx(
            () => Text(
              controller.rollSize.value > 100
                  ? '∞'
                  : controller.rollSize.value.toString(),
              style: AppTextStyles.headingLarge.copyWith(
                color: isDark ? Colors.white : AppColors.textMainLight,
              ),
            ),
          ),
          child: Column(
            children: [
              Text(
                'Shots allowed per guest',
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark ? AppColors.gray400 : AppColors.gray500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceM),
              Obx(
                () => Column(
                  children: [
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 12,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 20,
                        ),
                      ),
                      child: Slider(
                        value: controller.rollSize.value.toDouble(),
                        min: 10,
                        max: 101, // 101 represents unlimited
                        activeColor: AppColors.primary,
                        inactiveColor: isDark
                            ? AppColors.gray700
                            : AppColors.gray200,
                        onChanged: (value) {
                          HapticFeedback.selectionClick();
                          controller.rollSize.value = value.toInt();
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '10',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gray400,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            'Unlimited',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gray400,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _RevealButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : (isDark
                        ? Colors.white.withOpacity(0.1)
                        : AppColors.gray200),
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: isSelected ? Colors.white : AppColors.gray600,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _CameraRuleCard({
    required bool isDark,
    required IconData icon,
    required String title,
    String? badge,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2219) : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.05),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: AppTextStyles.headingSmall.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                    ),
                  ),
                ],
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: AppDimensions.spaceM),
          child,
        ],
      ),
    );
  }

  Widget _FoldersSection({required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Folders & Categories',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.gray400,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(AppDimensions.spaceM),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2C2219) : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.black.withOpacity(0.05),
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.folder_open,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Guest Selection',
                              style: AppTextStyles.headingSmall.copyWith(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textMainLight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Allow guests to choose folder',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isDark
                                ? AppColors.gray400
                                : AppColors.gray500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(
                    () => GestureDetector(
                      onTap: () => controller.allowGuestFolderSelection.value =
                          !controller.allowGuestFolderSelection.value,
                      child: Container(
                        width: 44,
                        height: 24,
                        decoration: BoxDecoration(
                          color: controller.allowGuestFolderSelection.value
                              ? AppColors.primary
                              : (isDark
                                    ? AppColors.gray700
                                    : AppColors.gray200),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 200),
                          alignment: controller.allowGuestFolderSelection.value
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceL),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom Folders',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isDark ? AppColors.gray300 : AppColors.gray600,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Column(
                      children: [
                        ...controller.customFolders.asMap().entries.map((
                          entry,
                        ) {
                          final index = entry.key;
                          final folder = entry.value;
                          final palette = [
                            {
                              'primary': const Color(0xFFEC7F13),
                              'bg': const Color(0xFFFFF7ED),
                            },
                            {
                              'primary': const Color(0xFF3B82F6),
                              'bg': const Color(0xFFEFF6FF),
                            },
                            {
                              'primary': const Color(0xFFA855F7),
                              'bg': const Color(0xFFFAF5FF),
                            },
                            {
                              'primary': const Color(0xFF10B981),
                              'bg': const Color(0xFFECFDF5),
                            },
                            {
                              'primary': const Color(0xFFF43F5E),
                              'bg': const Color(0xFFFFF1F2),
                            },
                          ];
                          final colorSet = palette[index % palette.length];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _FolderInput(
                              value: folder,
                              onChanged: (value) {
                                controller.customFolders[index] = value;
                              },
                              onDelete: index == 0
                                  ? null
                                  : () {
                                      controller.customFolders.removeAt(index);
                                    },
                              isDark: isDark,
                              primaryColor: colorSet['primary']!,
                              bgColor: colorSet['bg']!,
                              isDeletable: index != 0,
                            ),
                          );
                        }),
                        GestureDetector(
                          onTap: () {
                            controller.customFolders.add('New Folder');
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isDark
                                    ? AppColors.gray600
                                    : AppColors.gray300,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  color: AppColors.gray500,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Add Another Folder',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.gray500,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _FolderInput({
    required String value,
    required Function(String) onChanged,
    required VoidCallback? onDelete,
    required bool isDark,
    required Color primaryColor,
    required Color bgColor,
    required bool isDeletable,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDark ? primaryColor.withOpacity(0.15) : bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.folder, color: primaryColor, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : AppColors.gray50,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : AppColors.gray200,
              ),
            ),
            child: TextField(
              onChanged: onChanged,
              controller: TextEditingController(text: value)
                ..selection = TextSelection.fromPosition(
                  TextPosition(offset: value.length),
                ),
              style: AppTextStyles.labelSmall.copyWith(
                color: isDark ? Colors.white : AppColors.textMainLight,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Folder Name',
                hintStyle: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.gray400,
                ),
                filled: true,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceM,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        if (isDeletable) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Icon(
                Icons.delete_outline,
                color: AppColors.gray400,
                size: 20,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _FilmStockSelector({required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Film Stock',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.gray400,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'See all',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filmStocks.length,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceM,
            ),
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final stock = filmStocks[index];
              return Obx(() {
                final isSelected = controller.selectedFilmStocks.contains(
                  stock['name'],
                );
                return GestureDetector(
                  onTap: () {
                    controller.toggleFilmStock(stock['name']);
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 112,
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium,
                          ),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.2),
                                    blurRadius: 20,
                                    spreadRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                stock['image'],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: isDark
                                        ? AppColors.gray800
                                        : AppColors.gray200,
                                  );
                                },
                              ),
                              if (isSelected)
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                  ),
                                ),
                              if (isSelected)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 112,
                        child: Text(
                          stock['name'],
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.gray500,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _FixedBottomButton({required bool isDark}) {
    return Container(
      padding: EdgeInsets.only(
        left: AppDimensions.spaceM,
        right: AppDimensions.spaceM,
        top: AppDimensions.spaceM,
        bottom: AppDimensions.spaceM + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(
          0.8,
        ),
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.05) : AppColors.gray100,
          ),
        ),
      ),
      child: AppPrimaryButton(
        text: 'Save Changes',
        onPressed: _validateAndSave,
        width: double.infinity,
        icon: Icons.check,
      ),
    );
  }

  void _validateAndSave() async {
    final success = await controller.updateEvent();
    if (success) {
      Get.offNamed(
        AppRoutes.eventDetails,
        arguments: {'eventId': controller.event.value?.id},
      );
    }
  }

  @override
  void dispose() {
    Get.delete<EditEventController>(tag: 'editEvent');
    super.dispose();
  }
}
