import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'user_profile.dart';
import 'package:sensory_quest/modules/emotion_quest_screen.dart';
import 'package:sensory_quest/modules/flower_game_screen.dart';
import 'package:sensory_quest/screen/draw_abc_screen.dart';

import 'social/socialchoices.dart';
import 'modules/aac_builder_screen.dart';
import 'gameselection.dart';
import 'schedule/schdule.dart' show SchedulesPage;

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final PageController _pageController = PageController();
  String _profileName = 'Set up profile';
  String? _profilePicture;
  int? _profileAge;
  Color _profileBorderColor = const Color(0xFF8275F5);
  late final int _greetingIndex;

  static const List<String> _greetings = [
    'Ready to start!',
    'Let’s explore!',
    'Let’s learn and play!',
    'You’ve got this!',
    'Time for an adventure!',
    'Let’s make magic!',
    'Ready, set, learn!',
    'You can do it!',
    'Let’s have some fun!',
    'Shall we play?',
    'A great day to learn!',
    'Let’s discover something new!',
    'Your adventure starts now!',
    'Small steps, big wins!',
    'You’re doing amazing!',
    'Let’s make today awesome!',
    'Play, learn, and shine!',
    'Time to explore and grow!',
    'What shall we learn today?',
    'Let’s do something wonderful!',
    'You’re a superstar!',
    'Let’s try something new!',
    'Ready for a happy day?',
    'Learning is an adventure!',
    'Let’s reach for the stars!',
    'Your ideas are amazing!',
    'Let’s laugh and learn!',
    'Today is full of possibilities!',
    'Keep growing, little star!',
    'Let’s make fun discoveries!',
  ];

  static const List<String> _greetingEmojis = [
    '✨', '🚀', '🎨', '🌟', '🦁', '🪄', '🎉', '💪', '🥳', '🎮',
    '☀️', '🔎', '🗺️', '🐾', '💖', '🌈', '⭐', '🌱', '🧠', '🌻',
    '🌟', '🚀', '😊', '🎒', '🌠', '💡', '😄', '🎈', '🌼', '🐣',
  ];

  @override
  void initState() {
    super.initState();
    _greetingIndex = Random().nextInt(_greetings.length);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _profileName = prefs.getString('profile_name') ?? 'Set up profile';
      _profilePicture = prefs.getString('profile_picture');
      _profileAge = prefs.getInt('profile_age');
      _profileBorderColor = Color(
        prefs.getInt('profile_picture_border_color') ?? 0xFF8275F5,
      );
    });
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UserProfilePage()),
    );
    _loadProfile();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToTab(int index) {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(context), // 0 homepage
      SocialChoicePage(), // 1 social choices
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE1F5FE),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            "assets/images/1.png",
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
          SafeArea(
            child: PageView(
              controller: _pageController,
              children: pages,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header: avatar on the left, greeting and details beside it.
          Center(
            child: SizedBox(
              width: 330,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB3E5FC),
                  foregroundColor: const Color(0xFF263238),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  elevation: 3,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                onPressed: _openProfile,
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _profileBorderColor,
                              width: 2.5,
                            ),
                          ),
                          child: ClipOval(
                            child: _profilePicture == null
                                ? const ColoredBox(
                              color: Color(0xFFCFD8DC),
                              child: Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 38,
                              ),
                            )
                                : Image.asset(
                              _profilePicture!,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.person_rounded, size: 38),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -3,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF66BB6A),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFB3E5FC),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              _profileAge == null ? "Age" : "${_profileAge} yrs",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_profileName != 'Set up profile' &&
                              _profileName.trim().isNotEmpty) ...[
                            Text(
                              '${_greetings[_greetingIndex]} ${_greetingEmojis[_greetingIndex]}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF263238),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 35),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // lets play with us
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0277BD),
                    foregroundColor: Colors.black,
                    fixedSize: const Size(350, 165),
                    padding: EdgeInsets.zero,
                    elevation: 10,
                    shadowColor: Colors.black.withValues(alpha: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible: true,
                      builder: (context) => GameChoicePopupDialog(
                        onSelectFlowerGame: () {
                          // Navigate to Flower Game screen when ready
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FlowerGameScreen(),
                            ),
                          );
                        },
                        onSelectEmotionGame: () {
                          // Navigates directly to your SocialChoicePage grid
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FeelingsApp(),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.asset(
                      "assets/images/2.png",
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // abc Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0277BD),
                        foregroundColor: Colors.black,
                        fixedSize: const Size(160, 160),
                        padding: EdgeInsets.zero,
                        elevation: 10,
                        shadowColor: Colors.black.withValues(alpha: 1.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DrawAbcScreen(),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.asset(
                          "assets/images/7.png",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // sentence
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0277BD),
                        foregroundColor: Colors.black,
                        fixedSize: const Size(160, 160),
                        padding: EdgeInsets.zero,
                        elevation: 10,
                        shadowColor: Colors.black.withValues(alpha: 1.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AacBuilderScreen(),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.asset(
                          "assets/images/10.png",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 35),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // social Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0277BD),
                        foregroundColor: Colors.black,
                        fixedSize: const Size(160, 160),
                        padding: EdgeInsets.zero,
                        elevation: 10,
                        shadowColor: Colors.black.withValues(alpha: 1.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SocialChoicePage(),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.asset(
                          "assets/images/8.png",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // routine
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0277BD),
                        foregroundColor: Colors.black,
                        fixedSize: const Size(160, 160),
                        padding: EdgeInsets.zero,
                        elevation: 6,
                        shadowColor: Colors.black.withValues(alpha: 2.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SchedulesPage(),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.asset(
                          "assets/images/9.png",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}