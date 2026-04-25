import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:jeev_pulse/firebase_options.dart';
import 'package:jeev_pulse/theme/app_theme.dart';
import 'package:jeev_pulse/providers/health_provider.dart';
import 'package:jeev_pulse/screens/home_screen.dart';
import 'package:jeev_pulse/screens/ai_health_screen.dart';
import 'package:jeev_pulse/screens/doctors_screen.dart';
import 'package:jeev_pulse/screens/wellness_screen.dart';
import 'package:jeev_pulse/screens/profile_screen.dart';
import 'package:jeev_pulse/screens/login_screen.dart';
import 'package:jeev_pulse/screens/device_selection_screen.dart';
import 'package:jeev_pulse/screens/cardiac_alert_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stackTrace) {
    // Safe initialization: report error without blocking the app.
    print('Firebase initialization failed: $error');
    print(stackTrace);
  }

  runApp(const JeevPulseApp());
}

class JeevPulseApp extends StatelessWidget {
  const JeevPulseApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthProvider()),
      ],
      child: MaterialApp(
        title: 'JATAYU',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.getMedicalTheme(),
        home: AuthGate(
          onLoginRoute: _buildLoginRoute,
          onMainRoute: _buildMainRoute,
        ),
      ),
    );
  }
}

Widget _buildLoginRoute(BuildContext navContext) {
  Future<void> navigateToMain() async {
    Navigator.of(navContext).push(
      MaterialPageRoute(
        builder: (_) => DeviceSelectionScreen(
          onContinue: () {
            Navigator.of(navContext).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => const MainNavigationScreen(),
              ),
              (route) => false,
            );
          },
        ),
      ),
    );
  }

  Future<void> showAuthDialog({required bool isSignUp}) async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: navContext,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isSignUp ? 'Sign Up' : 'Login',
            style: Theme.of(dialogContext).textTheme.titleLarge,
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value != null && value.contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) => value != null && value.length >= 6 ? null : 'Password must be 6+ chars',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: Text(isSignUp ? 'Create Account' : 'Login'),
            ),
          ],
        );
      },
    );
    if (result != true) {
      return;
    }

    final provider = navContext.read<HealthProvider>();
    final messenger = ScaffoldMessenger.of(navContext);
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    try {
      final credential = isSignUp
          ? await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: email,
              password: password,
            )
          : await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: email,
              password: password,
            );

      if (credential.user != null) {
        await provider.syncAuthenticatedUser(credential.user!);
        await navigateToMain();
      }
    } on FirebaseAuthException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(_mapAuthError(error.code)),
          backgroundColor: AppTheme.primaryAccent,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Authentication failed. Please try again.'),
          backgroundColor: AppTheme.primaryAccent,
        ),
      );
    }
  }

  return Builder(
    builder: (context) {
      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData && snapshot.data != null) {
            return const MainNavigationScreen();
          }

          return LoginScreen(
            onLogin: () {
              showAuthDialog(isSignUp: false);
            },
            onSignUp: () {
              showAuthDialog(isSignUp: true);
            },
            onGoogle: () async {
              final provider = navContext.read<HealthProvider>();
              final messenger = ScaffoldMessenger.of(navContext);
              final success = await provider.signInWithGoogle();
              if (success) {
                await navigateToMain();
              } else {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Google sign-in failed. Please try again.'),
                    backgroundColor: AppTheme.primaryAccent,
                  ),
                );
              }
            },
          );
        },
      );
    },
  );
}

Widget _buildMainRoute(BuildContext context) => const MainNavigationScreen();

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.onLoginRoute,
    required this.onMainRoute,
  });

  final Widget Function(BuildContext context) onLoginRoute;
  final Widget Function(BuildContext context) onMainRoute;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (navContext) {
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return onMainRoute(navContext);
            }

            return onLoginRoute(navContext);
          },
        );
      },
    );
  }
}

