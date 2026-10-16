import 'package:flutter/material.dart';

// --- PART 1: The Speech Bubble Shape ---
class SpeechBubblePainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  SpeechBubblePainter({
    required this.color,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    const radius = 18.0;
    const arrowWidth = 14.0;
    const arrowHeight = 12.0;

    final path = Path()
      ..moveTo(arrowWidth + radius, 0)
      ..lineTo(size.width - radius, 0)
      ..arcToPoint(Offset(size.width, radius), radius: const Radius.circular(radius))
      ..lineTo(size.width, size.height - radius)
      ..arcToPoint(Offset(size.width - radius, size.height), radius: const Radius.circular(radius))
      ..lineTo(arrowWidth + radius, size.height)
      ..arcToPoint(Offset(arrowWidth, size.height - radius), radius: const Radius.circular(radius))
      ..lineTo(arrowWidth, (size.height / 2) + (arrowHeight / 2))
      ..lineTo(0, size.height / 2)
      ..lineTo(arrowWidth, (size.height / 2) - (arrowHeight / 2))
      ..lineTo(arrowWidth, radius)
      ..arcToPoint(Offset(arrowWidth + radius, 0), radius: const Radius.circular(radius))
      ..close();

    canvas.drawShadow(path, Colors.black.withAlpha(25), 6.0, true);
    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- PART 2: The Popup Dialog ---
class GameChoicePopupDialog extends StatelessWidget {
  final VoidCallback onSelectFlowerGame;
  final VoidCallback onSelectEmotionGame;

  const GameChoicePopupDialog({
    super.key,
    required this.onSelectFlowerGame,
    required this.onSelectEmotionGame,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 680),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 26, color: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Girl Character
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/girl.png',
                            height: 220,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.face_3_rounded,
                              size: 140,
                              color: Colors.pinkAccent,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Pick a game!",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Two Chat Bubbles
                    Expanded(
                      flex: 6,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildChatBubbleOption(
                            context: context,
                            title: 'Flower Garden',
                            description: 'Discover and learn about flowers!',
                            imageAsset: 'assets/images/flowerkids.png',
                            bubbleColor: const Color(0xFFFFF7F2),
                            borderColor: Colors.pink.shade300,
                            iconFallback: Icons.local_florist_rounded,
                            accentColor: Colors.pink,
                            onTap: () {
                              Navigator.pop(context);
                              onSelectFlowerGame();
                            },
                          ),
                          const SizedBox(height: 18),
                          _buildChatBubbleOption(
                            context: context,
                            title: 'Emotion World',
                            description: 'What emotions are you feeling?',
                            imageAsset: 'assets/images/emotion_icon.png',
                            bubbleColor: const Color(0xFFF0FDF4),
                            borderColor: Colors.teal.shade300,
                            iconFallback: Icons.sentiment_very_satisfied_rounded,
                            accentColor: Colors.teal,
                            onTap: () {
                              Navigator.pop(context);
                              onSelectEmotionGame();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatBubbleOption({
    required BuildContext context,
    required String title,
    required String description,
    required String imageAsset,
    required Color bubbleColor,
    required Color borderColor,
    required IconData iconFallback,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return CustomPaint(
      painter: SpeechBubblePainter(
        color: bubbleColor,
        borderColor: borderColor,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: borderColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withAlpha(40),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        iconFallback,
                        size: 32,
                        color: accentColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: accentColor == Colors.pink
                              ? Colors.pink.shade800
                              : Colors.teal.shade900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          height: 1.25,
                        ),
                      ),
                    ],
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