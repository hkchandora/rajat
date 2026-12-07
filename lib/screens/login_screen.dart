import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../utils/layout.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.isTest = false});

  final bool isTest;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _keepMeSignedIn = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (widget.isTest) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter both email and password.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeShell()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          if (e.code == 'user-not-found' ||
              e.code == 'invalid-credential' ||
              e.code == 'wrong-password') {
            _errorMessage =
                'Invalid user credentials. User does not exist or password is wrong.';
          } else if (e.code == 'invalid-email') {
            _errorMessage = 'Invalid email address format.';
          } else if (e.code == 'user-disabled') {
            _errorMessage = 'This user account has been disabled.';
          } else {
            _errorMessage = e.message ?? 'Invalid user.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Invalid user credentials.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);

    if (wide) {
      return Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Row(
          children: [
            // Left Mint Green Panel
            Expanded(
              flex: 1,
              child: Container(
                color: AppColors.primaryTeal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p48,
                  vertical: AppSizes.p40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Left Header
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.r10),
                          child: Image.asset(
                            'assets/logo.png',
                            width: AppSizes.logoSizeDesktop,
                            height: AppSizes.logoSizeDesktop,
                            fit: BoxFit.cover,
                          ),
                        ),
                        gapW12,
                        const Text(
                          'Front desk',
                          style: TextStyle(
                            color: AppColors.textDarkPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Center Content with Key Cards graphic and Brand Title
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _KeyCardsGraphic(),
                          gapH48,
                          const Text(
                            'Hotel Rajat',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textDarkPrimary,
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          gapH12,
                          const SizedBox(
                            width: 320,
                            child: Text(
                              'Every room, every guest, every booking in one place.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textDarkSecondary,
                                fontSize: 17,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),
                  ],
                ),
              ),
            ),

            // Right Dark Sign In Panel
            Expanded(
              flex: 1,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p48,
                    vertical: AppSizes.p40,
                  ),
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
                    child: _buildFormContent(),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile Layout
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p24,
              vertical: AppSizes.p32,
            ),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
              child: Column(
                children: [
                  // Header logo
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.r20),
                    child: Image.asset(
                      'assets/logo.png',
                      width: AppSizes.logoSizeMobile,
                      height: AppSizes.logoSizeMobile,
                      fit: BoxFit.cover,
                    ),
                  ),
                  gapH16,
                  const Text(
                    'Hotel Rajat',
                    style: TextStyle(
                      color: AppColors.textPrimaryLight,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  gapH4,
                  const Text(
                    'Front desk',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 15,
                    ),
                  ),
                  gapH40,

                  _buildFormContent(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Welcome back',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        gapH8,
        const Text(
          'Sign in with your email and password to manage bookings.',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 14.5,
            height: 1.4,
          ),
        ),
        gapH24,

        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF3B2220),
              borderRadius: BorderRadius.circular(AppSizes.r10),
              border: Border.all(color: const Color(0xFFEC7B6F)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline,
                    color: Color(0xFFEC7B6F), size: 20),
                gapW10,
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFEC7B6F),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          gapH20,
        ],

        // Email Label
        const Text(
          'Email Address',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        gapH8,
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: AppColors.textPrimaryLight),
          decoration: _inputDecoration(
            hintText: 'Enter your email address',
            prefixIcon: Icons.email_outlined,
          ),
        ),
        gapH20,

        // Password Label
        const Text(
          'Password',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        gapH8,
        TextField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          style: const TextStyle(color: AppColors.textPrimaryLight),
          decoration: _inputDecoration(
            hintText: 'Enter your password',
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.textMuted,
                size: AppSizes.iconSize,
              ),
              onPressed: () {
                setState(() => _isPasswordVisible = !_isPasswordVisible);
              },
            ),
          ),
        ),
        gapH20,

        // Keep me signed in checkbox
        Row(
          children: [
            SizedBox(
              width: AppSizes.p22,
              height: AppSizes.p22,
              child: Checkbox(
                value: _keepMeSignedIn,
                onChanged: (val) {
                  setState(() => _keepMeSignedIn = val ?? true);
                },
                activeColor: AppColors.primaryTeal,
                checkColor: Colors.white,
                side: const BorderSide(
                  color: AppColors.checkboxBorder,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.r4),
                ),
              ),
            ),
            gapW10,
            GestureDetector(
              onTap: () {
                setState(() => _keepMeSignedIn = !_keepMeSignedIn);
              },
              child: const Text(
                'Keep me signed in',
                style: TextStyle(
                  color: AppColors.textSecondaryLight,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        gapH28,

        // Sign in button
        SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight,
          child: FilledButton(
            onPressed: _isLoading ? null : _signIn,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: AppColors.darkBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.r10),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.darkBackground,
                    ),
                  )
                : const Text(
                    'Sign in',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    String? hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
      prefixIcon: Icon(
        prefixIcon,
        color: AppColors.textMuted,
        size: AppSizes.iconSize,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.darkSurface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.inputContentPaddingH,
        vertical: AppSizes.inputContentPaddingV,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.r10),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.r10),
        borderSide: const BorderSide(color: AppColors.primaryTeal, width: 1.5),
      ),
    );
  }
}

/// Custom key cards illustration matching the design screenshot
class _KeyCardsGraphic extends StatelessWidget {
  const _KeyCardsGraphic();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.maxKeyCardsHeight,
      width: AppSizes.maxKeyCardsWidth,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left card: 101
          Positioned(
            left: 10,
            child: Transform.rotate(
              angle: -0.16,
              child: const _KeyCard(roomNumber: '101'),
            ),
          ),
          // Center card: 204
          Positioned(
            left: 90,
            child: Transform.rotate(
              angle: -0.04,
              child: const _KeyCard(roomNumber: '204'),
            ),
          ),
          // Right card: 307
          Positioned(
            left: 170,
            child: Transform.rotate(
              angle: 0.14,
              child: const _KeyCard(roomNumber: '307'),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyCard extends StatelessWidget {
  const _KeyCard({required this.roomNumber});

  final String roomNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 104,
      padding: const EdgeInsets.all(AppSizes.p8),
      decoration: BoxDecoration(
        color: AppColors.keyCardFill,
        borderRadius: BorderRadius.circular(AppSizes.r14),
        border: Border.all(
          color: AppColors.keyCardBorder,
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          // Ring hole at top right
          Positioned(
            top: AppSizes.p2,
            right: AppSizes.p2,
            child: Container(
              width: AppSizes.p10,
              height: AppSizes.p10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.keyCardHole,
                  width: 1.5,
                ),
              ),
            ),
          ),
          // Room Number text
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSizes.p4, top: AppSizes.p12),
              child: Text(
                roomNumber,
                style: const TextStyle(
                  color: AppColors.textDarkPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
