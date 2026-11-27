
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_widgets.dart';
import '../dashboard_screen/dashboard_screen.dart';
import '../../services/google_auth_service.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onSwitchToLogin;

  const SignUpScreen({
    super.key,
    required this.onSwitchToLogin,
  });

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    FocusScope.of(context).unfocus();

    final String userName = nameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();
    final String confirmPassword = confirmController.text.trim();

    if (userName.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage('Please fill in all fields.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must contain at least 6 characters.');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Passwords do not match.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.updateDisplayName(userName);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            userName: userName,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'An account already exists with this email.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Please choose a stronger password.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Something went wrong. Please try again.';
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

      if (!mounted) return;

      final user = userCredential.user;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            userName: user?.displayName ?? 'User',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Google sign-in failed.');
    } catch (e,stackTrace) {
      debugPrint('GOOGLE SIGN-IN ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      _showMessage('Google Sign-In Error: $e');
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthField(
            controller: nameController,
            hint: 'Full Name',
            icon: Icons.person_outline_rounded,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
          ),

          const SizedBox(height: 10),

          AuthField(
            controller: emailController,
            hint: 'Email Address',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),

          const SizedBox(height: 10),

          AuthField(
            controller: passwordController,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscure: !isPasswordVisible,
            onToggleObscure: () {
              setState(() {
                isPasswordVisible = !isPasswordVisible;
              });
            },
            textInputAction: TextInputAction.next,
          ),

          const SizedBox(height: 10),

          AuthField(
            controller: confirmController,
            hint: 'Confirm Password',
            icon: Icons.lock_reset_rounded,
            obscure: !isConfirmVisible,
            onToggleObscure: () {
              setState(() {
                isConfirmVisible = !isConfirmVisible;
              });
            },
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signUp(),
          ),

          const SizedBox(height: 16),

          AuthPrimaryButton(
            label: 'Create Account',
            isLoading: isLoading,
            onTap: _signUp,
          ),

          const SizedBox(height: 12),

          const AuthDivider(),

          const SizedBox(height: 12),

          AuthGoogleButton(
            onTap: _signInWithGoogle,
          ),

          const SizedBox(height: 12),

          AuthSwitchLink(
            question: 'Already have an account?',
            action: 'Login',
            onTap: widget.onSwitchToLogin,
          ),
        ],
      ),
    );
  }
}
