import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:jeev_pulse/theme/app_theme.dart';

class _BreathingSoundOption {
  const _BreathingSoundOption({required this.label, required this.asset});

  final String label;
  final String asset;
}

const List<_BreathingSoundOption> _breathingSoundOptions = [
  _BreathingSoundOption(label: 'Flute', asset: 'sounds/flute_meditation'),
  _BreathingSoundOption(label: 'Veena', asset: 'sounds/veena_meditation'),
  _BreathingSoundOption(label: 'Om Chanting', asset: 'sounds/om_chanting'),
  _BreathingSoundOption(label: 'Nature Sounds', asset: 'sounds/nature_souds'),
  _BreathingSoundOption(label: 'Raga Bhairava', asset: 'sounds/raga_bhairava'),
];

class BreathingSessionScreen extends StatefulWidget {
  const BreathingSessionScreen({super.key});

  @override
  State<BreathingSessionScreen> createState() => _BreathingSessionScreenState();
}

class _BreathingSessionScreenState extends State<BreathingSessionScreen>
    with SingleTickerProviderStateMixin {
  static const int _initialSeconds = 120;

  late final AnimationController _cycleController;
  late final AudioPlayer _audioPlayer;
  Timer? _countdownTimer;

  int _remainingSeconds = _initialSeconds;
  bool _isRunning = false;
  bool _isAudioPaused = false;
  int _selectedSoundIndex = 0;
  String _guideText = 'Inhale...';

  @override
  void initState() {
    super.initState();
    _cycleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(_updateGuideText);

    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _cycleController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  String _audioAssetPath() {
    return '${_breathingSoundOptions[_selectedSoundIndex].asset}.mpeg';
  }

  String _legacyAudioFallbackPath() {
    return '${_breathingSoundOptions[_selectedSoundIndex].asset}.mp3';
  }

  Future<void> _playSelectedSound() async {
    try {
      await _audioPlayer.play(AssetSource(_audioAssetPath()));
    } catch (_) {
      await _audioPlayer.play(AssetSource(_legacyAudioFallbackPath()));
    }
  }

  void _updateGuideText() {
    if (!mounted) {
      return;
    }
    final progress = _cycleController.value;
    final nextGuideText = progress < 0.4
        ? 'Inhale...'
        : progress < 0.6
            ? 'Hold...'
            : 'Exhale...';
    if (nextGuideText != _guideText) {
      setState(() {
        _guideText = nextGuideText;
      });
    }
  }

  Future<void> _startSession() async {
    if (_isRunning) {
      return;
    }
    HapticFeedback.mediumImpact();

    if (_isAudioPaused) {
      await _audioPlayer.resume();
    } else {
      await _playSelectedSound();
    }

    setState(() {
      _isRunning = true;
      _isAudioPaused = false;
    });
    _cycleController.repeat();
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isRunning) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
        });
        _cycleController.stop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Breathing session complete')),
        );
        return;
      }
      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  Future<void> _pauseSession() async {
    if (!_isRunning) {
      return;
    }
    HapticFeedback.lightImpact();
    await _audioPlayer.pause();
    setState(() {
      _isRunning = false;
      _isAudioPaused = true;
    });
    _cycleController.stop();
    _countdownTimer?.cancel();
  }

  Future<void> _resetSession() async {
    HapticFeedback.selectionClick();
    _countdownTimer?.cancel();
    await _audioPlayer.stop();
    _cycleController.reset();
    setState(() {
      _remainingSeconds = _initialSeconds;
      _isRunning = false;
      _isAudioPaused = false;
      _guideText = 'Inhale...';
    });
  }

  Future<void> _selectSound(int index) async {
    if (_selectedSoundIndex == index) {
      return;
    }

    setState(() {
      _selectedSoundIndex = index;
    });

    if (_isRunning) {
      await _playSelectedSound();
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final breatheScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.86, end: 1.0).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 4,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.86).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 4,
      ),
    ]).animate(_cycleController);

    return Scaffold(
      backgroundColor: AppTheme.medicalBg,
      appBar: AppBar(
        title: Text(
          'Breathing Exercise',
          style: GoogleFonts.poppins(color: AppTheme.textPrimary),
        ),
        backgroundColor: AppTheme.medicalBg,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B5B60), Color(0xFF073E3B), Color(0xFF032A2A)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _guideText,
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Follow the rhythm: 4s inhale, 2s hold, 4s exhale',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary.withOpacity(0.78),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 34),
                  AnimatedBuilder(
                    animation: _cycleController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: breatheScale.value,
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFF53E0C6).withOpacity(0.32),
                                const Color(0xFF1A8A6B).withOpacity(0.10),
                                const Color(0xFF082A25).withOpacity(0.04),
                              ],
                            ),
                            border: Border.all(color: const Color(0xFF6FF0D1).withOpacity(0.85), width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF69E9C8).withOpacity(0.35),
                                blurRadius: 34,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.08),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.26),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  _guideText,
                                  style: GoogleFonts.poppins(
                                    color: AppTheme.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 34),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.10)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _formatTime(_remainingSeconds),
                          style: GoogleFonts.poppins(
                            color: AppTheme.textPrimary,
                            fontSize: 56,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Session remaining',
                          style: GoogleFonts.poppins(
                            color: AppTheme.textPrimary.withOpacity(0.72),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _controlButton(
                        label: _isRunning ? 'Pause' : 'Start',
                        icon: _isRunning ? Icons.pause : Icons.play_arrow,
                        onTap: _isRunning ? _pauseSession : _startSession,
                        fill: true,
                      ),
                      const SizedBox(width: 12),
                      _controlButton(
                        label: 'Reset',
                        icon: Icons.refresh,
                        onTap: _resetSession,
                        fill: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.water_drop_outlined, color: Color(0xFF72F0D0)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Soft glow and guided pacing help you settle into a steady breathing cycle.',
                            style: GoogleFonts.poppins(
                              color: AppTheme.textPrimary.withOpacity(0.84),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Breathing Sound',
                          style: GoogleFonts.poppins(
                            color: AppTheme.textPrimary.withOpacity(0.82),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(_breathingSoundOptions.length, (index) {
                            final option = _breathingSoundOptions[index];
                            return ChoiceChip(
                              label: Text(option.label),
                              selected: index == _selectedSoundIndex,
                              selectedColor: const Color(0xFF74F0D1).withOpacity(0.3),
                              labelStyle: GoogleFonts.poppins(
                                color: AppTheme.textPrimary,
                                fontSize: 12,
                              ),
                              onSelected: (_) {
                                _selectSound(index);
                              },
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _controlButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool fill,
  }) {
    return Material(
      color: fill ? const Color(0xFF74F0D1) : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: fill ? Colors.transparent : const Color(0xFF74F0D1).withOpacity(0.6),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fill ? const Color(0xFF043633) : const Color(0xFF74F0D1)),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: fill ? const Color(0xFF043633) : const Color(0xFF74F0D1),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
