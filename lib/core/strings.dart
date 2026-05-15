class Strings {
  const Strings({required this.isArabic});

  final bool isArabic;

  String pick(String en, String ar) => isArabic ? ar : en;

  String get appTitle => pick("Ethbat", "إثبات");
  String get tagline => pick(
        "Tap-to-approve authentication.",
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
  String get biometricCheckRequiredTitle => pick(
        "Biometric Check Required",
        "\u0645\u0637\u0644\u0648\u0628 \u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a",
      );
  String get biometricPrecheckBody => pick(
        "Before continuing, we need to verify that biometric authentication is working on this device.",
        "\u0642\u0628\u0644 \u0627\u0644\u0645\u062a\u0627\u0628\u0639\u0629\u060c \u0646\u062d\u062a\u0627\u062c \u0625\u0644\u0649 \u0627\u0644\u062a\u0623\u0643\u062f \u0623\u0646 \u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a \u064a\u0639\u0645\u0644 \u0639\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632.",
      );
  String get ok => pick("OK", "\u062d\u0633\u0646\u0627\u064b");
  String get biometricUnavailableHelp => pick(
        "Biometric authentication is unavailable on this device. Please enable fingerprint or face unlock in your phone settings.",
        "\u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a \u063a\u064a\u0631 \u0645\u062a\u0627\u062d \u0639\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632. \u064a\u0631\u062c\u0649 \u062a\u0641\u0639\u064a\u0644 \u0628\u0635\u0645\u0629 \u0627\u0644\u0625\u0635\u0628\u0639 \u0623\u0648 \u0641\u062a\u062d \u0627\u0644\u0648\u062c\u0647 \u0645\u0646 \u0625\u0639\u062f\u0627\u062f\u0627\u062a \u0627\u0644\u0647\u0627\u062a\u0641.",
      );
  String get linkWebsite => pick("Link a website", "ربط موقع");
  String get linkedIntegrators => pick("Linked integrators", "المواقع المرتبطة");
  String get noLinkedIntegrators => pick(
        "No linked integrators yet.",
        "لا توجد مواقع مرتبطة حتى الآن.",
      );
  String get unlink => pick("Remove link", "إلغاء الربط");
  String get addLink => pick("Add link", "إضافة ربط");
  String get unlinkConfirmTitle =>
      pick("Remove this integrator link?", "هل تريد إلغاء هذا الربط؟");
  String get unlinkConfirmBody => pick(
        "You can re-link it later from the plus button.",
        "يمكنك إعادة الربط لاحقاً من زر الإضافة.",
      );
  String get cancel => pick("Cancel", "إلغاء");
  String get confirm => pick("Confirm", "تأكيد");
  String get unlinkSuccess => pick("Link removed.", "تم إلغاء الربط.");
  String get unlinkFailed => pick("Could not remove link.", "تعذر إلغاء الربط.");
  String get biometricFailed => pick(
        "Biometric verification failed.",
        "فشل التحقق الحيوي.",
      );
  String get scanQr => pick("Scan QR code", "مسح رمز QR");
  String get use6DigitCode =>
      pick("Use 6-digit code", "استخدام الرمز المكون من 6 أرقام");
  String get code6Digit => pick("6-digit code", "رمز 6 أرقام");
  String get submit => pick("Submit", "إرسال");
  String get language => pick("Language", "اللغة");
  String get english => pick("English", "English");
  String get arabic => pick("Arabic", "العربية");
  String get welcomeAlertsTitle =>
      pick("Instant challenge alerts", "تنبيهات التحدي الفورية");
  String get welcomeAlertsSubtitle => pick(
        "Get notified as soon as a login request reaches your account.",
        "تصلك إشعارات مباشرة عند وصول طلب تسجيل دخول إلى حسابك.",
      );
  String get welcomeBiometricTitle =>
      pick("Biometric approval", "الموافقة عبر التحقق الحيوي");
  String get welcomeBiometricSubtitle => pick(
        "Every approve or deny action is gated through device biometrics.",
        "كل عملية موافقة أو رفض تتطلب التحقق بالبصمة أو الوجه.",
      );
  String get welcomeQrTitle =>
      pick("QR and code linking", "الربط عبر QR أو الرمز");
  String get welcomeQrSubtitle => pick(
        "Connect a website by scanning or typing the 6-digit fallback code.",
        "اربط الموقع عبر مسح رمز QR أو إدخال رمز احتياطي من 6 أرقام.",
      );
  String get backendBaseUrl => pick("Backend base URL", "رابط الخادم");
  String get syncDevice => pick("Sync device profile", "مزامنة الجهاز");
  String get signOut => pick("Sign out", "تسجيل الخروج");
  String get recoveryCenter => pick("Recovery and fallback", "الاسترداد وحلول الطوارئ");
  String get backupCodes => pick("Backup codes", "رموز النسخ الاحتياطي");
  String get recoveryKey => pick("Recovery key", "مفتاح الاسترداد");
  String get backupCodesHelp => pick(
        "Use one backup code when you cannot approve from your phone. Each code works once.",
        "استخدم رمز نسخ احتياطي عند تعذر الموافقة من الهاتف. كل رمز يُستخدم مرة واحدة.",
      );
  String get recoveryKeyHelp => pick(
        "Use the recovery key to recover access on a new phone. Keep it private and offline.",
        "استخدم مفتاح الاسترداد لاستعادة الوصول على هاتف جديد. احفظه بشكل خاص وخارج التطبيق.",
      );
  String get initRecovery => pick(
        "Generate backup and recovery codes",
        "إنشاء رموز النسخ الاحتياطي ومفتاح الاسترداد",
      );
  String get regenerateBackupCodes => pick(
        "Regenerate backup codes",
        "إعادة توليد رموز النسخ الاحتياطي",
      );
  String get regenerateRecoveryKey => pick(
        "Regenerate recovery key",
        "إعادة توليد مفتاح الاسترداد",
      );
  String get securityActionConfirm => pick(
        "Confirm security action",
        "تأكيد إجراء أمني",
      );
  String get securityActionWarning => pick(
        "Old secrets will stop working after regeneration.",
        "الأسرار القديمة ستتوقف عن العمل بعد إعادة التوليد.",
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
  String get activityRefreshStale => pick(
        "Could not refresh activity. Showing last known data.",
        "تعذر تحديث النشاط. يتم عرض آخر بيانات معروفة.",
      );
  String get activityRefreshFailed => pick(
        "Could not load activity right now. Check your connection and pull to refresh.",
        "تعذر تحميل النشاط حالياً. تحقق من الاتصال واسحب للتحديث.",
      );
  String get differentCountryWarning => pick(
        "Warning: Login request appears from a different country than your usual country.",
        "تحذير: طلب تسجيل الدخول يبدو من دولة مختلفة عن دولتك المعتادة.",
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
  String get doneSaved => pick("I saved them", "تم الحفظ");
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




