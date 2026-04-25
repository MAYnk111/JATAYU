import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:jeev_pulse/theme/app_theme.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.medicalBg,
        appBar: AppBar(
          title: const Text('Your Doctors'),
          centerTitle: true,
          backgroundColor: AppTheme.medicalBg,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              color: AppTheme.medicalElevated,
              child: const TabBar(
                labelColor: AppTheme.primaryAccent,
                unselectedLabelColor: AppTheme.textSecondary,
                indicatorColor: AppTheme.primaryAccent,
                tabs: [
                  Tab(icon: Icon(Icons.person), text: 'Your Doctor'),
                  Tab(icon: Icon(Icons.location_on), text: 'Nearby'),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            _DoctorListTab(),
            _NearbyDoctorsTab(),
          ],
        ),
      ),
    );
  }
}

class _DoctorListTab extends StatelessWidget {
  const _DoctorListTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _doctorCard(
            context,
            name: 'Dr. Ananya Sharma',
            specialization: 'Cardiologist',
            distanceLabel: '2.5 km away',
            rating: 4.8,
            phone: '+91 98765 12345',
            latitude: 28.6139,
            longitude: 77.2090,
            image: '👩‍⚕️',
          ),
          const SizedBox(height: 12),
          _doctorCard(
            context,
            name: 'Dr. Raj Mehta',
            specialization: 'General Physician',
            distanceLabel: '3.2 km away',
            rating: 4.6,
            phone: '+91 98765 12346',
            latitude: 28.6155,
            longitude: 77.2080,
            image: '👨‍⚕️',
          ),
        ],
      ),
    );
  }
}

class _NearbyDoctorsTab extends StatefulWidget {
  const _NearbyDoctorsTab();

  @override
  State<_NearbyDoctorsTab> createState() => _NearbyDoctorsTabState();
}

class _NearbyDoctorsTabState extends State<_NearbyDoctorsTab> {
  final TextEditingController _specialtyController = TextEditingController();
  bool _isLaunching = false;

  @override
  void dispose() {
    _specialtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.medicalSurface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [AppTheme.softShadow],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppTheme.primaryAccent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search doctors near you by specialty.',
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _specialtyController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Enter specialty (e.g. cardiologist)',
              prefixIcon: const Icon(Icons.medical_services_outlined),
              filled: true,
              fillColor: AppTheme.medicalSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            style: GoogleFonts.poppins(color: AppTheme.textPrimary),
            onSubmitted: (_) => _findDoctors(context),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLaunching ? null : () => _findDoctors(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isLaunching
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      'Find Doctors',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF053543),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _findDoctors(BuildContext context) async {
    final specialty = _specialtyController.text.trim();
    if (specialty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a specialty first.'),
          backgroundColor: AppTheme.primaryAccent,
        ),
      );
      return;
    }

    final mapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('$specialty near me')}',
    );

    setState(() {
      _isLaunching = true;
    });

    try {
      await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Maps.'),
          backgroundColor: AppTheme.primaryAccent,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLaunching = false;
      });
    }
  }
}

Widget _doctorCard(
  BuildContext context, {
  required String name,
  required String specialization,
  required String distanceLabel,
  required double rating,
  required String phone,
  required double latitude,
  required double longitude,
  required String image,
  String actionLabel = 'View',
}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.medicalSurface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [AppTheme.softShadow],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              image,
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    specialization,
                    style: GoogleFonts.poppins(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$distanceLabel • Rating $rating',
                    style: GoogleFonts.poppins(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: phone.isEmpty
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Phone number not available for this doctor.'),
                            backgroundColor: AppTheme.primaryAccent,
                          ),
                        );
                      }
                    : () async {
                        final uri = Uri.parse('tel:$phone');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        } else {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not open dialer.'),
                              backgroundColor: AppTheme.primaryAccent,
                            ),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryAccent,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Call',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF053543),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final mapsUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
                  try {
                    await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
                  } catch (_) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open Maps.'),
                        backgroundColor: AppTheme.primaryAccent,
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primaryAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  actionLabel,
                  style: GoogleFonts.poppins(
                    color: AppTheme.primaryAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
