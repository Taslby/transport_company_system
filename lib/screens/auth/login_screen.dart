import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';

enum _AuthMode { signIn, createAccount }

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.onLogin, super.key});

  final ValueChanged<AppUser> onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _authService = const AuthService();
  final _fullNameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _AuthMode _authMode = _AuthMode.signIn;
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _companyNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
    });

    final response = switch (_authMode) {
      _AuthMode.signIn => await _authService.login(
        email: _emailController.text,
        password: _passwordController.text,
      ),
      _AuthMode.createAccount => await _authService.createAccount(
        fullName: _fullNameController.text,
        companyName: _companyNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      ),
    };

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });

    switch (response.result) {
      case AuthResult.success:
        if (_authMode == _AuthMode.signIn) {
          widget.onLogin(response.user!);
          return;
        }

        _passwordController.clear();
        setState(() {
          _authMode = _AuthMode.signIn;
        });
        _showMessage('Account created. You can now sign in.');
      case AuthResult.invalidCredentials:
        _showMessage('Email or password is incorrect.');
      case AuthResult.emailAlreadyExists:
        _showMessage('An account already exists with this email.');
      case AuthResult.invalidInput:
        _showMessage('Please complete every field before creating an account.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/login_background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xC90A1324),
                  Color(0x990F2D57),
                  Color(0xD9071021),
                ],
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
            child: const SizedBox.expand(),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 860;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 56 : 22,
                    vertical: isWide ? 44 : 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (isWide ? 88 : 48),
                    ),
                    child: Center(
                      child: Flex(
                        direction: isWide ? Axis.horizontal : Axis.vertical,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (isWide) const Expanded(child: _WelcomePanel()),
                          if (isWide) const SizedBox(width: 56),
                          _LoginCard(
                            authMode: _authMode,
                            fullNameController: _fullNameController,
                            companyNameController: _companyNameController,
                            emailController: _emailController,
                            passwordController: _passwordController,
                            isSubmitting: _isSubmitting,
                            rememberMe: _rememberMe,
                            obscurePassword: _obscurePassword,
                            onSubmit: _submit,
                            onModeChanged: (mode) {
                              setState(() {
                                _authMode = mode;
                              });
                            },
                            onRememberChanged: (value) {
                              setState(() {
                                _rememberMe = value;
                              });
                            },
                            onTogglePassword: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BrandMark(),
          SizedBox(height: 28),
          Text(
            'Transport Company',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w700,
              height: 1.05,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Management System',
            style: TextStyle(
              color: Color(0xDDEAF2FF),
              fontSize: 22,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 26),
          Text(
            'Manage customers, routes, drivers and operations from one secure dashboard.',
            style: TextStyle(
              color: Color(0xBFEAF2FF),
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.authMode,
    required this.fullNameController,
    required this.companyNameController,
    required this.emailController,
    required this.passwordController,
    required this.isSubmitting,
    required this.rememberMe,
    required this.obscurePassword,
    required this.onSubmit,
    required this.onModeChanged,
    required this.onRememberChanged,
    required this.onTogglePassword,
  });

  final _AuthMode authMode;
  final TextEditingController fullNameController;
  final TextEditingController companyNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isSubmitting;
  final bool rememberMe;
  final bool obscurePassword;
  final VoidCallback onSubmit;
  final ValueChanged<_AuthMode> onModeChanged;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onTogglePassword;

  @override
  Widget build(BuildContext context) {
    final isCreatingAccount = authMode == _AuthMode.createAccount;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 34,
              offset: const Offset(0, 22),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _MobileHeader(),
            const SizedBox(height: 30),
            Text(
              isCreatingAccount ? 'Create account' : 'Sign in',
              style: TextStyle(
                color: const Color(0xFF111827),
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCreatingAccount
                  ? 'Set up your secure company access in a few details.'
                  : 'Access your transport operations dashboard.',
              style: TextStyle(
                color: const Color(0xFF6B7280),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            _AuthModeSwitch(authMode: authMode, onChanged: onModeChanged),
            const SizedBox(height: 24),
            if (isCreatingAccount) ...[
              _LoginTextField(
                controller: fullNameController,
                label: 'Full name',
                hintText: 'Alex Martin',
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              _LoginTextField(
                controller: companyNameController,
                label: 'Company name',
                hintText: 'Transport Express',
                icon: Icons.business_outlined,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
            ],
            _LoginTextField(
              controller: emailController,
              label: 'Email address',
              hintText: 'name@company.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            _LoginTextField(
              controller: passwordController,
              label: 'Password',
              hintText: 'Enter your password',
              icon: Icons.lock_outline,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                tooltip: obscurePassword ? 'Show password' : 'Hide password',
                onPressed: onTogglePassword,
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (isCreatingAccount)
              const _TermsNotice()
            else
              Row(
                children: [
                  SizedBox(
                    height: 22,
                    width: 22,
                    child: Checkbox(
                      value: rememberMe,
                      activeColor: const Color(0xFF1D4ED8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (value) {
                        onRememberChanged(value ?? false);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Remember me',
                      style: TextStyle(color: Color(0xFF374151), fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF1D4ED8),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : onSubmit,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isSubmitting
                          ? 'Please wait...'
                          : isCreatingAccount
                          ? 'Create account'
                          : 'Login',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (isSubmitting)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      Icon(
                        isCreatingAccount
                            ? Icons.person_add_alt_1_outlined
                            : Icons.arrow_forward,
                        size: 19,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: TextButton(
                onPressed: () {
                  onModeChanged(
                    isCreatingAccount
                        ? _AuthMode.signIn
                        : _AuthMode.createAccount,
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1D4ED8),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(
                  isCreatingAccount
                      ? 'Already have an account? Sign in'
                      : 'New here? Create an account',
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Row(
              children: [
                Expanded(child: Divider(color: Color(0xFFE5E7EB))),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Secure company access',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                  ),
                ),
                Expanded(child: Divider(color: Color(0xFFE5E7EB))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthModeSwitch extends StatelessWidget {
  const _AuthModeSwitch({required this.authMode, required this.onChanged});

  final _AuthMode authMode;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AuthModeButton(
              label: 'Sign in',
              icon: Icons.login,
              selected: authMode == _AuthMode.signIn,
              onPressed: () => onChanged(_AuthMode.signIn),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _AuthModeButton(
              label: 'Create account',
              icon: Icons.person_add_alt_1_outlined,
              selected: authMode == _AuthMode.createAccount,
              onPressed: () => onChanged(_AuthMode.createAccount),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthModeButton extends StatelessWidget {
  const _AuthModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onPressed,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF6B7280),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? const Color(0xFF111827)
                        : const Color(0xFF6B7280),
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsNotice extends StatelessWidget {
  const _TermsNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: Color(0xFF1D4ED8),
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your account request will be reviewed by an administrator before full access is enabled.',
              style: TextStyle(
                color: Color(0xFF1E3A8A),
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (MediaQuery.sizeOf(context).width >= 860) {
          return const SizedBox.shrink();
        }

        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BrandMark(),
            SizedBox(height: 18),
            Text(
              'Transport Company',
              style: TextStyle(
                color: Color(0xFF111827),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Management System',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
          ],
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final isOnDark = MediaQuery.sizeOf(context).width >= 860;
    final foreground = isOnDark ? Colors.white : const Color(0xFF1D4ED8);
    final background = isOnDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFFEFF6FF);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Icon(
            Icons.local_shipping_outlined,
            color: foreground,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'TCS',
          style: TextStyle(
            color: foreground,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      style: const TextStyle(color: Color(0xFF111827), fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: const Color(0xFF6B7280), size: 21),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
        ),
        labelStyle: const TextStyle(color: Color(0xFF4B5563)),
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
      ),
    );
  }
}
