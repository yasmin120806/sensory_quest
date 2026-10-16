import 'package:flutter/material.dart';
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
          // Header
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFB3E5FC),
                  foregroundColor: Colors.black,
                  fixedSize: const Size(310, 65),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  elevation: 4,
                  shadowColor: Colors.black.withValues(alpha: 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  )
              ),
              onPressed: () {
                _goToTab(1);
              },
              child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.person,
                        color:Color(0xFF0277BD),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),

                    const Expanded(
                      child:Text(
                        "Grace",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    Container(
                      width: 65,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0277BD),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                          "Level 1",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          )
                      ),
                    ),
                  ]
              ),
            ),
          ),

          const SizedBox(height: 45),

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