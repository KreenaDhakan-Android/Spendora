
import 'package:flutter/material.dart';
import 'auth_widgets.dart';
import '../dashboard_screen/dashboard_screen.dart';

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

    setState(() => isLoading = true);

    // Temporary signup process
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    final String userName = nameController.text.trim();

    setState(() => isLoading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(
          userName: userName,
        ),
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
            onTap: () {},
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
