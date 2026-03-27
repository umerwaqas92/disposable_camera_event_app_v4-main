import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';

class ThemeController extends GetxController {
  final RxBool isDarkMode = false.obs;

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeTheme(
      isDarkMode.value ? AppTheme.darkTheme : AppTheme.lightTheme,
    );
  }

  void setTheme(bool isDark) {
    if (isDarkMode.value != isDark) {
      isDarkMode.value = isDark;
      Get.changeTheme(
        isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
      );
    }
  }
}
