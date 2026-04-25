import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:jeev_pulse/providers/health_provider.dart';
import 'package:jeev_pulse/theme/app_theme.dart';

enum _PairingVisualState {
  connecting,
  success,
  error,
}

class SmartwatchConnectionAnimationScreen extends StatefulWidget {
  const SmartwatchConnectionAnimationScreen({
    super.key,
    required this.scanResult,
    required this.onConnected,
  });

  final ScanResult scanResult;
  final VoidCallback onConnected;

  @override
  State<SmartwatchConnectionAnimationScreen> createState() => _SmartwatchConnectionAnimationScreenState();
}

class _SmartwatchConnectionAnimationScreenState extends State<SmartwatchConnectionAnimationScreen>
    with SingleTickerProviderStateMixin {
  static const String _heartRateCharacteristicUuid = '00002a37-0000-1000-8000-00805f9b34fb';

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  Timer? _statusTimer;
  StreamSubscription<List<int>>? _heartRateSub;

  List<int> _latestBleValue = const [];

  _PairingVisualState _visualState = _PairingVisualState.connecting;
  String _statusText = 'Scanning for device...';
  String _errorText = '';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startPairing();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _heartRateSub?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startPairing() async {
    final provider = context.read<HealthProvider>();
    final device = widget.scanResult.device;
    final deviceName = _deviceLabel(widget.scanResult);
    _latestBleValue = const [];

    setState(() {
      _visualState = _PairingVisualState.connecting;
      _statusText = 'Scanning for device...';
      _errorText = '';
    });

    provider.setBluetoothConnection(
      connected: false,
      deviceName: deviceName,
      syncing: true,
    );

    final startedAt = DateTime.now();
    _startStatusTimeline(startedAt);

    try {
      await device.connect(
        license: License.free,
        timeout: const Duration(seconds: 14),
        autoConnect: false,
      );

      final services = await device.discoverServices(timeout: 15);
      final heartRateCharacteristic = _findHeartRateCharacteristic(services);

      if (heartRateCharacteristic != null) {
        await heartRateCharacteristic.setNotifyValue(true);

        _heartRateSub?.cancel();
        _heartRateSub = heartRateCharacteristic.lastValueStream.listen((value) {
          if (value.isEmpty) {
            return;
          }
          _latestBleValue = List<int>.from(value);
          provider.onDataReceived(_latestBleValue);
        });

        if (heartRateCharacteristic.lastValue.isNotEmpty) {
          _latestBleValue = List<int>.from(heartRateCharacteristic.lastValue);
          provider.onDataReceived(_latestBleValue);
        }
      }

      final elapsed = DateTime.now().difference(startedAt);
      const minimumShowDuration = Duration(seconds: 4);
      if (elapsed < minimumShowDuration) {
        await Future<void>.delayed(minimumShowDuration - elapsed);
      }

      if (!mounted) {
        return;
      }

      provider.setBluetoothConnection(
        connected: true,
        deviceName: deviceName,
        syncing: false,
      );

      _statusTimer?.cancel();
      setState(() {
        _visualState = _PairingVisualState.success;
        _statusText = 'Smartwatch Connected Successfully';
      });

      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (!mounted) {
        return;
      }
      widget.onConnected();
    } catch (error) {
      if (!mounted) {
        return;
      }
      _statusTimer?.cancel();
      _heartRateSub?.cancel();

      provider.setBluetoothConnection(
        connected: false,
        deviceName: deviceName,
        syncing: false,
      );

      try {
        await device.disconnect();
      } catch (_) {
        // Ignore disconnect errors during retry flow.
      }

      setState(() {
        _visualState = _PairingVisualState.error;
        _statusText = 'Connection Failed';
        _errorText = error.toString();
      });
    }
  }

  void _startStatusTimeline(DateTime startedAt) {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted || _visualState != _PairingVisualState.connecting) {
        return;
      }

      final elapsedSeconds = DateTime.now().difference(startedAt).inSeconds;
      String nextStatus = 'Scanning for device...';
      if (elapsedSeconds >= 4) {
        nextStatus = 'Syncing health data...';
      } else if (elapsedSeconds >= 2) {
        nextStatus = 'Establishing secure connection...';
      }

      if (nextStatus != _statusText) {
        setState(() {
          _statusText = nextStatus;
        });
      }
    });
  }

  String _deviceLabel(ScanResult result) {
    final name = result.device.platformName.trim();
    return name.isNotEmpty ? name : 'Nearby Bluetooth device';
  }

  BluetoothCharacteristic? _findHeartRateCharacteristic(List<BluetoothService> services) {
    for (final service in services) {
      for (final characteristic in service.characteristics) {
        if (characteristic.uuid.toString().toLowerCase() == _heartRateCharacteristicUuid) {
          return characteristic;
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Connecting to Smartwatch...',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: Curves.easeInOut,
                    switchOutCurve: Curves.easeInOut,
                    child: _buildCenterVisual(),
                  ),
                  const SizedBox(height: 26),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeInOut,
                    switchOutCurve: Curves.easeInOut,
                    child: Text(
                      _statusText,
                      key: ValueKey<String>(_statusText),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (_visualState == _PairingVisualState.error) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _startPairing,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      child: Text(
                        'Retry',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF053543),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterVisual() {
    switch (_visualState) {
      case _PairingVisualState.connecting:
        return ScaleTransition(
          key: const ValueKey<String>('connecting'),
          scale: _pulseAnimation,
          child: SizedBox(
            width: 168,
            height: 168,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  width: 168,
                  height: 168,
                  child: CircularProgressIndicator(
                    strokeWidth: 7,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryAccent),
                  ),
                ),
                Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A3B4D),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x2243D2C5), width: 2),
                  ),
                  child: const Icon(Icons.watch, color: AppTheme.primaryAccent, size: 44),
                ),
              ],
            ),
          ),
        );
      case _PairingVisualState.success:
        return TweenAnimationBuilder<double>(
          key: const ValueKey<String>('success'),
          tween: Tween<double>(begin: 0.7, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOut,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.medicalSurface,
              border: Border.all(color: AppTheme.statusStable, width: 3),
              boxShadow: const [AppTheme.softShadow],
            ),
            child: const Icon(Icons.check_circle, size: 86, color: AppTheme.statusStable),
          ),
        );
      case _PairingVisualState.error:
        return Container(
          key: const ValueKey<String>('error'),
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.medicalSurface,
            border: Border.all(color: Colors.orangeAccent, width: 2.5),
            boxShadow: const [AppTheme.softShadow],
          ),
          child: const Icon(Icons.error_outline, size: 76, color: Colors.orangeAccent),
        );
    }
  }
}
