import 'package:flutter/material.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

/// One screen that hosts both Login and Sign Up.
/// The header and card stay in place; only the form inside the card changes,
/// so switching tabs feels instant and smooth (no new-screen flash).
class AuthScreen extends StatefulWidget {
  final bool startOnLogin;
  const AuthScreen({super.key, this.startOnLogin = true});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool isLogin = widget.startOnLogin;

  void _setMode(bool login) {
    if (isLogin == login) return;
    FocusScope.of(context).unfocus();
    setState(() => isLogin = login);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthModeToggle(
            loginSelected: isLogin,
            onChanged: _setMode,
          ),
          const SizedBox(height: 14),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, if (current != null) current],
              ),
              child: isLogin
                  ? LoginScreen(
                key: const ValueKey('login'),
                onSwitchToSignUp: () => _setMode(false),
              )
                  : SignUpScreen(
                key: const ValueKey('signup'),
                onSwitchToLogin: () => _setMode(true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}