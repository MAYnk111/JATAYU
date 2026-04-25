import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeev_pulse/providers/health_provider.dart';
import 'package:jeev_pulse/screens/ble_scan_screen.dart';
import 'package:jeev_pulse/theme/app_theme.dart';

class DeviceSelectionScreen extends StatefulWidget {
  const DeviceSelectionScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<DeviceSelectionScreen> createState() => _DeviceSelectionScreenState();
}

class _DeviceSelectionScreenState extends State<DeviceSelectionScreen> {
  String _selectedDevice = 'smartwatch';

  void _selectDevice(BuildContext context, String device) {
    setState(() {
      _selectedDevice = device;
    });
    context.read<HealthProvider>().setSelectedDevice(device);
  }

  void _openSmartwatchFlow(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BleScanScreen(
          onConnected: widget.onContinue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDevice = context.watch<HealthProvider>().selectedDevice;
    _selectedDevice = selectedDevice;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                      'Choose Your Device',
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
                  'Select the device you want to connect',
                  style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 18),
                _deviceCard(
                  context: context,
                  imagePath: 'assets/images/band.png',
                  title: 'JATAYU Band',
                  subtitle: 'Connect your JATAYU\nIoT health band',
                  isSelected: _selectedDevice == 'band',
                  onTap: () => _selectDevice(context, 'band'),
                ),
                const SizedBox(height: 12),
                _deviceCard(
                  context: context,
                  imagePath: 'assets/images/watch.png',
                  title: 'Connect Smartwatch',
                  subtitle: 'Sync data from your\nexisting smartwatch',
                  isSelected: _selectedDevice == 'smartwatch',
                  onTap: () {
                    _selectDevice(context, 'smartwatch');
                    _openSmartwatchFlow(context);
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.medicalSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x2246D2C6)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified, color: AppTheme.primaryAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You can change or reconnect device anytime from settings.',
                          style: GoogleFonts.poppins(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_selectedDevice == 'smartwatch') {
                        _openSmartwatchFlow(context);
                        return;
                      }
                      widget.onContinue();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Continue',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF053543),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _deviceCard({
    required BuildContext context,
    required String imagePath,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.medicalSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? AppTheme.primaryAccent : const Color(0x2246D2C6), width: isSelected ? 1.8 : 1),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: AppTheme.primaryAccent.withValues(alpha: 0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF082F3E),
                ),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      errorBuilder: (_, __, ___) => const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: isSelected ? AppTheme.primaryAccent : AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 23,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
