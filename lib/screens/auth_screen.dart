import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/app_state.dart';
import '../services/whatsapp_otp_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_pattern.dart';
import '../widgets/maqwati_logo.dart';
import 'main_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _otpService = WhatsAppOtpService();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final List<TextEditingController> _digitControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _digitNodes = List.generate(6, (_) => FocusNode());

  bool _otpSent = false;
  bool _isSending = false;
  int _secondsLeft = 0;
  Timer? _timer;
  String? _statusMessage;
  String? _previewCode;
  bool _isError = false;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _nameController.dispose();
    for (final c in _digitControllers) {
      c.dispose();
    }
    for (final f in _digitNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _fullPhone =>
      '${AppConfig.defaultCountryCode}${_phoneController.text.trim()}';

  String get _enteredOtp => _digitControllers.map((c) => c.text).join();

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        if (mounted) setState(() => _secondsLeft = 0);
      } else {
        if (mounted) setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _sendWhatsAppOtp() async {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9) {
      setState(() {
        _isError = true;
        _statusMessage = 'يرجى إدخال رقم هاتف يمني صحيح (9 أرقام يبدأ بـ 7).';
      });
      return;
    }

    setState(() {
      _isSending = true;
      _statusMessage = null;
      _isError = false;
    });

    final result = await _otpService.sendOtp(_fullPhone);
    if (!mounted) return;

    setState(() {
      _isSending = false;
      _otpSent = result.sent;
      _isError = !result.sent;
      _statusMessage = result.message;
      _previewCode = result.previewCode;
    });

    if (result.sent) {
      _startCountdown();
      _digitNodes.first.requestFocus();
    }
  }

  void _verifyAndEnter() {
    final ok = _otpService.verifyOtp(_fullPhone, _enteredOtp);
    if (!ok) {
      setState(() {
        _isError = true;
        _statusMessage = 'رمز التحقق غير صحيح أو منتهي الصلاحية. حاول مرة أخرى.';
      });
      return;
    }

    context.read<AppState>().completeWhatsAppLogin(
          phone: _fullPhone,
          name: _nameController.text.trim().isEmpty
              ? 'عميل مقوتي'
              : _nameController.text.trim(),
        );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول عبر واتساب')),
      body: BrandPatternBackground(
        opacity: 0.05,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const Center(
                child: MaqwatiLogoLockup(
                  vertical: true,
                  markSize: 68,
                  showTagline: true,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.emerald.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCF8C6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.chat_rounded,
                            color: Color(0xFF128C7E),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _otpSent
                                    ? 'أدخل رمز التحقق المرسل عبر واتساب'
                                    : 'التحقق الآمن عبر WhatsApp OTP',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              Text(
                                AppConfig.isWhatsappConfigured
                                    ? 'الربط المباشر مع واتساب مفعّل'
                                    : 'جاهز للربط مع WhatsApp Cloud / UltraMsg API',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (!_otpSent) ...[
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الكامل (اختياري)',
                          prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.emerald),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        maxLength: 9,
                        decoration: InputDecoration(
                          labelText: 'رقم الواتساب اليمني',
                          hintText: '7XXXXXXXX',
                          counterText: '',
                          prefixIcon: Container(
                            width: 82,
                            alignment: Alignment.center,
                            child: const Text(
                              'YE +967',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.emerald,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isSending ? null : _sendWhatsAppOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF128C7E),
                          ),
                          icon: _isSending
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send_rounded),
                          label: Text(
                            _isSending
                                ? 'جاري الإرسال عبر واتساب...'
                                : 'إرسال رمز التحقق عبر واتساب',
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        'تم إرسال رمز مكوّن من 6 أرقام إلى $_fullPhone',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (i) {
                            return SizedBox(
                              width: 44,
                              child: TextField(
                                controller: _digitControllers[i],
                                focusNode: _digitNodes[i],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.deepForest,
                                ),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                                ),
                                onChanged: (val) {
                                  if (val.isNotEmpty && i < 5) {
                                    _digitNodes[i + 1].requestFocus();
                                  } else if (val.isEmpty && i > 0) {
                                    _digitNodes[i - 1].requestFocus();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                      if (_previewCode != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.goldSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'وضع المعاينة قبل ربط API — رمز التجربة: $_previewCode',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _verifyAndEnter,
                          icon: const Icon(Icons.verified_user_rounded),
                          label: const Text('تأكيد الرمز والدخول للرئيسية'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: _secondsLeft == 0 ? _sendWhatsAppOtp : null,
                            child: Text(
                              _secondsLeft == 0
                                  ? 'إعادة الإرسال عبر واتساب'
                                  : 'إعادة الإرسال خلال $_secondsLeft ثانية',
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _timer?.cancel();
                              setState(() {
                                _otpSent = false;
                                _previewCode = null;
                                _statusMessage = null;
                              });
                            },
                            child: const Text('تعديل الرقم'),
                          ),
                        ],
                      ),
                    ],
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _isError ? AppColors.dangerSoft : AppColors.softMint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _statusMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _isError ? AppColors.danger : AppColors.deepForest,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainShell()),
                      (_) => false,
                    );
                  },
                  child: const Text(
                    'تصفح التطبيق كزائر',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
