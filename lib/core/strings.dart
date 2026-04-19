class Strings {
  const Strings({required this.isArabic});

  final bool isArabic;

  String pick(String en, String ar) => isArabic ? ar : en;

  String get appTitle => pick("Ethbat", "إثبات");
  String get tagline => pick(
        "Tap-to-approve authentication for the web.",
        "مصادقة بالضغط للموافقة على تسجيل الدخول.",
      );
  String get login => pick("Login", "تسجيل الدخول");
  String get register => pick("Register", "إنشاء حساب");
  String get email => pick("Email", "البريد الإلكتروني");
  String get password => pick("Password", "كلمة المرور");
  String get firstName => pick("First name", "الاسم الأول");
  String get lastName => pick("Last name", "اسم العائلة");
  String get createAccount => pick("Create account", "إنشاء الحساب");
  String get home => pick("Home", "الرئيسية");
  String get link => pick("Link", "الربط");
  String get settings => pick("Settings", "الإعدادات");
  String get accountSettings => pick("Account settings", "إعدادات الحساب");
  String get recentActivity => pick("Recent activity", "النشاط الأخير");
  String get challengeWaiting => pick("Pending request", "طلب معلق");
  String get approve => pick("Approve", "موافقة");
  String get deny => pick("Deny", "رفض");
  String get biometricReason => pick(
        "Verify with biometrics to confirm this action.",
        "تحقق بالبصمة أو الوجه لتأكيد العملية.",
      );
  String get linkWebsite => pick("Link a website", "ربط موقع");
  String get scanQr => pick("Scan QR code", "مسح رمز QR");
  String get use6DigitCode => pick("Use 6-digit code", "استخدام الرمز المكون من 6 أرقام");
  String get code6Digit => pick("6-digit code", "رمز 6 أرقام");
  String get submit => pick("Submit", "إرسال");
  String get language => pick("Language", "اللغة");
  String get english => pick("English", "English");
  String get arabic => pick("Arabic", "العربية");
  String get backendBaseUrl => pick("Backend base URL", "رابط الخادم");
  String get syncDevice => pick("Sync device profile", "مزامنة الجهاز");
  String get signOut => pick("Sign out", "تسجيل الخروج");
  String get backupCodes => pick("Backup codes", "رموز النسخ الاحتياطي");
  String get recoveryKey => pick("Recovery key", "مفتاح الاسترداد");
  String get initRecovery => pick(
        "Generate backup and recovery codes",
        "إنشاء رموز النسخ الاحتياطي ومفتاح الاسترداد",
      );
  String get recoveryNotReady => pick(
        "Regeneration and phone transfer still need backend support.",
        "إعادة التوليد ونقل الهاتف ما زالا يحتاجان دعماً من الخادم.",
      );
  String get devicePolicy => pick(
        "One active device per account",
        "جهاز نشط واحد لكل حساب",
      );
  String get pullToRefresh => pick(
        "Pull to refresh challenge state.",
        "اسحب للتحديث.",
      );
  String get noActivity => pick(
        "No challenge history yet.",
        "لا يوجد سجل محاولات بعد.",
      );
  String get noPendingChallenge => pick(
        "No live request right now.",
        "لا يوجد طلب مباشر حالياً.",
      );
  String get savedNow => pick(
        "Save these now. They will not be shown again.",
        "احفظ هذه القيم الآن، لن تظهر مرة أخرى.",
      );
  String get statusApproved => pick("Approved", "تمت الموافقة");
  String get statusDenied => pick("Denied", "تم الرفض");
  String get statusPending => pick("Pending", "معلق");
  String get statusExpired => pick("Expired", "منتهي");
  String get model => pick("Model", "الطراز");
  String get deviceId => pick("Device ID", "معرف الجهاز");
  String get pushToken => pick("Push token", "رمز الإشعارات");
  String get notices => pick("Bootstrap notices", "ملاحظات التهيئة");
  String get upcoming => pick("Upcoming", "قريباً");
  String get invalidForm => pick(
        "Please complete the required fields.",
        "أكمل الحقول المطلوبة.",
      );
  String get copiedHint => pick(
        "Store these secrets outside the app.",
        "احفظ هذه القيم خارج التطبيق.",
      );
  String challengeFrom(String name) => pick(
        "Sign-in request from $name",
        "طلب دخول من $name",
      );
  String originCountry(String country) => pick(
        "Origin country: $country",
        "بلد المحاولة: $country",
      );
  String riskLevel(int level) => pick(
        "Risk level $level",
        "مستوى الخطورة $level",
      );
  String backendTodo(String label) => pick(
        "$label is blocked until the backend endpoint exists.",
        "$label متوقف حتى يتوفر المسار في الخادم.",
      );
}
