import 'dart:async';
import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:jeev_pulse/providers/health_provider.dart';
import 'package:jeev_pulse/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Random _random = Random();
  final ValueNotifier<double> _pulseScale = ValueNotifier<double>(1.0);
  final ValueNotifier<bool> _blinkDot = ValueNotifier<bool>(true);
  final ValueNotifier<List<FlSpot>> _graphPoints = ValueNotifier<List<FlSpot>>(<FlSpot>[]);
  final ValueNotifier<List<String>> _graphLabels = ValueNotifier<List<String>>(<String>[]);

  Timer? _pulseTimer;
  Timer? _blinkTimer;
  Timer? _graphTimer;

  bool _isLoaded = false;
  int _graphX = 0;

  @override
  void initState() {
    super.initState();
    _seedGraph();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _isLoaded = true;
        });
      }
    });

    _pulseTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _pulseScale.value = _pulseScale.value == 1.0 ? 1.05 : 1.0;
    });

    _blinkTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      _blinkDot.value = !_blinkDot.value;
    });

    _graphTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) {
        return;
      }
      _appendGraphPoint();
    });
  }

  void _seedGraph() {
    final nowHour = DateTime.now().hour;
    final points = <FlSpot>[];
    final labels = <String>[];

    for (var i = 0; i < 12; i++) {
      final x = i * 2;
      final hourLabel = (nowHour - (22 - x)).clamp(0, 23);
      points.add(FlSpot(x.toDouble(), (76 + _random.nextInt(16)).toDouble()));
      labels.add(hourLabel.toString().padLeft(2, '0'));
      _graphX = x;
    }

    _graphPoints.value = points;
    _graphLabels.value = labels;
  }

  void _appendGraphPoint() {
    final provider = context.read<HealthProvider>();
    final targetHeartRate = (provider.heartRate ?? 78).clamp(65, 130).toDouble();

    final nextPoints = List<FlSpot>.from(_graphPoints.value);
    final nextLabels = List<String>.from(_graphLabels.value);

    _graphX = (_graphX + 2) % 24;
    nextPoints.add(FlSpot(_graphX.toDouble(), targetHeartRate));
    nextLabels.add(_graphX.toString().padLeft(2, '0'));

    if (nextPoints.length > 12) {
      nextPoints.removeAt(0);
    }
    if (nextLabels.length > 12) {
      nextLabels.removeAt(0);
    }

    _graphPoints.value = _normalizeGraphX(nextPoints);
    _graphLabels.value = nextLabels;
  }

  List<FlSpot> _normalizeGraphX(List<FlSpot> source) {
    final normalized = <FlSpot>[];
    for (var i = 0; i < source.length; i++) {
      final x = (i * (24 / max(1, source.length - 1))).clamp(0, 24);
      normalized.add(FlSpot(x.toDouble(), source[i].y));
    }
    return normalized;
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _blinkTimer?.cancel();
    _graphTimer?.cancel();
    _pulseScale.dispose();
    _blinkDot.dispose();
    _graphPoints.dispose();
    _graphLabels.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthProvider>();
    final heartRate = provider.heartRate ?? provider.currentVitals.heartRate;
    final spo2 = provider.spo2 ?? provider.currentVitals.spo2;
    final bp = provider.liveBloodPressure ?? provider.currentVitals.bloodPressure;
    final bpParts = bp.split('/');
    final systolic = int.tryParse(bpParts.first) ?? 120;
    final diastolic = int.tryParse(bpParts.length > 1 ? bpParts[1] : '80') ?? 80;

    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF032A35), Color(0xFF0A4E60)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _animatedEntrance(_header(), 0),
                const SizedBox(height: 10),
                _animatedEntrance(_statusCard(provider), 1),
                const SizedBox(height: 12),
                _animatedEntrance(_heartRateCard(heartRate), 2),
                const SizedBox(height: 12),
                _animatedEntrance(_graphCard(heartRate), 3),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _animatedEntrance(_spo2Card(spo2), 4)),
                    const SizedBox(width: 10),
                    Expanded(child: _animatedEntrance(_bpCard(systolic, diastolic), 5)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _animatedEntrance(Widget child, int order) {
    final duration = Duration(milliseconds: 420 + (order * 90));
    return AnimatedOpacity(
      opacity: _isLoaded ? 1 : 0,
      duration: duration,
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _isLoaded ? Offset.zero : const Offset(0, 0.06),
        duration: duration,
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        const Icon(Icons.menu, color: AppTheme.textPrimary),
        const Spacer(),
        Text(
          'JATAYU',
          style: GoogleFonts.poppins(
            color: AppTheme.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        const Icon(Icons.notifications_none, color: AppTheme.textPrimary),
      ],
    );
  }

  Widget _statusCard(HealthProvider provider) {
    final statusText = provider.isUsingSimulatedStream
        ? 'Connected - Data Sync Limited'
        : (provider.hasLiveBleData ? 'Live Monitoring Active' : 'Waiting for data stream');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x2243D2C5)),
        boxShadow: const [AppTheme.softShadow],
      ),
      child: Row(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: _blinkDot,
            builder: (context, visible, _) {
              return AnimatedOpacity(
                opacity: visible ? 1 : 0.25,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: provider.isUsingSimulatedStream ? AppTheme.primaryAccent : AppTheme.statusStable,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (provider.isUsingSimulatedStream ? AppTheme.primaryAccent : AppTheme.statusStable)
                            .withValues(alpha: 0.45),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              statusText,
              style: GoogleFonts.poppins(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          if (provider.isUsingSimulatedStream)
            Text(
              'Live Stream (Simulated)',
              style: GoogleFonts.poppins(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }

  Widget _heartRateCard(int heartRate) {
    return GestureDetector(
      onTap: () => _openFullScreenGraph(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.medicalSurface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [AppTheme.softShadow],
          border: Border.all(color: const Color(0x2243D2C5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Heart Rate',
              style: GoogleFonts.poppins(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: ValueListenableBuilder<double>(
                valueListenable: _pulseScale,
                builder: (context, scale, _) {
                  return AnimatedScale(
                    scale: scale,
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeInOut,
                    child: SizedBox(
                      width: 190,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: (heartRate / 140).clamp(0.0, 1.0),
                            strokeWidth: 10,
                            backgroundColor: const Color(0x1E43D2C5),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryAccent),
                          ),
                          Container(
                            width: 138,
                            height: 138,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF0A495C), Color(0xFF0E6278)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryAccent.withValues(alpha: 0.28),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.favorite, color: Color(0xFFFF6660), size: 34),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 320),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(scale: animation, child: child),
                                    );
                                  },
                                  child: Text(
                                    '$heartRate',
                                    key: ValueKey<int>(heartRate),
                                    style: GoogleFonts.poppins(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 42,
                                      height: 1,
                                    ),
                                  ),
                                ),
                                Text(
                                  'BPM',
                                  style: GoogleFonts.poppins(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _graphCard(int currentHeartRate) {
    return ValueListenableBuilder<List<FlSpot>>(
      valueListenable: _graphPoints,
      builder: (context, points, _) {
        return ValueListenableBuilder<List<String>>(
          valueListenable: _graphLabels,
          builder: (context, labels, __) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                color: AppTheme.medicalSurface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [AppTheme.softShadow],
                border: Border.all(color: const Color(0x2243D2C5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "TODAY'S OVERVIEW",
                        style: GoogleFonts.poppins(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: Text(
                          '$currentHeartRate BPM',
                          key: ValueKey<int>(currentHeartRate),
                          style: GoogleFonts.poppins(
                            color: AppTheme.primaryAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 170,
                    child: LineChart(
                      LineChartData(
                        minY: 60,
                        maxY: 130,
                        minX: 0,
                        maxX: 24,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 10,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: Color(0x2241D2C6),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineTouchData: LineTouchData(enabled: true),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 20,
                              getTitlesWidget: (value, _) => Text(
                                value.toInt().toString(),
                                style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 10),
                              ),
                            ),
                          ),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 6,
                              getTitlesWidget: (value, _) {
                                if (value == 0 || value == 6 || value == 12 || value == 18 || value == 24) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      value.toInt().toString().padLeft(2, '0'),
                                      style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 10),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: points,
                            isCurved: true,
                            barWidth: 3,
                            color: AppTheme.primaryAccent,
                            dotData: FlDotData(
                              show: true,
                              checkToShowDot: (spot, barData) => spot == points.last,
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppTheme.primaryAccent.withValues(alpha: 0.32),
                                  AppTheme.primaryAccent.withValues(alpha: 0.03),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _spo2Card(int spo2) {
    final spo2Color = spo2 >= 95 ? AppTheme.statusStable : Colors.orangeAccent;

    return GestureDetector(
      onTap: () => _showSpo2TrendPopup(spo2),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.medicalSurface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [AppTheme.softShadow],
          border: Border.all(color: const Color(0x2243D2C5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SpO₂',
              style: GoogleFonts.poppins(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 110,
                    height: 110,
                    child: CircularProgressIndicator(
                      value: (spo2 / 100).clamp(0.0, 1.0),
                      strokeWidth: 8,
                      backgroundColor: const Color(0x1E43D2C5),
                      valueColor: AlwaysStoppedAnimation<Color>(spo2Color),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      );
                    },
                    child: Text(
                      '$spo2%',
                      key: ValueKey<int>(spo2),
                      style: GoogleFonts.poppins(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bpCard(int systolic, int diastolic) {
    final sysRatio = (systolic / 160).clamp(0.0, 1.0);
    final diaRatio = (diastolic / 120).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.medicalSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppTheme.softShadow],
        border: Border.all(color: const Color(0x2243D2C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Blood Pressure',
            style: GoogleFonts.poppins(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          _bpBar('SYS', systolic, sysRatio, const Color(0xFF23D7C8)),
          const SizedBox(height: 8),
          _bpBar('DIA', diastolic, diaRatio, const Color(0xFF53B9FF)),
        ],
      ),
    );
  }

  Widget _bpBar(String label, int value, double ratio, Color barColor) {
    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: ratio,
              backgroundColor: const Color(0x1E43D2C5),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            );
          },
          child: Text(
            '$value',
            key: ValueKey<int>(value),
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _openFullScreenGraph() {
    final points = List<FlSpot>.from(_graphPoints.value);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppTheme.medicalBg,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Heart Rate Graph',
              style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.medicalSurface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [AppTheme.softShadow],
              ),
              padding: const EdgeInsets.all(14),
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: 24,
                  minY: 60,
                  maxY: 130,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true, drawVerticalLine: false),
                  titlesData: const FlTitlesData(
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: points,
                      isCurved: true,
                      barWidth: 4,
                      color: AppTheme.primaryAccent,
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryAccent.withValues(alpha: 0.3),
                            AppTheme.primaryAccent.withValues(alpha: 0.04),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSpo2TrendPopup(int currentSpo2) {
    final trend = List<int>.generate(
      6,
      (index) => (currentSpo2 + _random.nextInt(3) - 1).clamp(93, 100),
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.medicalSurface,
          title: Text(
            'SpO₂ Trend',
            style: GoogleFonts.poppins(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
          ),
          content: SizedBox(
            width: 260,
            height: 120,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 5,
                minY: 90,
                maxY: 100,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < trend.length; i++) FlSpot(i.toDouble(), trend[i].toDouble()),
                    ],
                    isCurved: true,
                    barWidth: 3,
                    color: AppTheme.statusStable,
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
