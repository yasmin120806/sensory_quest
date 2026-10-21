import 'package:flutter/material.dart';
import 'gameplay_screen.dart';
import 'data.dart';

class SocialChoicePage extends StatelessWidget {
  const SocialChoicePage({super.key});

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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SituationGameplayScreen(situation: situation),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      situation.imagePath,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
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