import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/bubble_background.dart';
import '../widgets/animated_button.dart';
import '../widgets/character_widget.dart';
import '../widgets/rounded_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Trigger bounce animation when screen loads
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFA3D5FF), Color(0xFFE3F2FD)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CharacterWidget(size: 60),
                  const SizedBox(height: 12),
                  Text(
                    'Menu',
                    style: GoogleFonts.nunito(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: Text('Home', style: GoogleFonts.nunito()),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text('Settings', style: GoogleFonts.nunito()),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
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
            child: Column(
              children: [
                // App bar with menu
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      ),
                      const Spacer(),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 300.ms),

                // Welcome message
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Welcome, Dora!',
                      style: GoogleFonts.nunito(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1976D2),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 400.ms)
                    .slideX(begin: -0.2, end: 0),

                const SizedBox(height: 24),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        // Achievement card
                        RoundedCard(
                          color: const Color(0xFFFFE59D),
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Congratulations!',
                                      style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF424242),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'You have been streak for 7 days',
                                      style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        color: const Color(0xFF424242),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 20),
                            ],
                          ),
                        )
                            .animate()
                            .scale(delay: 400.ms, duration: 500.ms, curve: Curves.easeOut)
                            .fadeIn(delay: 400.ms),

                        const SizedBox(height: 24),

                        // Main character card
                        RoundedCard(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const CharacterWidget(
                                size: 120,
                                animationType: CharacterAnimationType.bounce,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Check Your Steps',
                                style: GoogleFonts.nunito(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1976D2),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4A90E2),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4A90E2).withOpacity(0.4),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .scale(delay: 600.ms, duration: 500.ms, curve: Curves.easeOut)
                            .fadeIn(delay: 600.ms),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                // Bottom buttons
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedButton(
                          text: 'Practice',
                          icon: Icons.school,
                          backgroundColor: const Color(0xFFF9C4E4),
                          textColor: const Color(0xFF424242),
                          onTap: () {
                            // Navigate to practice screen
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AnimatedButton(
                          text: 'History',
                          icon: Icons.history,
                          backgroundColor: const Color(0xFFD4C5FF),
                          textColor: const Color(0xFF424242),
                          onTap: () {
                            // Navigate to history screen
                          },
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 400.ms)
                    .slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

