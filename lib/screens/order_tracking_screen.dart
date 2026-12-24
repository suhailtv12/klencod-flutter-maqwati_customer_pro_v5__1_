import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/order.dart';
import '../services/live_tracking_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_pattern.dart';

class OrderTrackingScreen extends StatefulWidget {
  final CustomerOrder order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final LiveTrackingService _tracking = LiveTrackingService();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _tracking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final isLive = AppConfig.isLiveTrackingConfigured;

    return Scaffold(
      appBar: AppBar(
        title: const Text('التتبع المباشر للطلب'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isLive ? AppColors.dangerSoft : AppColors.softMint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isLive ? AppColors.danger : AppColors.emerald,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isLive ? 'LIVE مباشر' : 'بانتظار الإشارة',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isLive ? AppColors.danger : AppColors.emerald,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<LiveCourierPoint>(
        stream: _tracking.stream,
        builder: (context, snapshot) {
          final point = snapshot.data;
          final eta = point?.etaMinutes ?? order.etaMinutes;
          final speed = point?.speedKmh ?? 0;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Pulsing live route map
                Container(
                  height: 240,
                  width: double.infinity,
                  color: const Color(0xFFE7F3EC),
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) => CustomPaint(
                      painter: _LiveRouteMapPainter(
                        progress: point?.progress ?? 0.50,
                        pulse: _pulseController.value,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Telemetry strip
                      Row(
                        children: [
                          Expanded(
                            child: _TelemetryBox(
                              icon: Icons.timer_outlined,
                              label: 'الوقت المتبقي',
                              value: order.status == OrderStatus.delivered
                                  ? 'تم الوصول'
                                  : '$eta دقيقة',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _TelemetryBox(
                              icon: Icons.speed_rounded,
                              label: 'سرعة المندوب',
                              value: speed > 0 ? '${speed.round()} كم/س' : '—',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Status & 4-step tracker
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: const BoxDecoration(
                                    color: AppColors.emerald,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.delivery_dining_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.status.headline,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.deepForest,
                                        ),
                                      ),
                                      Text(
                                        isLive
                                            ? 'يتم تحديث الموقع تلقائياً لحظة بلحظة'
                                            : 'اربط trackingWsUrl في AppConfig لتفعيل البث الحي GPS',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: List.generate(OrderStatus.values.length, (i) {
                                final step = OrderStatus.values[i];
                                final reached = i <= order.status.stepIndex;
                                return Expanded(
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          if (i > 0)
                                            Expanded(
                                              child: Container(
                                                height: 3,
                                                color: reached ? AppColors.emerald : AppColors.border,
                                              ),
                                            ),
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: reached ? AppColors.emerald : Colors.white,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: reached ? AppColors.emerald : AppColors.border,
                                                width: 2,
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              size: 14,
                                              color: reached ? Colors.white : Colors.transparent,
                                            ),
                                          ),
                                          if (i < OrderStatus.values.length - 1)
                                            Expanded(
                                              child: Container(
                                                height: 3,
                                                color: i < order.status.stepIndex
                                                    ? AppColors.emerald
                                                    : AppColors.border,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        step.label,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: reached ? FontWeight.w800 : FontWeight.w500,
                                          color: reached
                                              ? AppColors.deepForest
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Driver Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: AppColors.softMint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person_rounded, color: AppColors.emerald, size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.driver.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  Text(
                                    order.driver.vehicle,
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(color: AppColors.softMint, shape: BoxShape.circle),
                              child: const Icon(Icons.call_rounded, color: AppColors.emerald, size: 20),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(color: Color(0xFFDCF8C6), shape: BoxShape.circle),
                              child: const Icon(Icons.chat_rounded, color: Color(0xFF128C7E), size: 20),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Order info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('معلومات الطلب', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                                  const SizedBox(height: 6),
                                  Text('رقم الطلب: ${order.orderNumber}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                  Text('طريقة الدفع: ${order.paymentMethod}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text('المجموع: ${formatYer(order.total)}', style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            const SizedBox(width: 72, child: QatBasketVisual(height: 70)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TelemetryBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _TelemetryBox({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.emerald, size: 22),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.deepForest)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LiveRouteMapPainter extends CustomPainter {
  final double progress;
  final double pulse;

  _LiveRouteMapPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.35), Offset(size.width, size.height * 0.25), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.72), Offset(size.width, size.height * 0.60), roadPaint);
    canvas.drawLine(Offset(size.width * 0.25, 0), Offset(size.width * 0.42, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.68, 0), Offset(size.width * 0.56, size.height), roadPaint);

    final start = Offset(size.width * 0.16, size.height * 0.70);
    final end = Offset(size.width * 0.82, size.height * 0.30);

    final routePath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(size.width * 0.38, size.height * 0.65, size.width * 0.55, size.height * 0.28, end.dx, end.dy);

    canvas.drawPath(
      routePath,
      Paint()
        ..color = AppColors.emerald
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Pulsing courier dot
    final courier = Offset.lerp(start, end, progress.clamp(0.0, 1.0))!;
    canvas.drawCircle(
      courier,
      16 + (pulse * 22),
      Paint()..color = AppColors.limeAccent.withOpacity((1.0 - pulse) * 0.45),
    );
    canvas.drawCircle(courier, 12, Paint()..color = AppColors.limeAccent);
    canvas.drawCircle(courier, 6, Paint()..color = AppColors.deepForest);

    // Start pin
    canvas.drawCircle(start, 10, Paint()..color = AppColors.emerald);
    canvas.drawCircle(start, 4, Paint()..color = Colors.white);

    // End pin
    canvas.drawCircle(end, 11, Paint()..color = AppColors.danger);
    canvas.drawCircle(end, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _LiveRouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}
