// lib/data/arabic_date_formatter.dart

/// تنسيق التاريخ باللغة العربية
class ArabicDateFormatter {
  /// قائمة بأسماء الأيام بالعربية
  static const List<String> _arabicDays = [
    'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
    'الجمعة', 'السبت', 'الأحد'
  ];

  /// قائمة بأسماء الشهور بالعربية
  static const List<String> _arabicMonths = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];

  /// الحصول على اسم اليوم بالعربية
  ///
  /// [weekday] رقم اليوم في الأسبوع (1-7، حيث 1 هو الإثنين)
  static String getArabicDay(int weekday) {
    // التأكد من أن الرقم في النطاق الصحيح
    if (weekday < 1 || weekday > 7) {
      throw ArgumentError.value(weekday, 'weekday', 'يجب أن يكون بين 1 و 7');
    }
    return _arabicDays[weekday - 1];
  }

  /// الحصول على اسم الشهر بالعربية
  ///
  /// [month] رقم الشهر (1-12)
  static String getArabicMonth(int month) {
    // التأكد من أن الرقم في النطاق الصحيح
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'يجب أن يكون بين 1 و 12');
    }
    return _arabicMonths[month - 1];
  }

  /// الحصول على التاريخ الكامل مُنسّق بالعربية
  ///
  /// مثال: "الإثنين، 26 أغسطس"
  static String formatFullDate(DateTime date) {
    final dayName = getArabicDay(date.weekday);
    final monthName = getArabicMonth(date.month);
    return '$dayName، ${date.day} $monthName';
  }
}
