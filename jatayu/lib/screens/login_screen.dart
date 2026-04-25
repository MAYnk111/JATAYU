import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeev_pulse/theme/app_theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.onSignUp,
    this.onGoogle,
  });

  final VoidCallback onLogin;
  final VoidCallback onSignUp;
  final VoidCallback? onGoogle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.expand(),
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.3),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _pillButton(
                      label: 'Login',
                      filled: true,
                      onTap: onLogin,
                    ),
                    const SizedBox(height: 12),
                    _pillButton(
                      label: 'Sign Up',
                      filled: false,
                      onTap: onSignUp,
                    ),
                    if (onGoogle != null) ...[
                      const SizedBox(height: 12),
                      _pillButton(
                        label: 'Continue with Google',
                        filled: false,
                        onTap: onGoogle!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillButton({
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: filled ? AppTheme.primaryAccent : Colors.transparent,
          side: BorderSide(
            color: filled ? Colors.transparent : AppTheme.primaryAccent,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: filled ? const Color(0xFF052A37) : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}
