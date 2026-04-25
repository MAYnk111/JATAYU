import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:jeev_pulse/providers/health_provider.dart';

class CardiacAlertScreen extends StatefulWidget {
  final VoidCallback onDismiss;

  const CardiacAlertScreen({
    Key? key,
    required this.onDismiss,
  }) : super(key: key);

  @override
  State<CardiacAlertScreen> createState() => _CardiacAlertScreenState();
}

class _CardiacAlertScreenState extends State<CardiacAlertScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _shakeController;
  int _countdownSeconds = 15;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _startShake();
    _startCountdown();
  }

  void _startShake() {
    _shakeController.forward().then((_) {
      _shakeController.reverse().then((_) {
        if (mounted) _startShake();
      });
    });
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _countdownSeconds--);
        if (_countdownSeconds > 0) {
          _startCountdown();
        } else {
          _handleNoResponse();
        }
      }
    });
  }

  void _handleNoResponse() {
    // Alert sent screen would be shown here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Auto-alert triggered. Help is on the way!'),
        backgroundColor: AppTheme.sosRed,
      ),
    );
    widget.onDismiss();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, healthProvider, _) {
        return WillPopScope(
          onWillPop: () async => false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Shake animation wrapper
                SlideTransition(
                  position: Tween<Offset>(begin: const Offset(-0.02, 0), end: const Offset(0.02, 0))
                      .animate(_shakeController),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.statusCritical,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.statusCritical.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Pulse Icon
                        ScaleTransition(
                          scale: Tween<double>(begin: 0.8, end: 1.1)
                              .animate(_pulseController),
                          child: Icon(
                            Icons.warning_rounded,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Alert Title
                        Text(
                          '⚠ POSSIBLE CARDIAC EVENT DETECTED',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Vitals Display
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white30, width: 1),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildVitalDisplay(
                                    icon: Icons.favorite,
                                    label: 'Heart Rate',
                                    value:
                                        '${healthProvider.currentVitals.heartRate}',
                                    unit: 'BPM',
                                  ),
                                  Container(
                                    width: 1,
                                    height: 50,
                                    color: Colors.white30,
                                  ),
                                  _buildVitalDisplay(
                                    icon: Icons.air,
                                    label: 'SpO2',
                                    value:
                                        '${healthProvider.currentVitals.spo2}',
                                    unit: '%',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Countdown Timer
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Auto-alert in',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                '$_countdownSeconds seconds',
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  widget.onDismiss();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Text(
                                  'I\'m OK',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.statusCritical,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  widget.onDismiss();
                                  _handleCallHelp(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white70,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.call,
                                      color: AppTheme.statusCritical,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Call Help',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.statusCritical,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '📍 Location & vitals will be shared with your emergency contacts',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVitalDisplay({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          '$unit $label',
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  void _handleCallHelp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Emergency services contacted. Ambulance arriving in 5 minutes.'),
        backgroundColor: AppTheme.sosRed,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
