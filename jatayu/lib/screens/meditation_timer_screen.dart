import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class MeditationSoundOption {
  const MeditationSoundOption({
    required this.label,
    required this.asset,
  });

  final String label;
  final String asset;
}

const List<MeditationSoundOption> _soundOptions = [
  MeditationSoundOption(label: 'Flute', asset: 'sounds/flute_meditation'),
  MeditationSoundOption(label: 'Veena', asset: 'sounds/veena_meditation'),
  MeditationSoundOption(label: 'Om Chanting', asset: 'sounds/om_chanting'),
  MeditationSoundOption(label: 'Nature Sounds', asset: 'sounds/nature_souds'),
  MeditationSoundOption(label: 'Raga Bhairava', asset: 'sounds/raga_bhairava'),
];

class MeditationTimerScreen extends StatefulWidget {
  final String title;
  final int duration;
  final String raga;

  const MeditationTimerScreen({
    Key? key,
    required this.title,
    required this.duration,
    required this.raga,
  }) : super(key: key);

  @override
  State<MeditationTimerScreen> createState() => _MeditationTimerScreenState();
}

class _MeditationTimerScreenState extends State<MeditationTimerScreen>
    with TickerProviderStateMixin {
  late AnimationController _breatheController;
  late AnimationController _countdownController;
  late final AudioPlayer _audioPlayer;
  int _remainingSeconds = 0;
  bool _isPlaying = false;
  bool _isPaused = false;
  int _selectedSoundIndex = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.duration * 60;

    // Breathing animation
    _breatheController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    _countdownController = AnimationController(
      duration: Duration(seconds: widget.duration * 60),
      vsync: this,
    );

    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    final loweredRaga = widget.raga.toLowerCase();
    if (loweredRaga.contains('veena')) {
      _selectedSoundIndex = 1;
    } else if (loweredRaga.contains('om')) {
      _selectedSoundIndex = 2;
    } else if (loweredRaga.contains('nature')) {
      _selectedSoundIndex = 3;
    } else if (loweredRaga.contains('bhairava')) {
      _selectedSoundIndex = 4;
    }
  }

  String _audioAssetPath() {
    return '${_soundOptions[_selectedSoundIndex].asset}.mpeg';
  }

  String _legacyAudioFallbackPath() {
    return '${_soundOptions[_selectedSoundIndex].asset}.mp3';
  }

  Future<void> _playSelectedSound() async {
    try {
      await _audioPlayer.play(AssetSource(_audioAssetPath()));
    } catch (_) {
      await _audioPlayer.play(AssetSource(_legacyAudioFallbackPath()));
    }
  }

  Future<void> _selectSound(int index) async {
    if (_selectedSoundIndex == index) {
      return;
    }

    setState(() {
      _selectedSoundIndex = index;
    });

    if (_isPlaying) {
      await _playSelectedSound();
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      _countdownController.stop();
      _breatheController.stop();
      setState(() {
        _isPlaying = false;
        _isPaused = true;
      });
      return;
    }

    if (_isPaused) {
      await _audioPlayer.resume();
    } else {
      await _playSelectedSound();
    }

    _countdownController.forward();
    _breatheController.repeat(reverse: true);
    _startCountdown();
    setState(() {
      _isPlaying = true;
      _isPaused = false;
    });
  }

  Future<void> _stopSession() async {
    await _audioPlayer.stop();
    _countdownController.stop();
    _countdownController.reset();
    _breatheController.stop();
    _breatheController.reset();
    setState(() {
      _isPlaying = false;
      _isPaused = false;
      _remainingSeconds = widget.duration * 60;
    });
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_isPlaying && mounted) {
        setState(() => _remainingSeconds--);
        if (_remainingSeconds > 0) {
          _startCountdown();
        } else {
          _onMeditationComplete();
        }
      }
    });
  }

  void _onMeditationComplete() {
    _isPlaying = false;
    _isPaused = false;
    _audioPlayer.stop();
    _breatheController.stop();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.wellnessCard,
        title: Text(
          '✨ Great Job!',
          style: TextStyle(color: AppTheme.wellnessText),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You completed ${widget.duration} minutes of meditation!',
              style: TextStyle(color: AppTheme.wellnessText),
            ),
            const SizedBox(height: 10),
            Text(
              'Keep up the consistent practice for better results.',
              style: TextStyle(
                color: AppTheme.wellnessText.withOpacity(0.7),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Done',
              style: TextStyle(color: AppTheme.wellnessGold),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _breatheController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_isPlaying) {
          return await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Exit Meditation?'),
                  content: const Text(
                      'Your meditation session is in progress. Are you sure you want to exit?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Continue'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Exit'),
                    ),
                  ],
                ),
              ) ??
              false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: AppTheme.wellnessBg,
        appBar: AppBar(
          title: Text(
            widget.title,
            style: TextStyle(color: AppTheme.wellnessText),
          ),
          centerTitle: true,
          backgroundColor: AppTheme.wellnessBg,
          elevation: 0,
          iconTheme: IconThemeData(color: AppTheme.wellnessText),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // Breathing Circle Animation
              ScaleTransition(
                scale: Tween<double>(begin: 0.8, end: 1.0)
                    .animate(_breatheController),
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.wellnessGold.withOpacity(0.3),
                        AppTheme.wellnessGold.withOpacity(0.1),
                      ],
                    ),
                    border: Border.all(
                      color: AppTheme.wellnessGold,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _isPlaying ? 'Breathe' : 'Ready',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.wellnessText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Timer Display
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.wellnessCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.wellnessGold, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      _formatTime(_remainingSeconds),
                      style: GoogleFonts.poppins(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.wellnessText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Session Duration',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.wellnessText.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Info Cards
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.wellnessCard,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.music_note, color: AppTheme.wellnessGold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Raga',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppTheme.wellnessText.withOpacity(0.6),
                            ),
                          ),
                          Text(
                            widget.raga,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.wellnessText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isPlaying || _isPaused)
                      Text(
                        'Breathing Session Active',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppTheme.wellnessText.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.wellnessCard,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meditation Sound',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppTheme.wellnessText.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(_soundOptions.length, (index) {
                        final option = _soundOptions[index];
                        final isSelected = index == _selectedSoundIndex;
                        return ChoiceChip(
                          label: Text(option.label),
                          selected: isSelected,
                          selectedColor: AppTheme.wellnessGold.withOpacity(0.25),
                          labelStyle: GoogleFonts.poppins(
                            color: isSelected
                                ? AppTheme.wellnessText
                                : AppTheme.wellnessText.withOpacity(0.75),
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
              const SizedBox(height: 20),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.wellnessCard,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.wellnessGold, width: 2),
                    ),
                    child: IconButton(
                      icon: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.wellnessGold,
                        size: 28,
                      ),
                      iconSize: 48,
                      onPressed: _togglePlayPause,
                      tooltip: _isPlaying
                          ? 'Pause'
                          : (_isPaused ? 'Resume' : 'Start'),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.wellnessCard,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.wellnessText.withOpacity(0.3), width: 2),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.stop,
                        color: AppTheme.wellnessText.withOpacity(0.5),
                        size: 24,
                      ),
                      onPressed: _stopSession,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _isPlaying
                    ? 'Pause'
                    : (_isPaused ? 'Resume' : 'Start'),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.wellnessText.withOpacity(0.75),
                ),
              ),
              const SizedBox(height: 40),

              // Progress Bar
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppTheme.wellnessCard,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  widthFactor:
                      1 - (_remainingSeconds / (widget.duration * 60)),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.wellnessGold,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Affirmation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.wellnessCard.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.wellnessGold.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  '"Peace comes from within. Do not seek it without." - Buddha',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppTheme.wellnessText.withOpacity(0.8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
