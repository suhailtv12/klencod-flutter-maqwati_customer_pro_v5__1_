import 'dart:async';

/// بيانات موقع مندوب التوصيل اللحظية (Live GPS Telemetry)
class LiveCourierPoint {
  final double progress; // 0.0 -> 1.0 على المسار
  final double lat;
  final double lng;
  final double speedKmh;
  final int etaMinutes;
  final bool isOnline;
  final DateTime updatedAt;

  const LiveCourierPoint({
    required this.progress,
    required this.lat,
    required this.lng,
    required this.speedKmh,
    required this.etaMinutes,
    required this.isOnline,
    required this.updatedAt,
  });
}

/// خدمة التتبع المباشر (Live) للعامل الذي يوصّل الطلب
/// تستقبل التحديثات الحقيقية من WebSocket / REST Polling عند ضبط الخادم.
class LiveTrackingService {
  final _controller = StreamController<LiveCourierPoint>.broadcast();

  Stream<LiveCourierPoint> get stream => _controller.stream;

  void pushPoint(LiveCourierPoint point) {
    if (!_controller.isClosed) {
      _controller.add(point);
    }
  }

  void dispose() {
    _controller.close();
  }
}
