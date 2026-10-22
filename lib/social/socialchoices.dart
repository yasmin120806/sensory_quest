import 'package:flutter/material.dart';
import 'gameplay_screen.dart';
import 'data.dart';
import 'social_progress.dart';

class SocialChoicePage extends StatefulWidget {
  const SocialChoicePage({super.key});

  @override
  State<SocialChoicePage> createState() => _SocialChoicePageState();
}

class _SocialChoicePageState extends State<SocialChoicePage> {
  Set<String> _completedIds = const <String>{};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final completedIds = await SocialProgress.loadCompletedIds();
    if (!mounted) return;
    setState(() => _completedIds = completedIds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Social Adventures'),
        backgroundColor: Colors.blue.shade50,
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isLandscape = orientation == Orientation.landscape;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isLandscape ? 2 : 1,
                childAspectRatio: isLandscape ? 2.0 : 2.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
              ),
              itemCount: fullGameSituations.length,
              itemBuilder: (context, index) {
                final situation = fullGameSituations[index];
                final isCompleted = _completedIds.contains(situation.id);

                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0277BD),
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.zero,
                    elevation: 10,
                    shadowColor: Colors.black.withValues(alpha: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SituationGameplayScreen(situation: situation),
                      ),
                    );
                    await _loadProgress();
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          situation.imagePath,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        if (isCompleted)
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xB82E7D32),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Completed',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
