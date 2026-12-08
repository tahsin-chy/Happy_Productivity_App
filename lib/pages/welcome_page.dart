
import 'package:flutter/material.dart';
import 'login_page.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const Color primaryColor = Color(0xFFFF7F9C);
  static const Color darkColor = Color(0xFF3D3440);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 700;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: isWide
                  ? Row(
                children: [
                  Expanded(child: _buildIllustration()),
                  const SizedBox(width: 40),
                  Expanded(child: _buildContent(context)),
                ],
              )
                  : Column(
                children: [
                  _buildIllustration(),
                  const SizedBox(height: 25),
                  _buildContent(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return Container(
      constraints: const BoxConstraints(minHeight: 280),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEAF0),
        borderRadius: BorderRadius.circular(35),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(35),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 75,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Your little steps\nmatter every day.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              height: 1.3,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Happy Productivity',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: darkColor,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'A gentle productivity space made for your brain. '
              'Build routines, focus on small tasks and understand '
              'your daily progress without unnecessary pressure.',
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Color(0xFF756B73),
          ),
        ),
        const SizedBox(height: 24),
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
        _feature(
          Icons.groups_rounded,
          'Share experiences with a community',
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Get Started',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Small steps. Gentle progress. Happier days.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF958A92),
            ),
          ),
        ),
      ],
    );
  }

  Widget _feature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
              color: primaryColor,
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
}
