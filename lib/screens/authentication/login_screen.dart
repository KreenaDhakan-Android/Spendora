
import 'package:flutter/material.dart';
import 'package:spendora/screens/dashboard_screen/dashboard_screen.dart';
import '../../utils/app_colors.dart';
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

    setState(() => isLoading = true);

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() => isLoading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardScreen(),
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardScreen(),
                  ),
                );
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

          AuthGoogleButton(onTap: () {}),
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
