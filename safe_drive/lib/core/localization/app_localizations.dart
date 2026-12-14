import 'package:material_ui/material_ui.dart';

enum AppLanguage { en, my }

/// Global live English / Myanmar (Unicode) localization controller.
///
/// Opens in Myanmar (`AppLanguage.my`) by default. Users can switch between
/// Myanmar and English instantly from the AppBar / TopBar toggle.
abstract final class AppStrings {
  static final ValueNotifier<AppLanguage> language =
      ValueNotifier<AppLanguage>(AppLanguage.my);

  static bool get isMyanmar => language.value == AppLanguage.my;

  static void toggle() {
    language.value = isMyanmar ? AppLanguage.en : AppLanguage.my;
  }

  static String t(String en, String my) => isMyanmar ? my : en;

  // Mobile navigation labels
  static String get navHome => t('Home', 'ပင်မ');
  static String get navSafeMap => t('Safe Map', 'မြေပုံ');
  static String get navReport => t('Report', 'တင်ပြ');
  static String get navHazards => t('Hazards', 'အန္တရာယ်');
  static String get navProfile => t('Profile', 'ပရိုဖိုင်');

  // Common labels
  static String get languageBadge => isMyanmar ? 'မြန်မာ' : 'EN';
  static String get switchLanguageTooltip =>
      isMyanmar ? 'Switch to English' : 'မြန်မာဘာသာသို့ ပြောင်းမည်';

  // Admin navigation labels
  static String adminNavLabel(String key) {
    if (!isMyanmar) {
      return key;
    }
    return switch (key) {
      'Overview' => 'ခြုံငုံသုံးသပ်ချက်',
      'Operations' => 'လုပ်ငန်းဆောင်ရွက်မှု',
      'Communication' => 'ဆက်သွယ်ရေး',
      'Dashboard' => 'ဒက်ရှ်ဘုတ်',
      'Users' => 'အသုံးပြုသူများ',
      'Vehicles' => 'ယာဉ်များ',
      'Accidents' => 'မတော်တဆမှုများ',
      'Road hazards' => 'လမ်းအန္တရာယ်များ',
      'Emergency' => 'အရေးပေါ်',
      'Notifications' => 'အသိပေးချက်များ',
      'Reports' => 'အစီရင်ခံစာများ',
      _ => key,
    };
  }
}
