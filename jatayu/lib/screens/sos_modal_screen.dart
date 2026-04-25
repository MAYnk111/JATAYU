import 'package:flutter/material.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:jeev_pulse/screens/sos_contact_selection.dart';
import 'package:jeev_pulse/screens/sos_alert_sent_screen.dart';

class SOSModalScreen extends StatefulWidget {
  const SOSModalScreen({Key? key}) : super(key: key);

  @override
  State<SOSModalScreen> createState() => _SOSModalScreenState();
}

class _SOSModalScreenState extends State<SOSModalScreen> {
  int _selectedOption = -1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      appBar: AppBar(
        title: const Text('Emergency SOS'),
        centerTitle: true,
        backgroundColor: AppTheme.medicalBg,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Emergency Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.sosRed.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emergency,
                size: 64,
                color: AppTheme.sosRed,
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              '🚨 Emergency SOS',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppTheme.sosRed,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Subtitle
            Text(
              'Select emergency action',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Option 1: Call Ambulance
            _buildSOSOption(
              context,
              index: 0,
              icon: Icons.local_taxi,
              title: 'Call Ambulance',
              subtitle: 'Emergency Medical Services',
              phoneNumber: '108',
              onTap: () {
                setState(() => _selectedOption = 0);
                Future.delayed(const Duration(milliseconds: 500), () {
                  _handleCallAmbulance(context);
                });
              },
            ),
            const SizedBox(height: 16),

            // Option 2: Alert Family & Doctor
            _buildSOSOption(
              context,
              index: 1,
              icon: Icons.notifications_active,
              title: 'Alert Family & Doctor',
              subtitle: 'Share your location & vitals',
              phoneNumber: '',
              onTap: () {
                setState(() => _selectedOption = 1);
                Future.delayed(const Duration(milliseconds: 500), () {
                  _handleAlertContacts(context);
                });
              },
            ),
            const SizedBox(height: 16),

            // Option 3: Find Hospitals
            _buildSOSOption(
              context,
              index: 2,
              icon: Icons.local_hospital,
              title: 'Find Nearby Hospitals',
              subtitle: 'Locate nearest emergency facilities',
              phoneNumber: '',
              onTap: () {
                setState(() => _selectedOption = 2);
                Future.delayed(const Duration(milliseconds: 500), () {
                  _handleFindHospitals(context);
                });
              },
            ),
            const SizedBox(height: 32),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.textSecondary),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSOption(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required String phoneNumber,
    required VoidCallback onTap,
  }) {
    final isSelected = _selectedOption == index;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.sosRed.withOpacity(0.15)
              : AppTheme.medicalElevated,
          border: Border.all(
            color: isSelected ? AppTheme.sosRed : AppTheme.primaryAccent,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.sosRed.withOpacity(0.2)
                        : AppTheme.primaryAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? AppTheme.sosRed : AppTheme.primaryAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: isSelected
                                      ? AppTheme.sosRed
                                      : AppTheme.textPrimary,
                                ),
                      ),
                      Text(
                        subtitle,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                      ),
                    ],
                  ),
                ),
                if (phoneNumber.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.sosRed,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      phoneNumber,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.sosRed,
                  ),
                  child: const Text('Proceed'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _handleCallAmbulance(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.medicalSurface,
        title: Text(
          'Calling Ambulance',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.sosRed,
              ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emergency services (108) are being contacted...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.medicalElevated,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Details:', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('📍 Location: Shared', style: Theme.of(context).textTheme.bodySmall),
                  Text('❤️ Heart Rate: 82 BPM', style: Theme.of(context).textTheme.bodySmall),
                  Text('🫁 SpO2: 97%', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const LinearProgressIndicator(
              value: 0.7,
              minHeight: 4,
              backgroundColor: AppTheme.medicalElevated,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sosRed),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Show alert sent screen
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SOSAlertSentScreen(),
                    ),
                  );
                }
              });
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _handleAlertContacts(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SOSContactSelectionScreen(),
      ),
    );
  }

  void _handleFindHospitals(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.medicalSurface,
        title: const Text('Nearby Hospitals'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildHospitalTile('Apollo Hospital', '🏥', '2.3 km', '108'),
              _buildHospitalTile('Max Healthcare', '🏥', '3.1 km', '1071'),
              _buildHospitalTile('Fortis Hospital', '🏥', '4.5 km', '1072'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHospitalTile(String name, String emoji, String distance, String phone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.medicalElevated,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$emoji $name', style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(distance, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.sosRed,
              ),
              child: Text(phone),
            ),
          ],
        ),
      ),
    );
  }
}
