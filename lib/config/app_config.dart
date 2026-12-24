/// إعدادات الربط الحقيقي لمنصة مقوتي (MAQWATI) مع Supabase
class AppConfig {
  static const String appName = 'مقوتي';
  static const String appBrand = 'MAQWATI';
  static const String defaultCountryCode = '+967';

  /// إعدادات مشروع Supabase المباشرة
  static const String supabaseUrl = 'https://rprrxsvslepniepygiid.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_eLN4bddj85rXqNZU1LGwUQ_Knvv7tpH';

  /// رابط REST API المباشر من Supabase
  static String apiBaseUrl = '$supabaseUrl/rest/v1';

  /// رابط خدمة البث المباشر لمواقع المناديب (WebSocket / SSE إن وجد)
  static String trackingWsUrl = '';

  /// مزود إرسال رمز التحقق عبر واتساب:
  /// 'meta_cloud' | 'ultramsg' | 'evolution_api' | 'custom_webhook'
  static String whatsappProvider = 'ultramsg';

  /// رابط API الخاص بمزود واتساب (مثال: https://api.ultramsg.com/instanceXXXX/messages/chat)
  static String whatsappApiUrl = '';

  /// مفتاح/توكن المصادقة الخاص بواتساب API
  static String whatsappApiToken = '';

  /// رقم دعم واتساب الرسمي
  static String supportWhatsapp = '+967770000000';

  static Map<String, String> get supabaseHeaders => {
        'apikey': supabasePublishableKey,
        'Authorization': 'Bearer $supabasePublishableKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  static bool get isBackendConfigured =>
      supabaseUrl.trim().isNotEmpty &&
      supabasePublishableKey.trim().isNotEmpty;

  static bool get isWhatsappConfigured =>
      whatsappApiUrl.trim().isNotEmpty && whatsappApiToken.trim().isNotEmpty;

  static bool get isLiveTrackingConfigured => isBackendConfigured;

  /// الأقسام الواقعية الافتراضية (تُحدّث تلقائياً من لوحة التحكم عبر Supabase)
  static const List<String> defaultCategories = [
    'الكل',
    'قات قطف اليوم',
    'قات فاخر',
    'قات ممتاز',
    'قات بلدي',
    'علاقات المناسبات',
    'مستلزمات الجلسة',
  ];

  /// المحافظات اليمنية المتاحة
  static const List<String> supportedCities = [
    'عدن',
    'صنعاء',
    'تعز',
    'حضرموت - سيئون',
    'حضرموت - المكلا',
    'لحج',
    'الضالع',
    'إب',
  ];
}