String _mapAuthError(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Invalid email address.';
    case 'email-already-in-use':
      return 'Account already exists. Please log in instead.';
    case 'weak-password':
      return 'Password is too weak. Use at least 6 characters.';
    case 'operation-not-allowed':
      return 'Email/password sign-in is disabled in Firebase console.';
    case 'user-disabled':
      return 'This user account has been disabled.';
    case 'wrong-password':
    case 'invalid-credential':
      return 'Wrong password. Please try again.';
    case 'user-not-found':
      return 'User not found. Please sign up first.';
    case 'network-request-failed':
      return 'Network error. Check your internet connection.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait and try again.';
    default:
      return 'Authentication failed ($code). Please try again.';
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final PageController _pageController;
  final List<Widget> _screens = [
    const DoctorsScreen(),
    const AIHealthScreen(),
    const HomeScreen(),
    const WellnessScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 2, keepPage: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final provider = context.read<HealthProvider>();
      provider.setCurrentIndex(2);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, healthProvider, _) {
        return WillPopScope(
          onWillPop: () async {
            if (healthProvider.currentIndex != 2) {
              await _pageController.animateToPage(
                2,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
              );
              healthProvider.setCurrentIndex(2);
              return false;
            }
            return true;
          },
          child: Stack(
            children: [
              Scaffold(
                backgroundColor: AppTheme.medicalBg,
                body: PageView(
                  controller: _pageController,
                  reverse: false,
                  onPageChanged: (index) {
                    healthProvider.setCurrentIndex(index);
                  },
                  children: _screens,
                ),
                floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
                floatingActionButton: const _SosFloatingActionButton(),
                bottomNavigationBar: BottomNavigationBar(
                  currentIndex: healthProvider.currentIndex,
                  onTap: (index) {
                    healthProvider.setCurrentIndex(index);
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  },
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.people),
                      label: 'Doctors',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.smart_toy),
                      label: 'AI Health',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.self_improvement),
                      label: 'Wellness',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
              // Cardiac Alert Overlay
              if (healthProvider.showCardiacAlert)
                CardiacAlertScreen(
                  onDismiss: () {
                    healthProvider.dismissCardiacAlert();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SosFloatingActionButton extends StatefulWidget {
  const _SosFloatingActionButton();

  @override
  State<_SosFloatingActionButton> createState() => _SosFloatingActionButtonState();
}

class _SosFloatingActionButtonState extends State<_SosFloatingActionButton> {
  double _sosProgress = 0.0;
  bool _isSosTriggered = false;
  Timer? _sosHoldTimer;

  @override
  void dispose() {
    _sosHoldTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 70),
      child: GestureDetector(
        onTap: () {
          if (_isSosTriggered) {
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hold for 2.5 seconds to activate SOS'),
              backgroundColor: AppTheme.primaryAccent,
            ),
          );
        },
        onLongPressStart: (_) => _startSosHold(context),
        onLongPressEnd: (_) => _cancelSosHold(),
        child: SizedBox(
          width: 92,
          height: 92,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_sosProgress > 0)
                SizedBox(
                  width: 92,
                  height: 92,
                  child: CircularProgressIndicator(
                    value: _sosProgress,
                    strokeWidth: 4.0 + (4.0 * _sosProgress),
                    color: _sosRingColor,
                    backgroundColor: _sosTrackColor,
                  ),
                ),
              if (_sosProgress > 0)
                AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 120),
                  child: IgnorePointer(
                    child: Text(
                      'Hold...',
                      style: GoogleFonts.poppins(
                        color: _sosTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              FloatingActionButton(
                heroTag: 'sos_fab',
                backgroundColor: _sosButtonColor,
                onPressed: null,
                child: const Icon(
                  Icons.sos,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startSosHold(BuildContext context) {
    if (_isSosTriggered) {
      return;
    }

    _sosHoldTimer?.cancel();
    setState(() {
      _sosProgress = 0.0;
    });

    const holdDuration = Duration(milliseconds: 2500);
    const tick = Duration(milliseconds: 50);
    final totalTicks = holdDuration.inMilliseconds / tick.inMilliseconds;
    int tickCount = 0;

    _sosHoldTimer = Timer.periodic(tick, (timer) {
      tickCount += 1;
      setState(() {
        _sosProgress = (tickCount / totalTicks).clamp(0.0, 1.0);
      });
      if (_sosProgress >= 1.0) {
        timer.cancel();
        _handleSosHoldComplete(context);
      }
    });
  }

  Color get _sosButtonColor {
    return Color.lerp(AppTheme.sosRed, const Color(0xFF650000), _sosProgress) ?? AppTheme.sosRed;
  }

  Color get _sosRingColor {
    return Color.lerp(AppTheme.sosRed, const Color(0xFF4B0000), _sosProgress) ?? AppTheme.sosRed;
  }

  Color get _sosTrackColor {
    return Color.lerp(AppTheme.sosRed.withValues(alpha: 48), const Color(0xFF2A0000).withValues(alpha: 77), _sosProgress) ?? AppTheme.sosRed.withValues(alpha: 48);
  }

  Color get _sosTextColor {
    return Color.lerp(const Color(0xFFFFD9D9), const Color(0xFFFFA3A3), _sosProgress) ?? const Color(0xFFFFD9D9);
  }

  void _cancelSosHold() {
    _sosHoldTimer?.cancel();
    if (_isSosTriggered) {
      return;
    }
    setState(() {
      _sosProgress = 0.0;
    });
  }

  Future<void> _handleSosHoldComplete(BuildContext context) async {
    if (_isSosTriggered) {
      return;
    }

    setState(() {
      _isSosTriggered = true;
      _sosProgress = 1;
    });

    try {
      final action = await showModalBottomSheet<_SosAction>(
        context: context,
        backgroundColor: AppTheme.medicalSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SOS Options',
                    style: GoogleFonts.poppins(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SosOptionTile(
                    icon: Icons.local_hospital,
                    title: 'Call Ambulance',
                    onTap: () => Navigator.of(sheetContext).pop(_SosAction.ambulance),
                  ),
                  const SizedBox(height: 10),
                  _SosOptionTile(
                    icon: Icons.map,
                    title: 'Find Nearby Hospitals',
                    onTap: () => Navigator.of(sheetContext).pop(_SosAction.hospitals),
                  ),
                  const SizedBox(height: 10),
                  _SosOptionTile(
                    icon: Icons.sms,
                    title: 'Send Emergency Message',
                    onTap: () => Navigator.of(sheetContext).pop(_SosAction.message),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (action == null) {
        return;
      }

      switch (action) {
        case _SosAction.ambulance:
          await _launchExternalUri(Uri.parse('tel:108'));
          break;
        case _SosAction.hospitals:
          await _launchExternalUri(
            Uri.parse('https://www.google.com/maps/search/?api=1&query=hospitals+near+me'),
          );
          break;
        case _SosAction.message:
          await context.read<HealthProvider>().triggerSOS(context);
          break;
      }
    } finally {
      if (!mounted) return;
      _sosHoldTimer?.cancel();
      setState(() {
        _isSosTriggered = false;
        _sosProgress = 0.0;
      });
    }
  }

  Future<void> _launchExternalUri(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not complete the selected SOS action.'),
          backgroundColor: AppTheme.primaryAccent,
        ),
      );
    }
  }

}

enum _SosAction {
  ambulance,
  hospitals,
  message,
}

class _SosOptionTile extends StatelessWidget {
  const _SosOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.medicalElevated,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.primaryAccent),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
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
