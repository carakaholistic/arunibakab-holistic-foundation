import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ClinicLoaderIconType {
  stethoscope,
  khalvaYantra,
  labCoat,
  greenPlus,
  pillContainer,
  tabletStrip,
  ayurvedaHerbs,
}

/// Global reference-counted loading controller.
/// Use `ClinicLoadingController.instance.run(() => ...)` or `show()` / `hide()`
/// anywhere in the app to display the randomized pop-up icon overlay ending
/// with the clinic emoji right before completion.
class ClinicLoadingController extends ChangeNotifier {
  ClinicLoadingController._();
  static final ClinicLoadingController instance = ClinicLoadingController._();

  int _activeCount = 0;
  bool _visible = false;
  bool _showingClinicEmoji = false;
  DateTime? _shownAt;
  Completer<void>? _hideCompleter;
  Timer? _finishTimer;

  bool get isVisible => _visible;
  bool get isShowingClinicEmoji => _showingClinicEmoji;

  void show() {
    _activeCount++;
    _finishTimer?.cancel();
    _finishTimer = null;

    final pending = _hideCompleter;
    _hideCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }

    if (!_visible || _showingClinicEmoji) {
      _visible = true;
      _showingClinicEmoji = false;
      _shownAt ??= DateTime.now();
      notifyListeners();
    }
  }

  Future<void> hide() {
    if (_activeCount > 0) {
      _activeCount--;
    }

    if (_activeCount > 0 || !_visible) {
      return _hideCompleter?.future ?? Future<void>.value();
    }

    if (_showingClinicEmoji && _hideCompleter != null) {
      return _hideCompleter!.future;
    }

    _hideCompleter = Completer<void>();
    final elapsedMs = _shownAt == null
        ? 360
        : DateTime.now().difference(_shownAt!).inMilliseconds;
    final minIconDelayMs = elapsedMs < 320 ? (320 - elapsedMs) : 0;

    _finishTimer?.cancel();
    _finishTimer = Timer(Duration(milliseconds: minIconDelayMs), () {
      if (_activeCount > 0) return;
      _showingClinicEmoji = true;
      notifyListeners();

      _finishTimer = Timer(const Duration(milliseconds: 550), () {
        if (_activeCount > 0) return;
        _visible = false;
        _showingClinicEmoji = false;
        _shownAt = null;
        notifyListeners();

        final completer = _hideCompleter;
        _hideCompleter = null;
        if (completer != null && !completer.isCompleted) {
          completer.complete();
        }
      });
    });

    return _hideCompleter!.future;
  }

  Future<T> run<T>(Future<T> Function() task) async {
    show();
    try {
      return await task();
    } finally {
      await hide();
    }
  }
}

/// Mounts once in `MaterialApp.builder` so the loading overlay sits above
/// every screen and dialog across the entire app.
class ClinicLoadingOverlayHost extends StatelessWidget {
  final Widget child;

  const ClinicLoadingOverlayHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ClinicLoadingController.instance,
      builder: (context, _) {
        final ctrl = ClinicLoadingController.instance;
        return Stack(
          children: [
            child,
            if (ctrl.isVisible)
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: true,
                  child: Material(
                    color: AppColors.deepTeal.withValues(alpha: 0.28),
                    child: Center(
                      child: _ClinicPopupAnimator(
                        showClinicEmoji: ctrl.isShowingClinicEmoji,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Full-screen startup loader shown before opening the Email Login screen.
/// Cycles randomized icons and always ends on the clinic emoji before finishing.
class ClinicStartupLoader extends StatefulWidget {
  final bool isAppReady;
  final VoidCallback onComplete;

  const ClinicStartupLoader({
    super.key,
    required this.isAppReady,
    required this.onComplete,
  });

  @override
  State<ClinicStartupLoader> createState() => _ClinicStartupLoaderState();
}

class _ClinicStartupLoaderState extends State<ClinicStartupLoader> {
  int _ticks = 1;
  bool _showingClinicEmoji = false;
  Timer? _readinessTimer;
  Timer? _finishTimer;

  @override
  void initState() {
    super.initState();
    _readinessTimer = Timer.periodic(
      const Duration(milliseconds: 380),
      (_) => _checkReady(),
    );
  }

  void _checkReady() {
    if (!mounted || _showingClinicEmoji) return;
    _ticks++;
    if (widget.isAppReady && _ticks >= 3) {
      _readinessTimer?.cancel();
      setState(() => _showingClinicEmoji = true);
      _finishTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) widget.onComplete();
      });
    }
  }

  @override
  void dispose() {
    _readinessTimer?.cancel();
    _finishTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ClinicPopupAnimator(showClinicEmoji: _showingClinicEmoji),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppBrand.fullName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClinicPopupAnimator extends StatefulWidget {
  final bool showClinicEmoji;

  const _ClinicPopupAnimator({required this.showClinicEmoji});

  @override
  State<_ClinicPopupAnimator> createState() => _ClinicPopupAnimatorState();
}

class _ClinicPopupAnimatorState extends State<_ClinicPopupAnimator>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  late List<ClinicLoaderIconType> _shuffledQueue;
  int _queueIndex = 0;

  late final AnimationController _popController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _cycleTimer;

  @override
  void initState() {
    super.initState();
    _shuffledQueue = List<ClinicLoaderIconType>.from(ClinicLoaderIconType.values)
      ..shuffle(_random);

    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scaleAnim = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _popController, curve: Curves.easeOutBack),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _popController, curve: Curves.easeOut),
    );
    _popController.forward();

    if (!widget.showClinicEmoji) {
      _startCycling();
    }
  }

  void _startCycling() {
    _cycleTimer?.cancel();
    _cycleTimer = Timer.periodic(
      const Duration(milliseconds: 380),
      (_) {
        if (!mounted || widget.showClinicEmoji) return;
        setState(() {
          _queueIndex++;
          if (_queueIndex >= _shuffledQueue.length) {
            _shuffledQueue.shuffle(_random);
            _queueIndex = 0;
          }
        });
        _popController.forward(from: 0);
      },
    );
  }

  @override
  void didUpdateWidget(covariant _ClinicPopupAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.showClinicEmoji && widget.showClinicEmoji) {
      _cycleTimer?.cancel();
      _popController.forward(from: 0);
    } else if (oldWidget.showClinicEmoji && !widget.showClinicEmoji) {
      _shuffledQueue.shuffle(_random);
      _queueIndex = 0;
      _popController.forward(from: 0);
      _startCycling();
    }
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: AppColors.surfaceSage,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.mutedGold, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepTeal.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: widget.showClinicEmoji
                ? const Text(
                    '\u{1F3E5}',
                    style: TextStyle(fontSize: 52, height: 1),
                  )
                : CustomPaint(
                    size: const Size(62, 62),
                    painter: ClinicMedicalIconPainter(
                      _shuffledQueue[_queueIndex],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class ClinicMedicalIconPainter extends CustomPainter {
  final ClinicLoaderIconType type;

  const ClinicMedicalIconPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64.0, size.height / 64.0);

    switch (type) {
      case ClinicLoaderIconType.stethoscope:
        _drawStethoscope(canvas);
        break;
      case ClinicLoaderIconType.khalvaYantra:
        _drawKhalvaYantra(canvas);
        break;
      case ClinicLoaderIconType.labCoat:
        _drawLabCoat(canvas);
        break;
      case ClinicLoaderIconType.greenPlus:
        _drawGreenPlus(canvas);
        break;
      case ClinicLoaderIconType.pillContainer:
        _drawPillContainer(canvas);
        break;
      case ClinicLoaderIconType.tabletStrip:
        _drawTabletStrip(canvas);
        break;
      case ClinicLoaderIconType.ayurvedaHerbs:
        _drawAyurvedaHerbs(canvas);
        break;
    }

    canvas.restore();
  }

  void _drawStethoscope(Canvas canvas) {
    final darkStroke = Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    final tealStroke = Paint()
      ..color = AppColors.primaryTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    final upper = Path()
      ..moveTo(18, 10)
      ..lineTo(18, 24)
      ..cubicTo(18, 32, 23, 37, 30, 37)
      ..cubicTo(37, 37, 42, 32, 42, 24)
      ..lineTo(42, 10);
    canvas.drawPath(upper, darkStroke);

    final goldFill = Paint()..color = AppColors.mutedGold;
    canvas.drawCircle(const Offset(18, 10), 3, goldFill);
    canvas.drawCircle(const Offset(42, 10), 3, goldFill);

    final tube = Path()
      ..moveTo(30, 37)
      ..lineTo(30, 44)
      ..cubicTo(30, 51, 35, 55, 41, 55)
      ..cubicTo(47, 55, 51, 50, 51, 44)
      ..lineTo(51, 35);
    canvas.drawPath(tube, tealStroke);

    canvas.drawCircle(const Offset(51, 31), 6, goldFill);
    canvas.drawCircle(
      const Offset(51, 31),
      6,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(
      const Offset(51, 31),
      2.2,
      Paint()..color = AppColors.backgroundCream,
    );
  }

  void _drawKhalvaYantra(Canvas canvas) {
    canvas.drawLine(
      const Offset(44, 10),
      const Offset(34, 31),
      Paint()
        ..color = const Color(0xFF6B7D75)
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(44, 10),
      const Offset(34, 31),
      Paint()
        ..color = AppColors.deepTeal
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    final bowl = Path()
      ..moveTo(12, 29)
      ..lineTo(52, 29)
      ..cubicTo(52, 43, 43, 51, 32, 51)
      ..cubicTo(21, 51, 12, 43, 12, 29)
      ..close();
    canvas.drawPath(bowl, Paint()..color = AppColors.primaryTeal);
    canvas.drawPath(
      bowl,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(21, 51, 22, 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = AppColors.deepTeal,
    );

    final rimRect = Rect.fromCenter(
      center: const Offset(32, 29),
      width: 40,
      height: 7,
    );
    canvas.drawOval(rimRect, Paint()..color = AppColors.mutedGold);
    canvas.drawOval(
      rimRect,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawLabCoat(Canvas canvas) {
    final coat = Path()
      ..moveTo(22, 12)
      ..lineTo(10, 20)
      ..lineTo(14, 31)
      ..lineTo(20, 28)
      ..lineTo(20, 54)
      ..lineTo(44, 54)
      ..lineTo(44, 28)
      ..lineTo(50, 31)
      ..lineTo(54, 20)
      ..lineTo(42, 12)
      ..lineTo(32, 23)
      ..close();

    canvas.drawPath(coat, Paint()..color = AppColors.white);
    canvas.drawPath(
      coat,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );

    final lapel = Path()
      ..moveTo(22, 12)
      ..lineTo(28, 28)
      ..lineTo(32, 23)
      ..lineTo(36, 28)
      ..lineTo(42, 12);
    canvas.drawPath(
      lapel,
      Paint()
        ..color = AppColors.primaryTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawLine(
      const Offset(32, 23),
      const Offset(32, 54),
      Paint()
        ..color = AppColors.deepTeal
        ..strokeWidth = 2,
    );

    final btnPaint = Paint()..color = AppColors.deepTeal;
    canvas.drawCircle(const Offset(29, 34), 1.4, btnPaint);
    canvas.drawCircle(const Offset(29, 41), 1.4, btnPaint);

    final pocketPaint = Paint()
      ..color = AppColors.primaryTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(22, 42, 7, 7),
        const Radius.circular(1),
      ),
      pocketPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(35, 42, 7, 7),
        const Radius.circular(1),
      ),
      pocketPaint,
    );
    canvas.drawLine(
      const Offset(37, 29),
      const Offset(41, 29),
      Paint()
        ..color = AppColors.mutedGold
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawGreenPlus(Canvas canvas) {
    final greenFill = Paint()..color = const Color(0xFF2E7D32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 10, 16, 44),
        const Radius.circular(4),
      ),
      greenFill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 24, 44, 16),
        const Radius.circular(4),
      ),
      greenFill,
    );
  }

  void _drawPillContainer(Canvas canvas) {
    final outline = Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final cap = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 10, 24, 8),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(cap, Paint()..color = AppColors.white);
    canvas.drawRRect(cap, outline);

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 18, 28, 36),
      const Radius.circular(6),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.mutedGold);
    canvas.drawRRect(body, outline);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(22, 25, 20, 20),
        const Radius.circular(2.5),
      ),
      Paint()..color = AppColors.backgroundCream,
    );

