import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/bubble_background.dart';
import '../widgets/animated_button.dart';
import '../widgets/character_widget.dart';
import '../widgets/rounded_card.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        duration: const Duration(milliseconds: 300),
        child: const HomeScreen(),
      ),
    );
  }

  void _handleSkip() {
    Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        duration: const Duration(milliseconds: 300),
        child: const HomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BubbleBackground(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFA3D5FF),
                Color(0xFFE3F2FD),
                Colors.white,
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                // Skip button
                Positioned(
                  top: 16,
                  right: 16,
                  child: TextButton(
                    onPressed: _handleSkip,
                    child: Text(
                      'Skip →',
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideX(begin: 0.2, end: 0),

                // Main content
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        // Dolphin character
                        const CharacterWidget(
                          size: 140,
                          animationType: CharacterAnimationType.wave,
                        )
                            .animate()
                            .scale(delay: 200.ms, duration: 600.ms, curve: Curves.elasticOut)
                            .fadeIn(duration: 400.ms),

                        const SizedBox(height: 40),

                        // Title
                        Text(
                          'Sign in',
                          style: GoogleFonts.nunito(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1976D2),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 400.ms, duration: 400.ms)
                            .slideY(begin: -0.2, end: 0),

                        const SizedBox(height: 40),

                        // Login card
                        RoundedCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              // Username field
                              TextField(
                                controller: _usernameController,
                                decoration: InputDecoration(
                                  labelText: 'Username',
                                  labelStyle: GoogleFonts.nunito(),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[50],
                                ),
                              )
                                  .animate()
                                  .fadeIn(delay: 600.ms)
                                  .slideX(begin: -0.2, end: 0),

                              const SizedBox(height: 16),

                              // Password field with GO button
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _passwordController,
                                      obscureText: true,
                                      decoration: InputDecoration(
                                        labelText: 'Password',
                                        labelStyle: GoogleFonts.nunito(),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey[50],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  AnimatedButton(
                                    text: 'GO',
                                    backgroundColor: const Color(0xFF4A90E2),
                                    width: 80,
                                    height: 56,
                                    onTap: _handleLogin,
                                  ),
                                ],
                              )
                                  .animate()
                                  .fadeIn(delay: 700.ms)
                                  .slideX(begin: -0.2, end: 0),

                              const SizedBox(height: 24),

                              // OR separator
                              Row(
                                children: [
                                  Expanded(child: Divider(color: Colors.grey[300])),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      'OR',
                                      style: GoogleFonts.nunito(
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: Colors.grey[300])),
                                ],
                              )
                                  .animate()
                                  .fadeIn(delay: 800.ms),

                              const SizedBox(height: 24),

                              // Apple ID button
                              AnimatedButton(
                                text: 'Apple ID',
                                icon: Icons.apple,
                                backgroundColor: Colors.black,
                                width: double.infinity,
                                onTap: _handleLogin,
                              )
                                  .animate()
                                  .fadeIn(delay: 900.ms)
                                  .slideY(begin: 0.2, end: 0),

                              const SizedBox(height: 12),

                              // Google ID button
                              AnimatedButton(
                                text: 'Google ID',
                                icon: Icons.g_mobiledata,
                                backgroundColor: const Color(0xFF1976D2),
                                width: double.infinity,
                                onTap: _handleLogin,
                              )
                                  .animate()
                                  .fadeIn(delay: 1000.ms)
                                  .slideY(begin: 0.2, end: 0),
                            ],
                          ),
                        )
                            .animate()
                            .scale(delay: 500.ms, duration: 500.ms, curve: Curves.easeOut)
                            .fadeIn(delay: 500.ms, duration: 400.ms),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

