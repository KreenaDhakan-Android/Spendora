import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:spendora/screens/dashboard_screen/dashboard_screen.dart';

import '../../utils/app_colors.dart';
import '../../services/google_auth_service.dart';
import 'auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onSwitchToSignUp;

  const LoginScreen({super.key, required this.onSwitchToSignUp});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);

    try {
      final UserCredential userCredential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (!mounted) return;

      final user = userCredential.user;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardScreen(
            userName: user?.displayName ?? 'User',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
          message = 'Incorrect password. Please try again.';
          break;
        case 'invalid-credential':
          message = 'Invalid email or password.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }

      _showMessage(message);
    } catch (e) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => isLoading = true);

    try {
      final userCredential =
      await GoogleAuthService.signInWithGoogle();

      // CHANGED: block Google accounts that were never registered via Sign Up.
      final isNewUser =
          userCredential.additionalUserInfo?.isNewUser ?? false;

      if (isNewUser) {
        try {
          await userCredential.user?.delete();
        } catch (_) {
          // Ignore; we sign out below either way.
        }
        await GoogleAuthService.signOut();

        if (!mounted) return;
        _showMessage('No account found. Please sign up first.');
        return;
      }

      if (!mounted) return;

      final user = userCredential.user;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardScreen(
            userName: user?.displayName ?? 'User',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Google sign-in failed.');
    } catch (e) {
      debugPrint('GOOGLE SIGN-IN ERROR: $e');
      _showMessage('Google sign-in failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.darkPurple,
            ),
          ),
          const SizedBox(height: 12),

          AuthField(
            controller: emailController,
            hint: 'Email Address',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) {
              final value = v?.trim() ?? '';
              if (value.isEmpty) return 'Please enter your email';

              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(value);

              return ok ? null : 'Enter a valid email address';
            },
          ),
          const SizedBox(height: 10),

          AuthField(
            controller: passwordController,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscure: !isPasswordVisible,
            onToggleObscure: () =>
                setState(() => isPasswordVisible = !isPasswordVisible),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _login(),
            validator: (v) => (v == null || v.isEmpty)
                ? 'Please enter your password'
                : null,
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              // CHANGED: send a password reset email instead of opening Dashboard.
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty) {
                  _showMessage(
                      'Enter your email first, then tap Forgot Password.');
                  return;
                }
                try {
                  await FirebaseAuth.instance
                      .sendPasswordResetEmail(email: email);
                  _showMessage('Password reset email sent.');
                } on FirebaseAuthException catch (e) {
                  _showMessage(e.message ?? 'Could not send reset email.');
                }
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepPurple,
                ),
              ),
            ),
          ),

          AuthPrimaryButton(
            label: 'Login',
            isLoading: isLoading,
            onTap: _login,
          ),
          const SizedBox(height: 12),

          const AuthDivider(),
          const SizedBox(height: 12),

          AuthGoogleButton(
            onTap: _signInWithGoogle,
          ),
          const SizedBox(height: 12),

          AuthSwitchLink(
            question: "Don't have an account?",
            action: 'Sign Up',
            onTap: widget.onSwitchToSignUp,
          ),
        ],
      ),
    );
  }
}