    final cross = Paint()
      ..color = AppColors.primaryTeal
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(32, 29), const Offset(32, 41), cross);
    canvas.drawLine(const Offset(26, 35), const Offset(38, 35), cross);
  }

  void _drawTabletStrip(Canvas canvas) {
    final strip = RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 8, 36, 48),
      const Radius.circular(6),
    );
    canvas.drawRRect(strip, Paint()..color = const Color(0xFFDCE5DF));
    canvas.drawRRect(
      strip,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final rows = [19.0, 32.0, 45.0];
    final cols = [25.0, 39.0];
    for (int r = 0; r < rows.length; r++) {
      final isMiddle = r == 1;
      final fill = Paint()
        ..color = isMiddle ? AppColors.softGold : AppColors.white;
      final border = Paint()
        ..color = isMiddle ? AppColors.mutedGold : AppColors.primaryTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      for (final x in cols) {
        canvas.drawCircle(Offset(x, rows[r]), 5, fill);
        canvas.drawCircle(Offset(x, rows[r]), 5, border);
      }
    }
  }

  void _drawAyurvedaHerbs(Canvas canvas) {
    final outline = Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final centerLeaf = Path()
      ..moveTo(32, 10)
      ..cubicTo(25, 18, 25, 27, 32, 34)
      ..cubicTo(39, 27, 39, 18, 32, 10)
      ..close();
    canvas.drawPath(centerLeaf, Paint()..color = const Color(0xFF2E7D32));
    canvas.drawPath(centerLeaf, outline);

    final leftLeaf = Path()
      ..moveTo(16, 20)
      ..cubicTo(15, 28, 21, 34, 30, 35)
      ..cubicTo(29, 27, 24, 21, 16, 20)
      ..close();
    canvas.drawPath(leftLeaf, Paint()..color = AppColors.primaryTeal);
    canvas.drawPath(leftLeaf, outline);

    final rightLeaf = Path()
      ..moveTo(48, 20)
      ..cubicTo(49, 28, 43, 34, 34, 35)
      ..cubicTo(35, 27, 40, 21, 48, 20)
      ..close();
    canvas.drawPath(rightLeaf, Paint()..color = AppColors.primaryTeal);
    canvas.drawPath(rightLeaf, outline);

    final vessel = Path()
      ..moveTo(16, 37)
      ..lineTo(48, 37)
      ..cubicTo(47, 47, 41, 53, 32, 53)
      ..cubicTo(23, 53, 17, 47, 16, 37)
      ..close();
    canvas.drawPath(vessel, Paint()..color = AppColors.mutedGold);
    canvas.drawPath(
      vessel,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant ClinicMedicalIconPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
