import "dart:async";
import "dart:io";

import "package:firebase_auth/firebase_auth.dart";

import "../services/backend_api.dart";
import "strings.dart";

String mapUserError(
  Object error,
  Strings strings, {
  String? fallback,
}) {
  if (error is FirebaseAuthException) {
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

  if (error is ApiException) {
    if (error.message.toLowerCase().contains("incorrect recovery key")) {
      return strings.pick(
        "Recovery key is incorrect.",
        "\u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u063a\u064a\u0631 \u0635\u062d\u064a\u062d.",
      );
    }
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
        if ((error.statusCode ?? 500) >= 500) {
          return strings.pick(
            "Server is temporarily unavailable. Please try again shortly.",
            "الخادم غير متاح مؤقتاً. يرجى المحاولة بعد قليل.",
          );
        }
    }
  }

  if (error is SocketException ||
      error is HandshakeException ||
      error is TimeoutException ||
      error is HttpException) {
    return strings.pick(
      "Network error. Check your connection and try again.",
      "خطأ في الشبكة. تحقق من الاتصال ثم حاول مرة أخرى.",
    );
  }

  if (error is StateError &&
      error.message.toString().toLowerCase().contains("no authenticated user")) {
    return strings.pick(
      "Session ended. Please sign in again.",
      "انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.",
    );
  }

  final fallbackMessage = fallback ??
      strings.pick(
        "Something went wrong. Please try again.",
        "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.",
      );
  return fallbackMessage;
}
