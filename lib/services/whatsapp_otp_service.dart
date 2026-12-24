import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class OtpSendResult {
  final bool sent;
  final bool viaRealApi;
  final String message;
  final String? previewCode;

  const OtpSendResult({
    required this.sent,
    required this.viaRealApi,
    required this.message,
    this.previewCode,
  });
}

/// خدمة إرسال والتحقق من رمز الدخول (OTP) عبر واتساب
/// تدعم: UltraMsg / Meta WhatsApp Cloud API / Evolution API / Custom Webhook
class WhatsAppOtpService {
  String? _lastGeneratedCode;
  String? _lastPhone;
  DateTime? _expiresAt;

  String _generateOtp() {
    final rng = Random.secure();
    return List.generate(6, (_) => rng.nextInt(10)).join();
  }

  /// إرسال رمز التحقق إلى رقم الهاتف اليمني عبر واتساب
  Future<OtpSendResult> sendOtp(String fullPhone) async {
    final cleanPhone = fullPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    final code = _generateOtp();
    _lastGeneratedCode = code;
    _lastPhone = cleanPhone;
    _expiresAt = DateTime.now().add(const Duration(minutes: 5));

    // في حال تم ربط مزود واتساب حقيقي في AppConfig يتم الإرسال مباشرةً
    if (AppConfig.isWhatsappConfigured) {
      try {
        final uri = Uri.parse(AppConfig.whatsappApiUrl);
        final bodyText =
            'رمز التحقق الخاص بك في تطبيق *مقوتي (MAQWATI)* هو: *$code*\nصالح لمدة 5 دقائق. لا تشاركه مع أي شخص.';

        Map<String, String> headers = {'Content-Type': 'application/json'};
        String payload;

        if (AppConfig.whatsappProvider == 'meta_cloud') {
          headers['Authorization'] = 'Bearer ${AppConfig.whatsappApiToken}';
          payload = jsonEncode({
            'messaging_product': 'whatsapp',
            'to': cleanPhone.replaceAll('+', ''),
            'type': 'text',
            'text': {'body': bodyText},
          });
        } else if (AppConfig.whatsappProvider == 'ultramsg') {
          payload = jsonEncode({
            'token': AppConfig.whatsappApiToken,
            'to': cleanPhone,
            'body': bodyText,
          });
        } else {
          headers['Authorization'] = 'Bearer ${AppConfig.whatsappApiToken}';
          payload = jsonEncode({
            'phone': cleanPhone,
            'code': code,
            'message': bodyText,
          });
        }

        final res = await http
            .post(uri, headers: headers, body: payload)
            .timeout(const Duration(seconds: 15));

        if (res.statusCode >= 200 && res.statusCode < 300) {
          return const OtpSendResult(
            sent: true,
            viaRealApi: true,
            message: 'تم إرسال رمز التحقق إلى حسابك في واتساب بنجاح.',
          );
        }
        return OtpSendResult(
          sent: false,
          viaRealApi: true,
          message: 'تعذر الإرسال عبر واتساب (رمز ${res.statusCode}). تحقق من إعدادات API.',
        );
      } catch (e) {
        return const OtpSendResult(
          sent: false,
          viaRealApi: true,
          message: 'تعذر الاتصال بخادم واتساب. تأكد من الإنترنت وإعدادات الربط.',
        );
      }
    }

    // عند عدم ربط مفتاح API بعد: يظهر تنبيه واضح للمستخدم مع إمكانية تجربة التدفق
    return OtpSendResult(
      sent: true,
      viaRealApi: false,
      message:
          'لم يتم ضبط مفتاح WhatsApp API بعد في إعدادات النظام. لتجربة الدخول أدخل الرمز الظاهر أدناه.',
      previewCode: code,
    );
  }

  /// التحقق من الرمز المدخل
  bool verifyOtp(String fullPhone, String inputCode) {
    final cleanPhone = fullPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (_lastGeneratedCode == null || _lastPhone != cleanPhone) return false;
    if (_expiresAt == null || DateTime.now().isAfter(_expiresAt!)) return false;
    return inputCode.trim() == _lastGeneratedCode;
  }

  void clear() {
    _lastGeneratedCode = null;
    _lastPhone = null;
    _expiresAt = null;
  }
}
