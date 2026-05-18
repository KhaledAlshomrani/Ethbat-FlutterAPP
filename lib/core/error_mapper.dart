// Import async library for TimeoutException
import "dart:async";

// Import io library for network-related exceptions
import "dart:io";

// Import Firebase Auth to handle Firebase authentication errors
import "package:firebase_auth/firebase_auth.dart";

// Import custom backend API exception class
import "../services/backend_api.dart";

// Import Strings class for English/Arabic messages
import "strings.dart";

// Converts technical errors into user-friendly messages
String mapUserError(
  Object error,
  Strings strings, {
  String? fallback,
}) {

  // Check if the error came from Firebase Authentication
  if (error is FirebaseAuthException) {

    // Choose message based on Firebase error code
    switch (error.code) {
      case "invalid-email":
        return strings.pick(
          "Please enter a valid email address.",
          "يرجى إدخال بريد إلكتروني صحيح.",
        );

      case "user-not-found":
      case "wrong-password":
      case "invalid-credential":
        return strings.pick(
          "Email or password is incorrect.",
          "البريد الإلكتروني أو كلمة المرور غير صحيحة.",
        );

      case "email-already-in-use":
        return strings.pick(
          "This email is already registered.",
          "هذا البريد الإلكتروني مسجل بالفعل.",
        );

      case "weak-password":
        return strings.pick(
          "Password is too weak. Use at least 8 characters.",
          "كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل.",
        );

      case "too-many-requests":
        return strings.pick(
          "Too many attempts. Please try again later.",
          "عدد المحاولات كبير. يرجى المحاولة لاحقاً.",
        );

      case "network-request-failed":
        return strings.pick(
          "Network error. Check your connection and try again.",
          "خطأ في الشبكة. تحقق من الاتصال ثم حاول مرة أخرى.",
        );
    }
  }

  // Check if the error came from the backend API
  if (error is ApiException) {

    // Special check for incorrect recovery key message
    if (error.message.toLowerCase().contains("incorrect recovery key")) {
      return strings.pick(
        "Recovery key is incorrect.",
        "\u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u063a\u064a\u0631 \u0635\u062d\u064a\u062d.",
      );
    }

    // Choose message based on backend HTTP status code
    switch (error.statusCode) {
      case 400:
        return strings.pick(
          "Request was not accepted. Please check your input and try again.",
          "لم يتم قبول الطلب. تحقق من المدخلات وحاول مرة أخرى.",
        );

      case 401:
      case 403:
        return strings.pick(
          "Your session is not authorized. Please sign in again.",
          "جلستك غير مصرح بها. يرجى تسجيل الدخول مرة أخرى.",
        );

      case 404:
        return strings.pick(
          "Requested item was not found.",
          "العنصر المطلوب غير موجود.",
        );

      case 409:
        return strings.pick(
          "This action conflicts with current data. Refresh and try again.",
          "هذه العملية تتعارض مع البيانات الحالية. حدّث الصفحة ثم حاول مرة أخرى.",
        );

      case 429:
        return strings.pick(
          "Too many requests. Please wait and try again.",
          "طلبات كثيرة جداً. يرجى الانتظار ثم المحاولة مرة أخرى.",
        );

      default:

        // If status code is 500 or higher, it means server error
        if ((error.statusCode ?? 500) >= 500) {
          return strings.pick(
            "Server is temporarily unavailable. Please try again shortly.",
            "الخادم غير متاح مؤقتاً. يرجى المحاولة بعد قليل.",
          );
        }
    }
  }

  // Handle network, SSL, timeout, or HTTP connection errors
  if (error is SocketException ||
      error is HandshakeException ||
      error is TimeoutException ||
      error is HttpException) {
    return strings.pick(
      "Network error. Check your connection and try again.",
      "خطأ في الشبكة. تحقق من الاتصال ثم حاول مرة أخرى.",
    );
  }

  // Handle case where the app expected a logged-in user but none exists
  if (error is StateError &&
      error.message.toString().toLowerCase().contains("no authenticated user")) {
    return strings.pick(
      "Session ended. Please sign in again.",
      "انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.",
    );
  }

  // Use custom fallback message if provided
  // Otherwise use a general error message
  final fallbackMessage = fallback ??
      strings.pick(
        "Something went wrong. Please try again.",
        "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.",
      );

  // Return the final fallback message
  return fallbackMessage;
}
