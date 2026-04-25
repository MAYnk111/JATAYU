import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:jeev_pulse/screens/breathing_session_screen.dart';
import 'package:jeev_pulse/screens/meditation_timer_screen.dart';

class WellnessScreen extends StatelessWidget {
  const WellnessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu, color: AppTheme.textPrimary),
                    const Spacer(),
                    Text(
                      'Wellness',
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.notifications_none, color: AppTheme.textPrimary),
                  ],
                ),
                const SizedBox(height: 12),
                _heroCard(),
                const SizedBox(height: 12),
                _chipRow(),
                const SizedBox(height: 12),
                _sessionCard(
                  context: context,
                  title: 'Breathing Exercises',
                  subtitle: '5 Sessions',
                  desc: 'Improve lung capacity\nand relax your mind',
                  imagePath: 'assets/images/breathing.png',
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, animation, secondaryAnimation) => const BreathingSessionScreen(),
                        transitionsBuilder: (_, animation, secondaryAnimation, child) {
                          final offset = Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
                              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(position: offset, child: child),
                          );
                        },
                        transitionDuration: const Duration(milliseconds: 280),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _sessionCard(
                  context: context,
                  title: 'Stress Relief',
                  subtitle: '7 Sessions',
                  desc: 'Reduce stress and\nfeel more calm',
                  imagePath: 'assets/images/meditation.png',
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MeditationTimerScreen(
                          title: 'Stress Relief',
                          duration: 7,
                          raga: 'Flute Meditation',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _sessionCard(
                  context: context,
                  title: 'Sleep Support',
                  subtitle: '6 Sessions',
                  desc: 'Sleep better and\nwake up refreshed',
                  imagePath: 'assets/images/sleep.png',
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MeditationTimerScreen(
                          title: 'Sleep Support',
                          duration: 6,
                          raga: 'Veena Meditation',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppTheme.softShadow],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: double.infinity,
          height: 172,
          child: Image.asset(
            'assets/images/wellness_main.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  Widget _chipRow() {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip('All', active: true),
          _chip('Breathing'),
          _chip('Stress Relief'),
          _chip('Sleep'),
        ],
      ),
    );
  }

  Widget _chip(String text, {bool active = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryAccent : AppTheme.medicalSurface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0x2246D2C6)),
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: active ? const Color(0xFF053543) : AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sessionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String desc,
    required String imagePath,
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
            boxShadow: const [AppTheme.softShadow],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    color: AppTheme.primaryAccent.withOpacity(0.14),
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
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryAccent,
                ),
                child: const Center(
                  child: Icon(Icons.arrow_forward_ios, color: Color(0xFF053543), size: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
