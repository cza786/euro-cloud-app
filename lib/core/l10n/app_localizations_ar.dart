// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'يورو كلاود — النظام المالي السحابي والحوالات';

  @override
  String get navMenu => 'القائمة';

  @override
  String get navCenters => 'المراكز';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navWallets => 'المحافظ';

  @override
  String get navExchange => 'الصرف';

  @override
  String get enterPinCode => 'أدخل رمز PIN';

  @override
  String get unlockWorkspaceSubtitle => 'افتح مساحة الخزينة النشطة';

  @override
  String get pinHintSix => 'رمز من 6 أرقام (تجريبي: 123456)';

  @override
  String get pinHintFour => 'رمز من 4 أرقام (تجريبي: 1234)';

  @override
  String get pinInvalid => 'رمز PIN غير صحيح • حاول مجدداً';

  @override
  String get pinVerified => 'تم التحقق • جاري فتح الخزينة';

  @override
  String get forgotPin => 'نسيت رمز PIN؟';

  @override
  String get savedAccounts => 'الحسابات المحفوظة';

  @override
  String get switchBranchWorkspace => 'بدّل الفرع أو مساحة الشركة';

  @override
  String get addAccount => 'إضافة حساب';

  @override
  String get availableLiquidity => 'السيولة المتاحة';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get customize => 'تخصيص';

  @override
  String get recentTransactions => 'أحدث المعاملات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get lockSession => 'قفل الجلسة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get languages => 'اللغات';

  @override
  String get stepDetails => '1. التفاصيل';

  @override
  String get stepPreview => '2. المعاينة';

  @override
  String get stepCompleted => '3. مكتمل';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get applyFilters => 'تطبيق الفلاتر';

  @override
  String get resetAll => 'إعادة ضبط';

  @override
  String get allCaughtUp => 'لا توجد تحديثات جديدة';
}
