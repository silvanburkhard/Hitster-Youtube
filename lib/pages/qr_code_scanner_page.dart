import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hitster_youtube/pages/appear.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrCodeScannerPage extends StatefulWidget {
  const QrCodeScannerPage({super.key});

  @override
  State<QrCodeScannerPage> createState() => _QrCodeScannerPageState();
}

class _QrCodeScannerPageState extends State<QrCodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    // Nicht noDuplicates: Android merkt sich damit auch Codes ausserhalb des
    // Rahmens und ignoriert sie danach im Rahmen.
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  // Verhindert parallele Verarbeitung mehrerer Scans
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    isOffline.addListener(_onConnectionChanged);
  }

  @override
  void dispose() {
    isOffline.removeListener(_onConnectionChanged);
    _controller.dispose();
    super.dispose();
  }

  // Unter der Offline-Seite soll die Kamera nicht weiterscannen
  Future<void> _onConnectionChanged() async {
    if (_isProcessing) return;
    try {
      await (isOffline.value ? _controller.stop() : _controller.start());
    } catch (e) {
      debugPrint('Fehler beim Umschalten des Scanners: $e');
    }
  }

  Future<void> _onDetect(BarcodeCapture barcodeCapture) async {
    if (_isProcessing) return;
    _isProcessing = true;

    final code = barcodeCapture.barcodes.firstOrNull?.rawValue;

    if (code == null || code.isEmpty) {
      _isProcessing = false;
      return;
    }

    if (!mounted) {
      _isProcessing = false;
      return;
    }

    if (AppSettings.instance.vibrateOnScan) HapticFeedback.vibrate();

    try {
      await _controller.stop();
    } catch (e) {
      debugPrint('Fehler beim Stoppen des Scanners: $e');
    }

    // Whitespace/Newlines aus dem QR-Code entfernen; http(s):// ignoriert
    // DatabaseHelper.getSongByHitsterUrl.
    final String targetUrl = code.trim();

    debugPrint('Suche in DB nach URL: $targetUrl');

    if (mounted) {
      await Navigator.of(
        context,
      ).pushNamed('/audio_player_page', arguments: targetUrl);
    }

    // Scanner nach Rückkehr von der AudioPlayerPage neu starten – nur wenn
    // die Seite noch existiert (der User könnte z.B. über die App-Leiste
    // komplett zurückgesprungen sein, während gescannt wurde).
    if (mounted) {
      try {
        await _controller.start();
      } catch (e) {
        debugPrint('Fehler beim Starten des Scanners: $e');
      }
    }

    _isProcessing = false;
  }

  Future<void> _toggleTorch() async {
    haptic(HapticFeedback.lightImpact);
    try {
      await _controller.toggleTorch();
    } catch (e) {
      debugPrint('Fehler beim Schalten der Taschenlampe: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final double scanSize = min(280, screenSize.height * 0.45);
    // Im Querformat eines Handys liegt die Lampe neben statt unter dem Text
    final isLow = screenSize.height < 600;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 35),
            onPressed: () {
              haptic(HapticFeedback.lightImpact);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/homepage',
                (route) => false,
              );
            },
          ),
          const SizedBox(width: 15),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            // Nur Codes im sichtbaren Rahmen erkennen
            scanWindow: Rect.fromCenter(
              center: screenSize.center(Offset.zero),
              width: scanSize,
              height: scanSize,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: ScannerOverlayPainter(scanAreaSize: scanSize),
            ),
          ),
          Center(
            child: Breathing(
              child: CustomPaint(
                size: Size(scanSize, scanSize),
                painter: HitsterFramePainter(),
              ),
            ),
          ),
          Positioned(
            top: (screenSize.height / 2) + (scanSize / 2) + 30,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                context.l10n.scanHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: isLow ? 20 : 60,
            left: isLow ? null : 0,
            right: isLow ? 20 : 0,
            child: Center(
              child: ValueListenableBuilder(
                valueListenable: _controller,
                // Webcams haben keine Lampe
                builder: (context, state, _) =>
                    kIsWeb && state.torchState == TorchState.unavailable
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: Icon(
                          state.torchState == TorchState.on
                              ? Icons.flashlight_off_rounded
                              : Icons.flashlight_on_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                        onPressed: _toggleTorch,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  final double scanAreaSize;
  const ScannerOverlayPainter({required this.scanAreaSize});

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = Colors.black.withAlpha(115);
    final screenPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutOutPath = Path()
      ..addRect(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: scanAreaSize,
          height: scanAreaSize,
        ),
      );

    final combinedPath = Path.combine(
      PathOperation.difference,
      screenPath,
      cutOutPath,
    );
    canvas.drawPath(combinedPath, backgroundPaint);
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) =>
      oldDelegate.scanAreaSize != scanAreaSize;
}

class HitsterFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    const double len = 45;

    // Ecken des Scan-Rahmens
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(0, size.height - len),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
