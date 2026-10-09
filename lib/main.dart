import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const HappyProductivityApp());
}

// ============================================================
// APP
// ============================================================

class HappyProductivityApp extends StatelessWidget {
  const HappyProductivityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Happy Productivity',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
        ),
        scaffoldBackgroundColor: const Color(0xFFFDFBFF),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

// ============================================================
// TASK MODEL
// ============================================================

class Task {
  Task({
    required this.name,
    required this.time,
    required this.duration,
    required this.priority,
    this.completed = false,
    this.resource,
  });

  String name;
  TimeOfDay time;
  int duration;
  String priority;
  bool completed;
  String? resource;
}

// ============================================================
// WELCOME SCREEN
// ============================================================

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    final bool smallPhone = width < 380 || height < 700;
    final bool tablet = width >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFF),
      body: SafeArea(
        child: Stack(
          children: [
            // --------------------------------------------------
            // BACKGROUND DECORATIONS
            // --------------------------------------------------

            Positioned(
              left: -90,
              top: -80,
              child: _softCircle(
                250,
                const Color(0xFFE2D5FF),
              ),
            ),

            Positioned(
              right: -90,
              top: height * 0.30,
              child: _softCircle(
                230,
                const Color(0xFFFFD9E9),
              ),
            ),

            Positioned(
              left: width * 0.15,
              bottom: -100,
              child: _softCircle(
                250,
                const Color(0xFFDDF6E8),
              ),
            ),

            // --------------------------------------------------
            // MAIN CONTENT
            // --------------------------------------------------

            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tablet
                      ? 40
                      : smallPhone
                      ? 16
                      : 21,
                  vertical: smallPhone ? 12 : 18,
                ),
                child: Column(
                  children: [
                    // ------------------------------------------------
                    // TOP LOGO
                    // ------------------------------------------------

                    Row(
                      children: [
                        Container(
                          width: smallPhone ? 36 : 40,
                          height: smallPhone ? 36 : 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C3AED),
                            borderRadius: BorderRadius.circular(11),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED)
                                    .withOpacity(0.22),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: smallPhone ? 19 : 21,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          'Happy Productivity',
                          style: TextStyle(
                            fontSize: smallPhone ? 13 : 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                            color: const Color(0xFF202238),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: smallPhone ? 28 : 40,
                    ),

                    // ------------------------------------------------
                    // HELLO BADGE
                    // ------------------------------------------------

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: smallPhone ? 12 : 14,
                        vertical: smallPhone ? 6 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F7),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 11,
                            color: Color(0xFFFF4F91),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'HELLO, LOVELY MIND',
                            style: TextStyle(
                              fontSize: smallPhone ? 8 : 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: const Color(0xFFFF4F91),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: smallPhone ? 20 : 25,
                    ),

                    // ------------------------------------------------
                    // MAIN HEADING
                    // ------------------------------------------------

                    Text(
                      'Make space for',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: tablet
                            ? 52
                            : smallPhone
                            ? 31
                            : 38,
                        height: 0.98,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.8,
                        color: const Color(0xFF202238),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Text(
                          'happy progress.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: tablet
                                ? 52
                                : smallPhone
                                ? 31
                                : 38,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.8,
                            color: const Color(0xFF7C3AED),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -7,
                          child: Container(
                            height: smallPhone ? 4 : 5,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC83D),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: smallPhone ? 23 : 28,
                    ),

                    // ------------------------------------------------
                    // DESCRIPTION
                    // ------------------------------------------------

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tablet ? 60 : 5,
                      ),
                      child: Text(
                        'A gentle productivity space made for ADHD brains.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: smallPhone ? 12 : 14,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF758095),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tablet ? 80 : 15,
                      ),
                      child: Text(
                        'Plan softly, focus your way, and celebrate every tiny win—without the pressure.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: smallPhone ? 8.5 : 10,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF9CA6B8),
                        ),
                      ),
                    ),

                    SizedBox(
                      height: smallPhone ? 22 : 30,
                    ),

                    // ------------------------------------------------
                    // LET'S BEGIN BUTTON
                    // ------------------------------------------------

                    SizedBox(
                      width: tablet ? 430 : double.infinity,
                      height: smallPhone ? 42 : 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C3AED),
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor:
                          const Color(0xFF7C3AED).withOpacity(0.28),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Let's begin gently",
                              style: TextStyle(
                                fontSize: smallPhone ? 11 : 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 23,
                              height: 23,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'One small step is still progress.',
                      style: TextStyle(
                        fontSize: smallPhone ? 7 : 8,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF9CA6B8),
                      ),
                    ),

                    SizedBox(
                      height: smallPhone ? 25 : 35,
                    ),

                    // ------------------------------------------------
                    // PRODUCTIVITY ILLUSTRATION
                    // ------------------------------------------------

                    SizedBox(
                      height: smallPhone
                          ? 245
                          : tablet
                          ? 390
                          : 310,
                      width: double.infinity,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: tablet ? 80 : 8,
                            top: 12,
                            child: Container(
                              width: smallPhone ? 58 : 75,
                              height: smallPhone ? 58 : 75,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFE38A),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),

                          Positioned(
                            right: tablet ? 60 : -10,
                            bottom: 25,
                            child: Container(
                              width: smallPhone ? 90 : 120,
                              height: smallPhone ? 90 : 120,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFD8EA),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),

                          Positioned(
                            left: tablet ? 80 : 18,
                            right: tablet ? 80 : 18,
                            top: 25,
                            child: Transform.rotate(
                              angle: -0.055,
                              child: Container(
                                padding: EdgeInsets.all(
                                  smallPhone ? 13 : 17,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF5D4596)
                                          .withOpacity(0.16),
                                      blurRadius: 25,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "TODAY'S GENTLE PLAN",
                                              style: TextStyle(
                                                fontSize:
                                                smallPhone ? 7 : 8,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1.1,
                                                color:
                                                const Color(0xFF9B6CFF),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Just three things',
                                              style: TextStyle(
                                                fontSize:
                                                smallPhone ? 14 : 17,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: -0.5,
                                                color:
                                                const Color(0xFF202238),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          width: smallPhone ? 30 : 38,
                                          height: smallPhone ? 30 : 38,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF3CB),
                                            borderRadius:
                                            BorderRadius.circular(11),
                                          ),
                                          child: Icon(
                                            Icons.wb_sunny_outlined,
                                            size: smallPhone ? 16 : 20,
                                            color:
                                            const Color(0xFFFFB700),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(
                                      height: smallPhone ? 13 : 17,
                                    ),

                                    _taskItem(
                                      text: 'Drink some water',
                                      background:
                                      const Color(0xFFE7FAF1),
                                      textColor:
                                      const Color(0xFF087A51),
                                      icon: Icons.check_rounded,
                                      iconBackground:
                                      const Color(0xFF20C98A),
                                      small: smallPhone,
                                    ),

                                    const SizedBox(height: 7),

                                    _taskItem(
                                      text: '10-minute focus',
                                      background:
                                      const Color(0xFFF0EDFF),
                                      textColor:
                                      const Color(0xFF6636C7),
                                      small: smallPhone,
                                    ),

                                    const SizedBox(height: 7),

                                    _taskItem(
                                      text: 'Do something kind',
                                      background:
                                      const Color(0xFFFFEEF5),
                                      textColor:
                                      const Color(0xFFE13B78),
                                      small: smallPhone,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Tiny win
                          Positioned(
                            right: tablet ? 65 : 5,
                            bottom: 10,
                            child: Transform.rotate(
                              angle: 0.08,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: smallPhone ? 12 : 16,
                                  vertical: smallPhone ? 9 : 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFC928),
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                      Colors.black.withOpacity(0.10),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TINY WIN!',
                                      style: TextStyle(
                                        fontSize: smallPhone ? 7 : 8,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                        color:
                                        const Color(0xFF5B4A00),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'You showed up',
                                      style: TextStyle(
                                        fontSize: smallPhone ? 13 : 16,
                                        fontWeight: FontWeight.w900,
                                        color:
                                        const Color(0xFF29263D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Pink sparkle
                          Positioned(
                            right: tablet ? 55 : 15,
                            top: 0,
                            child: Container(
                              width: smallPhone ? 29 : 34,
                              height: smallPhone ? 29 : 34,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF5FA2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                size: smallPhone ? 14 : 17,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ------------------------------------------------
                    // PAGE INDICATOR
                    // ------------------------------------------------

                    Row(
                      children: [
                        Container(
                          width: 20,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C3AED),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD9CCF8),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Made for wonderfully busy brains',
                          style: TextStyle(
                            fontSize: smallPhone ? 7 : 8,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFA0A8B7),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _softCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _taskItem({
    required String text,
    required Color background,
    required Color textColor,
    IconData? icon,
    Color? iconBackground,
    required bool small,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: small ? 9 : 11,
        vertical: small ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (icon != null)
            Container(
              width: small ? 18 : 21,
              height: small ? 18 : 21,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: small ? 11 : 13,
                color: Colors.white,
              ),
            )
          else
            Container(
              width: small ? 18 : 21,
              height: small ? 18 : 21,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: textColor.withOpacity(0.35),
                  width: 1.5,
                ),
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: small ? 9 : 11,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// LOGIN SCREEN
// ============================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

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

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const MainShell(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = media.size.height;

    final bool smallPhone =
        width < 380 || height < 680;

    final bool wideScreen = width >= 700;

    final double horizontalPadding = wideScreen
        ? 24
        : smallPhone
        ? 14
        : 20;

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
                  minHeight: constraints.maxHeight -
                      (smallPhone ? 24 : 40),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1050,
                    ),
                    child: wideScreen
                        ? Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _buildWelcomePanel(),
                        ),
                        const SizedBox(width: 36),
                        Expanded(
                          child: _buildLoginCard(),
                        ),
                      ],
                    )
                        : _buildLoginCard(
                      compact: smallPhone,
                    ),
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
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD6DF),
              borderRadius:
              BorderRadius.circular(22),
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

  Widget _feature(
      IconData icon,
      String text,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 15,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEF2),
              borderRadius:
              BorderRadius.circular(13),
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

  Widget _buildLoginCard({
    bool compact = false,
  }) {
    final double cardPadding =
    compact ? 18 : 26;

    final double fieldGap =
    compact ? 12 : 18;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          compact ? 22 : 28,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: compact ? 18 : 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // BRAND
            Row(
              children: [
                Container(
                  width: compact ? 38 : 42,
                  height: compact ? 38 : 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C2CFF),
                    borderRadius:
                    BorderRadius.circular(13),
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
                      fontSize:
                      compact ? 17 : 19,
                      fontWeight: FontWeight.w800,
                      color:
                      const Color(0xFF182033),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(
              height: compact ? 22 : 30,
            ),

            // WELCOME BADGE
            Container(
              padding: EdgeInsets.symmetric(
                horizontal:
                compact ? 10 : 12,
                vertical:
                compact ? 6 : 7,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1FF),
                borderRadius:
                BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: compact ? 11 : 13,
                    color:
                    const Color(0xFFFF00C8),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'WELCOME BACK',
                    style: TextStyle(
                      fontSize:
                      compact ? 10 : 12,
                      fontWeight:
                      FontWeight.w800,
                      letterSpacing: 0.65,
                      color:
                      const Color(0xFFFF00C8),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              height: compact ? 14 : 18,
            ),

            // HEADING
            Text(
              'Ready for a happy\nday?',
              style: TextStyle(
                fontSize:
                compact ? 30 : 38,
                height: 1.05,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
                color:
                const Color(0xFF11182B),
              ),
            ),

            SizedBox(
              height: compact ? 8 : 12,
            ),

            const Text(
              'Sign in and pick up right where you left off.',
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Color(0xFF71809A),
              ),
            ),

            SizedBox(
              height: compact ? 20 : 26,
            ),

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
              keyboardType:
              TextInputType.emailAddress,
              textInputAction:
              TextInputAction.next,
              decoration:
              _inputDecoration(
                hint: 'you@example.com',
                icon:
                Icons.mail_outline_rounded,
                compact: compact,
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Please enter your email';
                }

                if (!value.contains('@')) {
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
              textInputAction:
              TextInputAction.done,
              onFieldSubmitted: (_) => login(),
              decoration:
              _inputDecoration(
                hint: 'Enter your password',
                icon:
                Icons.lock_outline_rounded,
                compact: compact,
              ).copyWith(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      obscurePassword =
                      !obscurePassword;
                    });
                  },
                  icon: Icon(
                    obscurePassword
                        ? Icons
                        .visibility_off_outlined
                        : Icons
                        .visibility_outlined,
                    size: compact ? 19 : 22,
                    color:
                    const Color(0xFF9B9098),
                  ),
                ),
              ),
              validator: (value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Please enter your password';
                }

                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }

                return null;
              },
            ),

            SizedBox(
              height: compact ? 4 : 10,
            ),

            // REMEMBER / FORGOT
            Row(
              children: [
                SizedBox(
                  width: compact ? 34 : 40,
                  height: compact ? 34 : 40,
                  child: Checkbox(
                    value: rememberMe,
                    activeColor:
                    const Color(0xFFFF6F91),
                    visualDensity:
                    VisualDensity.compact,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(5),
                    ),
                    onChanged: (value) {
                      setState(() {
                        rememberMe =
                            value ?? false;
                      });
                    },
                  ),
                ),
                Flexible(
                  child: Text(
                    'Remember me',
                    style: TextStyle(
                      fontSize:
                      compact ? 11 : 14,
                      color:
                      const Color(0xFF70666E),
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Forgot password will be connected in the authentication phase.',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(
                      fontSize:
                      compact ? 11 : 14,
                      color:
                      const Color(0xFFFF6488),
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(
              height: compact ? 13 : 16,
            ),

            // LOGIN
            SizedBox(
              width: double.infinity,
              height: compact ? 45 : 54,
              child: ElevatedButton(
                onPressed: login,
                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  const Color(0xFFFF7F9C),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Log In',
                  style: TextStyle(
                    fontSize:
                    compact ? 13 : 16,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
              ),
            ),

            SizedBox(
              height: compact ? 6 : 10,
            ),

            // OR
            Row(
              children: [
                Expanded(
                  child: Divider(
                    color:
                    Colors.grey.shade300,
                  ),
                ),
                Padding(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 10,
                  ),
                  child: Text(
                    'or',
                    style: TextStyle(
                      fontSize:
                      compact ? 11 : 14,
                      color:
                      const Color(0xFF958A92),
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color:
                    Colors.grey.shade300,
                  ),
                ),
              ],
            ),

            SizedBox(
              height: compact ? 6 : 10,
            ),

            // GOOGLE
            SizedBox(
              width: double.infinity,
              height: compact ? 44 : 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Google authentication will be connected with Firebase later.',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.g_mobiledata_rounded,
                  size: compact ? 22 : 28,
                ),
                label: Text(
                  'Continue with Google',
                  style: TextStyle(
                    fontSize:
                    compact ? 12 : 14,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
                style:
                OutlinedButton.styleFrom(
                  foregroundColor:
                  const Color(0xFF514850),
                  side: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            SizedBox(
              height: compact ? 14 : 22,
            ),

            // SIGN UP
            Center(
              child: Wrap(
                alignment:
                WrapAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      fontSize:
                      compact ? 11 : 14,
                      color:
                      const Color(0xFF817780),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Registration and OTP verification will be connected in the authentication phase.',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Sign up',
                      style: TextStyle(
                        fontSize:
                        compact ? 11 : 14,
                        color:
                        const Color(0xFFFF6488),
                        fontWeight:
                        FontWeight.w700,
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
      contentPadding:
      EdgeInsets.symmetric(
        horizontal: 12,
        vertical: compact ? 11 : 16,
      ),
      border: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          compact ? 12 : 16,
        ),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          compact ? 12 : 16,
        ),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          compact ? 12 : 16,
        ),
        borderSide:
        const BorderSide(
          color: Color(0xFFFF8FA8),
          width: 1.5,
        ),
      ),
    );
  }
}

// ============================================================
// MAIN SHELL
// ============================================================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() =>
      _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  final List<Task> tasks = [
    Task(
      name: 'Read book',
      time: const TimeOfDay(
        hour: 8,
        minute: 0,
      ),
      duration: 60,
      priority: 'High',
      resource:
      'https://example.com/book',
    ),
    Task(
      name: 'Journal',
      time: const TimeOfDay(
        hour: 21,
        minute: 0,
      ),
      duration: 30,
      priority: 'Medium',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        tasks: tasks,
        onToggle: _toggleTask,
      ),
      RoutinePage(
        tasks: tasks,
        onAdd: _addTask,
        onToggle: _toggleTask,
      ),
      const JournalPage(),
      const MoodPage(),
      const CommunityPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Happy Productivity',
          style:
          TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'AI Support',
            onPressed: () =>
                _showAiSupport(context),
            icon: const Icon(
              Icons.auto_awesome,
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () =>
                _showProfile(context),
            icon: const Icon(
              Icons.person_outline,
            ),
          ),
        ],
      ),
      body: pages[index],
      floatingActionButton:
      index == 1
          ? FloatingActionButton.extended(
        onPressed: _addTask,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Task',
        ),
      )
          : null,
      bottomNavigationBar:
      NavigationBar(
        selectedIndex: index,
        onDestinationSelected:
            (value) {
          setState(() {
            index = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.dashboard_outlined,
            ),
            selectedIcon: Icon(
              Icons.dashboard,
            ),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.schedule_outlined,
            ),
            selectedIcon: Icon(
              Icons.schedule,
            ),
            label: 'Routine',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.menu_book_outlined,
            ),
            selectedIcon: Icon(
              Icons.menu_book,
            ),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.mood_outlined,
            ),
            selectedIcon: Icon(
              Icons.mood,
            ),
            label: 'Mood',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.groups_outlined,
            ),
            selectedIcon: Icon(
              Icons.groups,
            ),
            label: 'Community',
          ),
        ],
      ),
    );
  }

  void _toggleTask(Task task) {
    setState(() {
      task.completed = !task.completed;
    });
  }

  Future<void> _addTask() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (_) =>
      const AddTaskDialog(),
    );

    if (task != null) {
      setState(() {
        tasks.add(task);
      });
    }
  }

  void _showAiSupport(
      BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
      const AiSupportSheet(),
    );
  }

  void _showProfile(
      BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Profile'),
        content: const Text(
          'Authentication, OTP, username verification and JWT will be connected in the backend phase.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DASHBOARD
// ============================================================

class DashboardPage
    extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.tasks,
    required this.onToggle,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onToggle;

  @override
  Widget build(BuildContext context) {
    final completed =
        tasks.where(
              (t) => t.completed,
        ).length;

    final progress = tasks.isEmpty
        ? 0.0
        : completed / tasks.length;

    return ListView(
      padding:
      const EdgeInsets.all(16),
      children: [
        const _GreetingCard(),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Tasks',
                value:
                '${tasks.length}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'Done',
                value:
                '$completed',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'Progress',
                value:
                '${(progress * 100).round()}%',
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        Card(
          child: Padding(
            padding:
            const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Today’s progress',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Today’s tasks',
          style: TextStyle(
            fontSize: 19,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        if (tasks.isEmpty)
          const EmptyState(
            icon:
            Icons.event_available,
            text:
            'No tasks yet. Add your first routine task.',
          )
        else
          ...tasks.map(
                (task) => TaskTile(
              task: task,
              onToggle:
                  () => onToggle(task),
            ),
          ),

        const SizedBox(height: 12),

        FilledButton.icon(
          onPressed: tasks.isEmpty
              ? null
              : () {
            final next =
            tasks
                .where(
                  (t) =>
              !t.completed,
            )
                .toList();

            if (next.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FocusPage(
                        task: next.first,
                      ),
                ),
              );
            }
          },
          icon: const Icon(
            Icons.play_arrow,
          ),
          label: const Text(
            'Start Next Task',
          ),
        ),
      ],
    );
  }
}

// ============================================================
// GREETING CARD
// ============================================================

class _GreetingCard
    extends StatelessWidget {
  const _GreetingCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding:
        const EdgeInsets.all(20),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              child: Icon(
                Icons.wb_sunny_outlined,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Small steps count.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Plan → Start → Focus → Complete → Reflect',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ROUTINE PAGE
// ============================================================

class RoutinePage
    extends StatelessWidget {
  const RoutinePage({
    super.key,
    required this.tasks,
    required this.onAdd,
    required this.onToggle,
  });

  final List<Task> tasks;
  final VoidCallback onAdd;
  final ValueChanged<Task> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
      const EdgeInsets.all(16),
      children: [
        const Text(
          'Routine & Tasks',
          style: TextStyle(
            fontSize: 24,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Create a simple daily plan.',
        ),

        const SizedBox(height: 18),

        ...tasks.map(
              (task) => TaskTile(
            task: task,
            onToggle:
                () => onToggle(task),
          ),
        ),

        if (tasks.isEmpty)
          const EmptyState(
            icon: Icons.schedule,
            text:
            'Your routine is empty.',
          ),

        const SizedBox(height: 70),
      ],
    );
  }
}

// ============================================================
// TASK TILE
// ============================================================

class TaskTile
    extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
  });

  final Task task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin:
      const EdgeInsets.only(
        bottom: 10,
      ),
      child: ListTile(
        leading: Checkbox(
          value: task.completed,
          onChanged: (_) =>
              onToggle(),
        ),
        title: Text(
          task.name,
          style: TextStyle(
            fontWeight:
            FontWeight.w600,
            decoration: task.completed
                ? TextDecoration
                .lineThrough
                : null,
          ),
        ),
        subtitle: Text(
          '${_formatTime(task.time)} • '
              '${task.duration} min • '
              '${task.priority}'
              '${task.resource == null ? '' : ' • Resource attached'}',
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.play_circle_outline,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    FocusPage(
                      task: task,
                    ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatTime(
      TimeOfDay time) {
    final hour =
    time.hourOfPeriod == 0
        ? 12
        : time.hourOfPeriod;

    final minute =
    time.minute
        .toString()
        .padLeft(2, '0');

    final suffix =
    time.period == DayPeriod.am
        ? 'AM'
        : 'PM';

    return '$hour:$minute $suffix';
  }
}

// ============================================================
// ADD TASK DIALOG
// ============================================================

class AddTaskDialog
    extends StatefulWidget {
  const AddTaskDialog({
    super.key,
  });

  @override
  State<AddTaskDialog>
  createState() =>
      _AddTaskDialogState();
}

class _AddTaskDialogState
    extends State<AddTaskDialog> {
  final nameController =
  TextEditingController();

  final durationController =
  TextEditingController(
    text: '30',
  );

  final resourceController =
  TextEditingController();

  TimeOfDay time =
  TimeOfDay.now();

  String priority = 'Medium';

  @override
  void dispose() {
    nameController.dispose();
    durationController.dispose();
    resourceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Add Task',
      ),
      content:
      SingleChildScrollView(
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            TextField(
              controller:
              nameController,
              decoration:
              const InputDecoration(
                labelText:
                'Task name',
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ListTile(
              contentPadding:
              EdgeInsets.zero,
              title: const Text(
                'Start time',
              ),
              subtitle: Text(
                time.format(context),
              ),
              trailing: const Icon(
                Icons.access_time,
              ),
              onTap: () async {
                final selected =
                await showTimePicker(
                  context: context,
                  initialTime: time,
                );

                if (selected !=
                    null) {
                  setState(() {
                    time = selected;
                  });
                }
              },
            ),

            TextField(
              controller:
              durationController,
              keyboardType:
              TextInputType.number,
              decoration:
              const InputDecoration(
                labelText:
                'Duration (minutes)',
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            DropdownButtonFormField<
                String>(
              value: priority,
              decoration:
              const InputDecoration(
                labelText:
                'Priority',
              ),
              items: [
                'Low',
                'Medium',
                'High',
              ]
                  .map(
                    (p) =>
                    DropdownMenuItem(
                      value: p,
                      child: Text(p),
                    ),
              )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  priority =
                      value ??
                          'Medium';
                });
              },
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
              resourceController,
              decoration:
              const InputDecoration(
                labelText:
                'Resource URL (optional)',
                hintText:
                'PDF / YouTube / website',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(context),
          child:
          const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name =
            nameController.text
                .trim();

            final duration =
                int.tryParse(
                  durationController
                      .text,
                ) ??
                    30;

            if (name.isEmpty ||
                duration <= 0) {
              return;
            }

            Navigator.pop(
              context,
              Task(
                name: name,
                time: time,
                duration: duration,
                priority: priority,
                resource:
                resourceController
                    .text
                    .trim()
                    .isEmpty
                    ? null
                    : resourceController
                    .text
                    .trim(),
              ),
            );
          },
          child:
          const Text('Save'),
        ),
      ],
    );
  }
}

// ============================================================
// FOCUS PAGE
// ============================================================

class FocusPage
    extends StatefulWidget {
  const FocusPage({
    super.key,
    required this.task,
  });

  final Task task;

  @override
  State<FocusPage>
  createState() =>
      _FocusPageState();
}

class _FocusPageState
    extends State<FocusPage> {
  late int remaining;

  bool running = false;

  Timer? timer;

  @override
  void initState() {
    super.initState();

    remaining =
        widget.task.duration * 60;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void toggleTimer() {
    if (running) {
      timer?.cancel();

      setState(() {
        running = false;
      });

      return;
    }

    setState(() {
      running = true;
    });

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) {
        if (remaining <= 0) {
          timer?.cancel();

          setState(() {
            running = false;
          });

          return;
        }

        setState(() {
          remaining--;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutes =
        remaining ~/ 60;

    final seconds =
        remaining % 60;

    return Scaffold(
      appBar: AppBar(
        title:
        const Text('Focus Mode'),
      ),
      body: Center(
        child: Padding(
          padding:
          const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.center_focus_strong,
                size: 64,
              ),

              const SizedBox(
                height: 20,
              ),

              Text(
                widget.task.name,
                textAlign:
                TextAlign.center,
                style:
                const TextStyle(
                  fontSize: 28,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              Text(
                '${minutes.toString().padLeft(2, '0')}:'
                    '${seconds.toString().padLeft(2, '0')}',
                style:
                const TextStyle(
                  fontSize: 56,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              if (widget.task.resource !=
                  null)
                Card(
                  child: ListTile(
                    leading:
                    const Icon(
                      Icons.link,
                    ),
                    title:
                    const Text(
                      'Attached resource',
                    ),
                    subtitle:
                    Text(
                      widget.task
                          .resource!,
                    ),
                  ),
                ),

              const SizedBox(
                height: 18,
              ),

              Wrap(
                spacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed:
                    toggleTimer,
                    icon: Icon(
                      running
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                    label: Text(
                      running
                          ? 'Pause'
                          : 'Start',
                    ),
                  ),

                  OutlinedButton(
                    onPressed: () {
                      timer?.cancel();

                      Navigator.pop(
                        context,
                      );
                    },
                    child:
                    const Text(
                      'Complete',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// JOURNAL
// ============================================================

class JournalPage
    extends StatefulWidget {
  const JournalPage({
    super.key,
  });

  @override
  State<JournalPage>
  createState() =>
      _JournalPageState();
}

class _JournalPageState
    extends State<JournalPage> {
  final controller =
  TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
      const EdgeInsets.all(16),
      children: [
        const Text(
          'Daily Journal',
          style: TextStyle(
            fontSize: 24,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 14,
        ),

        TextField(
          controller: controller,
          minLines: 10,
          maxLines: 16,
          decoration:
          const InputDecoration(
            hintText:
            'Write what happened today...',
            alignLabelWithHint:
            true,
          ),
        ),

        const SizedBox(
          height: 12,
        ),

        FilledButton.icon(
          onPressed: () {
            if (controller.text
                .trim()
                .isEmpty) {
              return;
            }

            ScaffoldMessenger.of(
                context)
                .showSnackBar(
              const SnackBar(
                content: Text(
                  'Journal saved locally for this demo.',
                ),
              ),
            );
          },
          icon:
          const Icon(Icons.save),
          label: const Text(
            'Save Journal',
          ),
        ),
      ],
    );
  }
}

// ============================================================
// MOOD
// ============================================================

class MoodPage
    extends StatefulWidget {
  const MoodPage({
    super.key,
  });

  @override
  State<MoodPage> createState() =>
      _MoodPageState();
}

class _MoodPageState
    extends State<MoodPage> {
  double mood = 5;
  double energy = 5;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
      const EdgeInsets.all(16),
      children: [
        const Text(
          'Mood & Energy',
          style: TextStyle(
            fontSize: 24,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 18,
        ),

        _SliderCard(
          title: 'Mood',
          icon: Icons.mood,
          value: mood,
          onChanged: (v) {
            setState(() {
              mood = v;
            });
          },
        ),

        const SizedBox(
          height: 12,
        ),

        _SliderCard(
          title: 'Energy',
          icon: Icons.bolt,
          value: energy,
          onChanged: (v) {
            setState(() {
              energy = v;
            });
          },
        ),

        const SizedBox(
          height: 12,
        ),

        Card(
          child: ListTile(
            leading:
            const Icon(Icons.insights),
            title:
            const Text('Today'),
            subtitle: Text(
              'Mood ${mood.round()}/10 • '
                  'Energy ${energy.round()}/10',
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SLIDER CARD
// ============================================================

class _SliderCard
    extends StatelessWidget {
  const _SliderCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final double value;
  final ValueChanged<double>
  onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding:
        const EdgeInsets.fromLTRB(
          16,
          14,
          16,
          10,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Text(
                    '$title: ${value.round()}/10',
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            Slider(
              value: value,
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// COMMUNITY
// ============================================================

class CommunityPage
    extends StatelessWidget {
  const CommunityPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
      const EdgeInsets.all(16),
      children: [
        const Text(
          'Anonymous Community',
          style: TextStyle(
            fontSize: 24,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'A simple, supportive space for routines, focus and experiences.',
        ),

        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: () =>
              _showPostDialog(context),
          icon: const Icon(
            Icons.add_comment,
          ),
          label: const Text(
            'Create Anonymous Post',
          ),
        ),

        const SizedBox(height: 16),

        const PostCard(
          category: 'Focus',
          text:
          'What helps you start a difficult task when motivation is low?',
        ),

        const PostCard(
          category: 'Routine',
          text:
          'I tried a 5-minute start today and it actually helped.',
        ),
      ],
    );
  }

  void _showPostDialog(
      BuildContext context) {
    final controller =
    TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Anonymous Post',
        ),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration:
          const InputDecoration(
            hintText:
            'Share something...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child:
            const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text(
              'Post',
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// POST CARD
// ============================================================

class PostCard
    extends StatefulWidget {
  const PostCard({
    super.key,
    required this.category,
    required this.text,
  });

  final String category;
  final String text;

  @override
  State<PostCard> createState() =>
      _PostCardState();
}

class _PostCardState
    extends State<PostCard> {
  bool liked = false;
  int likes = 12;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),
      child: Padding(
        padding:
        const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(
                '#${widget.category}',
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              widget.text,
              style:
              const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      liked = !liked;
                      likes +=
                      liked ? 1 : -1;
                    });
                  },
                  icon: Icon(
                    liked
                        ? Icons.favorite
                        : Icons
                        .favorite_border,
                  ),
                ),

                Text('$likes'),

                const Spacer(),

                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons
                        .comment_outlined,
                  ),
                  label: const Text(
                    'Comment',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// AI SUPPORT
// ============================================================

class AiSupportSheet
    extends StatelessWidget {
  const AiSupportSheet({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom:
        MediaQuery.of(context)
            .viewInsets
            .bottom +
            20,
      ),
      child: Column(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          const Icon(
            Icons.auto_awesome,
            size: 42,
          ),

          const SizedBox(
            height: 10,
          ),

          const Text(
            'AI Support',
            style: TextStyle(
              fontSize: 22,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          const Text(
            'This screen is ready for the LLM API integration. Later it will support routine suggestions, journal reflection and basic emotional support.',
            textAlign:
            TextAlign.center,
          ),

          const SizedBox(
            height: 16,
          ),

          FilledButton(
            onPressed: () =>
                Navigator.pop(context),
            child:
            const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class EmptyState
    extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding:
        const EdgeInsets.all(30),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              text,
              textAlign:
              TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// STAT CARD
// ============================================================

class StatCard
    extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding:
        const EdgeInsets.symmetric(
          vertical: 16,
        ),
        child: Column(
          children: [
            Text(
              value,
              style:
              const TextStyle(
                fontSize: 23,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 3,
            ),

            Text(title),
          ],
        ),
      ),
    );
  }
}