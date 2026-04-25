import 'package:flutter/material.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class AIHealthScreen extends StatefulWidget {
  const AIHealthScreen({Key? key}) : super(key: key);

  @override
  State<AIHealthScreen> createState() => _AIHealthScreenState();
}

class _AIHealthScreenState extends State<AIHealthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _symptomController = TextEditingController();
  bool showResult = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _symptomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                    const Spacer(),
                    Text(
                      'AI Health',
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 24),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.medicalSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppTheme.primaryAccent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelColor: const Color(0xFF053543),
                    unselectedLabelColor: AppTheme.textSecondary,
                    labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    tabs: const [
                      Tab(text: 'Symptom Checker'),
                      Tab(text: 'Medicine Scanner'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildSymptomChecker(context),
                    _buildMedicineScanner(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSymptomChecker(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How are you feeling?',
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontSize: 31,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Describe your symptoms in your own words',
            style: GoogleFonts.poppins(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppTheme.medicalSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x2246D2C6)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _symptomController,
                    style: GoogleFonts.poppins(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'e.g. headache, dizziness, chest pain...',
                      hintStyle: GoogleFonts.poppins(color: AppTheme.textSecondary),
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryAccent.withOpacity(0.2),
                  ),
                  child: const Icon(Icons.mic, color: AppTheme.primaryAccent, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
                  onPressed: _analyzeSymptoms,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'Analyze',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF053543),
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: showResult ? _insightCard() : const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.statusWarning),
              color: const Color(0x25202012),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppTheme.statusWarning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Disclaimer: This is not a medical diagnosis.\nPlease consult a healthcare professional.',
                    style: GoogleFonts.poppins(
                      color: AppTheme.statusWarning,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineScanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 100),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppTheme.medicalSurface,
                border: Border.all(color: const Color(0x2246D2C6)),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.camera_alt, size: 70, color: AppTheme.primaryAccent),
                    const SizedBox(height: 8),
                    Text(
                      'Point camera at medicine',
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppTheme.medicalSurface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI Insight (Not a diagnosis)',
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Possible Conditions',
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _condRow('1. Viral Fever', 'High Match', const Color(0xFFD95B57)),
          const SizedBox(height: 8),
          _condRow('2. Common Cold', 'Medium Match', const Color(0xFFE3A845)),
          const SizedBox(height: 8),
          _condRow('3. Dehydration', 'Low Match', const Color(0xFF4ABA78)),
          const SizedBox(height: 12),
          Text(
            'Recommendation',
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Rest, stay hydrated and monitor your symptoms. Consult a doctor if it persists.',
            style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _condRow(String condition, String badge, Color color) {
    return Row(
      children: [
        Expanded(
          child: Text(
            condition,
            style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontSize: 13),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badge,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _analyzeSymptoms() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      showResult = true;
    });
  }
}
