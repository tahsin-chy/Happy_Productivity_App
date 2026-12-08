
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool rememberMe = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Prototype navigation only.
    // Real authentication will be connected later.
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = media.size.height;

    final smallPhone = width < 380 || height < 680;
    final wideScreen = width >= 700;

    final horizontalPadding = wideScreen
        ? 24.0
        : smallPhone
        ? 14.0
        : 20.0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: smallPhone ? 12 : 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                  constraints.maxHeight - (smallPhone ? 24 : 40),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1050),
                    child: wideScreen
                        ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: _buildWelcomePanel()),
                        const SizedBox(width: 36),
                        Expanded(child: _buildLoginCard()),
                      ],
                    )
                        : _buildLoginCard(compact: smallPhone),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomePanel() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD6DF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 36,
              color: Color(0xFFFF6F91),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Happy\nProductivity',
            style: TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.w800,
              height: 1.05,
              color: Color(0xFF3D3440),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'A gentle productivity space made for your brain.',
            style: TextStyle(
              fontSize: 18,
              height: 1.5,
              color: Color(0xFF756B73),
            ),
          ),
          const SizedBox(height: 30),
          _feature(
            Icons.favorite_rounded,
            'Build routines without pressure',
          ),
          _feature(
            Icons.timer_rounded,
            'Focus on one small step at a time',
          ),
          _feature(
            Icons.sentiment_satisfied_alt_rounded,
            'Track your mood and progress',
          ),
        ],
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEF2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              size: 21,
              color: const Color(0xFFFF6F91),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF5F565E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard({bool compact = false}) {
    final cardPadding = compact ? 18.0 : 26.0;
    final fieldGap = compact ? 12.0 : 18.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 22 : 28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: compact ? 18 : 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: compact ? 38 : 42,
                  height: compact ? 38 : 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C2CFF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: compact ? 19 : 22,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Happy Productivity',
                    style: TextStyle(
                      fontSize: compact ? 17 : 19,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF182033),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 22 : 30),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: compact ? 6 : 7,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1FF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: compact ? 11 : 13,
                    color: const Color(0xFFFF00C8),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'WELCOME BACK',
                    style: TextStyle(
                      fontSize: compact ? 10 : 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.65,
                      color: const Color(0xFFFF00C8),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 14 : 18),
            Text(
              'Ready for a happy\nday?',
              style: TextStyle(
                fontSize: compact ? 30 : 38,
                height: 1.05,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
                color: const Color(0xFF11182B),
              ),
            ),
            SizedBox(height: compact ? 8 : 12),
            const Text(
              'Sign in and pick up right where you left off.',
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Color(0xFF71809A),
              ),
            ),
            SizedBox(height: compact ? 20 : 26),

            // EMAIL
            const Text(
              'Email',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF514850),
              ),
            ),
            const SizedBox(height: 5),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                hint: 'you@example.com',
                icon: Icons.mail_outline_rounded,
                compact: compact,
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter your email';
                }

                final emailPattern =
                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                if (!emailPattern.hasMatch(email)) {
                  return 'Please enter a valid email';
                }

                return null;
              },
            ),
            SizedBox(height: fieldGap),

            // PASSWORD
            const Text(
              'Password',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF514850),
              ),
            ),
            const SizedBox(height: 5),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => login(),
              decoration: _inputDecoration(
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                compact: compact,
              ).copyWith(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: compact ? 19 : 22,
                    color: const Color(0xFF9B9098),
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }

                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }

                return null;
              },
            ),
            SizedBox(height: compact ? 4 : 10),

            // REMEMBER ME AND FORGOT PASSWORD
            Row(
              children: [
                SizedBox(
                  width: compact ? 34 : 40,
                  height: compact ? 34 : 40,
                  child: Checkbox(
                    value: rememberMe,
                    activeColor: const Color(0xFFFF6F91),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    onChanged: (value) {
                      setState(() {
                        rememberMe = value ?? false;
                      });
                    },
                  ),
                ),
                Flexible(
                  child: Text(
                    'Remember me',
                    style: TextStyle(
                      fontSize: compact ? 11 : 14,
                      color: const Color(0xFF70666E),
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    _showMessage(
                      'Password recovery will be connected during '
                          'the authentication phase.',
                    );
                  },
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(
                      fontSize: compact ? 11 : 14,
                      color: const Color(0xFFFF6488),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 13 : 16),

            // LOGIN BUTTON
            SizedBox(
              width: double.infinity,
              height: compact ? 45 : 54,
              child: ElevatedButton(
                onPressed: login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7F9C),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Log In',
                  style: TextStyle(
                    fontSize: compact ? 13 : 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 6 : 10),

            // OR DIVIDER
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey.shade300)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'or',
                    style: TextStyle(
                      fontSize: compact ? 11 : 14,
                      color: const Color(0xFF958A92),
                    ),
                  ),
                ),
                Expanded(child: Divider(color: Colors.grey.shade300)),
              ],
            ),
            SizedBox(height: compact ? 6 : 10),

            // GOOGLE BUTTON
            SizedBox(
              width: double.infinity,
              height: compact ? 44 : 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showMessage(
                    'Google authentication will be connected '
                        'with Firebase later.',
                  );
                },
                icon: Icon(
                  Icons.g_mobiledata_rounded,
                  size: compact ? 22 : 28,
                ),
                label: Text(
                  'Continue with Google',
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF514850),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 14 : 22),

            // SIGN UP
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      fontSize: compact ? 11 : 14,
                      color: const Color(0xFF817780),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _showMessage(
                        'Registration and OTP verification '
                            'will be connected during the authentication phase.',
                      );
                    },
                    child: Text(
                      'Sign up',
                      style: TextStyle(
                        fontSize: compact ? 11 : 14,
                        color: const Color(0xFFFF6488),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    required bool compact,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: compact ? 11 : 14,
        color: const Color(0xFF958A92),
      ),
      prefixIcon: Icon(
        icon,
        size: compact ? 18 : 22,
        color: const Color(0xFF9B9098),
      ),
      filled: true,
      fillColor: const Color(0xFFFFFAFC),
      isDense: compact,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: compact ? 11 : 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        borderSide: const BorderSide(
          color: Color(0xFFFF8FA8),
          width: 1.5,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
