import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:jeev_pulse/screens/smartwatch_connection_animation_screen.dart';
import 'package:jeev_pulse/theme/app_theme.dart';

enum _BleFlowState {
  idle,
  scanning,
  connecting,
  connected,
  syncing,
  error,
}

class BleScanScreen extends StatefulWidget {
  const BleScanScreen({super.key, required this.onConnected});

  final VoidCallback onConnected;

  @override
  State<BleScanScreen> createState() => _BleScanScreenState();
}

class _BleScanScreenState extends State<BleScanScreen> {
  final List<ScanResult> _scanResults = [];
  StreamSubscription<List<ScanResult>>? _scanResultsSub;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSub;
  Timer? _scanTimer;

  _BleFlowState _flowState = _BleFlowState.idle;
  String _statusMessage = 'Preparing Bluetooth scan...';
  String _errorMessage = '';
  bool _isPromptingEnableBluetooth = false;

  @override
  void initState() {
    super.initState();
    _scanResultsSub = FlutterBluePlus.scanResults.listen((results) {
      if (!mounted) {
        return;
      }
      setState(() {
        _scanResults
          ..clear()
          ..addAll(_uniqueResults(results));
      });
    });

    _adapterStateSub = FlutterBluePlus.adapterState.listen((state) {
      if (!mounted) {
        return;
      }
      if (state == BluetoothAdapterState.on && _flowState == _BleFlowState.idle) {
        _startScan();
      } else if (state != BluetoothAdapterState.on) {
        setState(() {
          _flowState = _BleFlowState.error;
          _statusMessage = 'Bluetooth is off. Turn it on to continue.';
          _errorMessage = 'Bluetooth adapter is unavailable.';
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepareScan();
    });
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _scanResultsSub?.cancel();
    _adapterStateSub?.cancel();
    super.dispose();
  }

  Future<void> _prepareScan() async {
    final bluetoothEnabled = await _ensureBluetoothEnabled();
    if (!bluetoothEnabled) {
      return;
    }

    final permissionsGranted = await _ensureBlePermissions();
    if (!permissionsGranted) {
      return;
    }

    await _startScan();
  }

  Future<bool> _ensureBlePermissions() async {
    if (!Platform.isAndroid) {
      return true;
    }

    final permissions = [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ];

    for (final permission in permissions) {
      final status = await permission.status;
      if (status.isGranted || status.isLimited) {
        continue;
      }

      final requested = await permission.request();
      if (requested.isGranted || requested.isLimited) {
        continue;
      }

      if (requested.isPermanentlyDenied) {
        await _showPermissionRequiredDialog(
          message: 'Bluetooth permission required',
          actionLabel: 'Open Settings',
          onAction: () async {
            await openAppSettings();
          },
        );
      } else {
        await _showPermissionRequiredDialog(
          message: 'Bluetooth permission required',
          actionLabel: 'Retry',
          onAction: () async {
            if (mounted) {
              await _prepareScan();
            }
          },
        );
      }
      return false;
    }

    return true;
  }

  Future<bool> _ensureBluetoothEnabled() async {
    final adapterState = FlutterBluePlus.adapterStateNow;
    if (adapterState == BluetoothAdapterState.on) {
      return true;
    }

    if (!mounted) {
      return false;
    }

    await _showEnableBluetoothDialog();
    return false;
  }

  Future<void> _showPermissionRequiredDialog({
    required String message,
    required String actionLabel,
    required Future<void> Function() onAction,
  }) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _flowState = _BleFlowState.error;
      _statusMessage = message;
      _errorMessage = '';
    });

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Bluetooth permission required'),
          content: const Text(
            'This app needs Bluetooth scan, Bluetooth connect, and location access to find and connect to your smartwatch.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await onAction();
              },
              child: Text(actionLabel),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEnableBluetoothDialog() async {
    if (!mounted || _isPromptingEnableBluetooth) {
      return;
    }

    _isPromptingEnableBluetooth = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Turn on Bluetooth'),
            content: const Text(
              'Bluetooth is off. Please enable it to scan for your smartwatch.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  try {
                    await FlutterBluePlus.turnOn();
                    if (mounted) {
                      await _prepareScan();
                    }
                  } catch (_) {
                    if (mounted) {
                      setState(() {
                        _flowState = _BleFlowState.error;
                        _statusMessage = 'Bluetooth is off. Turn it on to continue.';
                        _errorMessage = '';
                      });
                    }
                  }
                },
                child: const Text('Enable'),
              ),
            ],
          );
        },
      );
    } finally {
      _isPromptingEnableBluetooth = false;
    }
  }

  Future<void> _startScan() async {
    _scanTimer?.cancel();

    if (!mounted) {
      return;
    }

    setState(() {
      _flowState = _BleFlowState.scanning;
      _statusMessage = 'Scanning nearby devices...';
      _errorMessage = '';
      _scanResults.clear();
    });

    try {
      final bluetoothOn = FlutterBluePlus.adapterStateNow == BluetoothAdapterState.on;
      if (!bluetoothOn) {
        await _showEnableBluetoothDialog();
        return;
      }
      await FlutterBluePlus.startScan();
      _scanTimer = Timer(const Duration(seconds: 6), () async {
        try {
          await FlutterBluePlus.stopScan();
        } catch (_) {
          // Ignore scan shutdown errors.
        }
        if (!mounted) {
          return;
        }
        if (_flowState == _BleFlowState.scanning && _scanResults.isEmpty) {
          setState(() {
            _statusMessage = 'No devices found yet. Try scanning again.';
          });
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _flowState = _BleFlowState.error;
        _statusMessage = 'Unable to start Bluetooth scan.';
        _errorMessage = error.toString();
      });
    }
  }

  List<ScanResult> _uniqueResults(List<ScanResult> results) {
    final seen = <String>{};
    final unique = <ScanResult>[];
    for (final result in results) {
      final id = result.device.remoteId.toString();
      if (seen.add(id)) {
        unique.add(result);
      }
    }
    unique.sort((a, b) {
      final nameA = _deviceLabel(a).toLowerCase();
      final nameB = _deviceLabel(b).toLowerCase();
      return nameA.compareTo(nameB);
    });
    return unique;
  }

  String _deviceLabel(ScanResult result) {
    final deviceName = result.device.platformName.trim();
    if (deviceName.isNotEmpty) {
      return deviceName;
    }
    return 'Nearby Bluetooth device';
  }

  Future<void> _connectToDevice(ScanResult result) async {
    if (_flowState == _BleFlowState.connecting || !mounted) {
      return;
    }

    final navigator = Navigator.of(context);

    _scanTimer?.cancel();
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {
      // Ignore scan shutdown errors.
    }


    setState(() {
      _flowState = _BleFlowState.connecting;
      _statusMessage = 'Opening connection flow...';
      _errorMessage = '';
    });

    await navigator.push(
      MaterialPageRoute(
        builder: (_) => SmartwatchConnectionAnimationScreen(
          scanResult: result,
          onConnected: widget.onConnected,
        ),
      ),
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _flowState = _BleFlowState.idle;
      _statusMessage = 'Scan complete. Choose a device to connect.';
      _errorMessage = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasDevices = _scanResults.isNotEmpty;
    final isScanning = _flowState == _BleFlowState.scanning;
    final isConnecting = _flowState == _BleFlowState.connecting;
    final isConnected = _flowState == _BleFlowState.connected || _flowState == _BleFlowState.syncing;

    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                    ),
                    const Spacer(),
                    Text(
                      'Bluetooth Smartwatch',
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 20,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Scan, connect, and sync your smartwatch without leaving the app.',
                  style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                _statusCard(),
                const SizedBox(height: 12),
                if (isScanning || hasDevices) _deviceListCard() else _emptyStateCard(),
                const SizedBox(height: 12),
                _actionRow(),
                if (isConnecting) ...[
                  const SizedBox(height: 12),
                  _progressCard('Connecting to smartwatch...'),
                ],
                if (isConnected && _statusMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _connectedCard(),
                ],
                if (_flowState == _BleFlowState.error && _errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _errorCard(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusCard() {
    final accentColor = _flowState == _BleFlowState.error
        ? Colors.orangeAccent
        : _flowState == _BleFlowState.connected || _flowState == _BleFlowState.syncing
            ? AppTheme.statusStable
            : AppTheme.primaryAccent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: const Color(0x2243D2C5)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusMessage,
                  style: GoogleFonts.poppins(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _flowState == _BleFlowState.error
                      ? 'Tap retry to request permissions or restart the scan.'
                      : 'Nearby Bluetooth devices will appear below.',
                  style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (_flowState == _BleFlowState.scanning)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _deviceListCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: const Color(0x2243D2C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nearby devices',
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          ..._scanResults.map(_scanResultTile),
        ],
      ),
    );
  }

  Widget _scanResultTile(ScanResult result) {
    final device = result.device;
    final deviceName = _deviceLabel(result);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _flowState == _BleFlowState.connecting ? null : () => _connectToDevice(result),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF082A36),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x2243D2C5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C3E52),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.watch, color: AppTheme.primaryAccent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deviceName,
                        style: GoogleFonts.poppins(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ID: ${device.remoteId}',
                        style: GoogleFonts.poppins(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Connect',
                  style: GoogleFonts.poppins(
                    color: AppTheme.primaryAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyStateCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: const Color(0x2243D2C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No devices yet',
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Keep Bluetooth on and tap Scan again to discover nearby watches or bands.',
            style: GoogleFonts.poppins(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow() {
    final showScanButton = _flowState != _BleFlowState.connecting;
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: showScanButton ? _prepareScan : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryAccent,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            child: Text(
              _flowState == _BleFlowState.scanning ? 'Scanning...' : 'Scan Again',
              style: GoogleFonts.poppins(
                color: const Color(0xFF053543),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton(
            onPressed: () => openAppSettings(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.textPrimary,
              side: const BorderSide(color: Color(0x2243D2C5)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            child: Text(
              'Open Settings',
              style: GoogleFonts.poppins(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _progressCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: const Color(0x2243D2C5)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                color: AppTheme.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _connectedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: const Color(0x2243D2C5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppTheme.statusStable),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _statusMessage,
              style: GoogleFonts.poppins(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bluetooth error',
            style: GoogleFonts.poppins(
              color: Colors.orangeAccent,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _errorMessage,
            style: GoogleFonts.poppins(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
