import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';

class DrawAbcScreen extends StatefulWidget {
  const DrawAbcScreen({super.key});

  @override
  State<DrawAbcScreen> createState() => _DrawAbcScreenState();
}

class _DrawAbcScreenState extends State<DrawAbcScreen> {
  // Pilihan mod: true untuk ABC (English), false untuk Hijaiyyah (Iqro)
  bool _isAbcMode = true;

  int _currentIndex = 0;
  final List<Offset?> _points = [];
  bool _isSuccess = false;
  Timer? _autoNextTimer;

  // Pembolehubah untuk Text-to-Speech dan Confetti
  late FlutterTts _flutterTts;
  late ConfettiController _confettiController;

  // Senarai ABC (A hingga Z)
  final List<Map<String, String>> _alphabetList = [
    {'letter': 'A', 'name': 'A', 'word': 'Apple', 'emoji': '🍎'},
    {'letter': 'B', 'name': 'B', 'word': 'Ball', 'emoji': '⚽'},
    {'letter': 'C', 'name': 'C', 'word': 'Cat', 'emoji': '🐱'},
    {'letter': 'D', 'name': 'D', 'word': 'Dog', 'emoji': '🐶'},
    {'letter': 'E', 'name': 'E', 'word': 'Elephant', 'emoji': '🐘'},
    {'letter': 'F', 'name': 'F', 'word': 'Fish', 'emoji': '🐠'},
    {'letter': 'G', 'name': 'G', 'word': 'Grape', 'emoji': '🍇'},
    {'letter': 'H', 'name': 'H', 'word': 'Hat', 'emoji': '👒'},
    {'letter': 'I', 'name': 'I', 'word': 'Ice Cream', 'emoji': '🍦'},
    {'letter': 'J', 'name': 'J', 'word': 'Jacket', 'emoji': '🧥'},
    {'letter': 'K', 'name': 'K', 'word': 'Kite', 'emoji': '🪁'},
    {'letter': 'L', 'name': 'L', 'word': 'Lion', 'emoji': '🦁'},
    {'letter': 'M', 'name': 'M', 'word': 'Monkey', 'emoji': '🐵'},
    {'letter': 'N', 'name': 'N', 'word': 'Nest', 'emoji': '🪺'},
    {'letter': 'O', 'name': 'O', 'word': 'Owl', 'emoji': '🦉'},
    {'letter': 'P', 'name': 'P', 'word': 'Pencil', 'emoji': '✏️'},
    {'letter': 'Q', 'name': 'Q', 'word': 'Queen', 'emoji': '👑'},
    {'letter': 'R', 'name': 'R', 'word': 'Rabbit', 'emoji': '🐰'},
    {'letter': 'S', 'name': 'S', 'word': 'Sun', 'emoji': '☀️'},
    {'letter': 'T', 'name': 'T', 'word': 'Train', 'emoji': '🚂'},
    {'letter': 'U', 'name': 'U', 'word': 'Umbrella', 'emoji': '☂️'},
    {'letter': 'V', 'name': 'V', 'word': 'Violin', 'emoji': '🎻'},
    {'letter': 'W', 'name': 'W', 'word': 'Water', 'emoji': '💧'},
    {'letter': 'X', 'name': 'X', 'word': 'Xylophone', 'emoji': '🎹'},
    {'letter': 'Y', 'name': 'Y', 'word': 'Yoyo', 'emoji': '🪀'},
    {'letter': 'Z', 'name': 'Z', 'word': 'Zebra', 'emoji': '🦓'},
  ];

  // Senarai Huruf Hijaiyyah (Alif hingga Ya)
  final List<Map<String, String>> _hijaiyyahList = [
    {'letter': 'أ', 'name': 'Alif', 'word': 'Asad (Lion)', 'emoji': '🦁'},
    {'letter': 'ب', 'name': 'Ba', 'word': 'Baitun (House)', 'emoji': '🏡'},
    {'letter': 'ت', 'name': 'Ta', 'word': 'Tuffahun (Apple)', 'emoji': '🍎'},
    {'letter': 'ث', 'name': 'Tha', 'word': 'Thalj (Snow)', 'emoji': '❄️'},
    {'letter': 'ج', 'name': 'Jim', 'word': 'Jamal (Camel)', 'emoji': '🐪'},
    {'letter': 'ح', 'name': 'Ha', 'word': 'Hubub (Grains)', 'emoji': '🌾'},
    {'letter': 'خ', 'name': 'Kha', 'word': 'Khubzun (Bread)', 'emoji': '🍞'},
    {'letter': 'د', 'name': 'Dal', 'word': 'Darrajah (Bike)', 'emoji': '🚲'},
    {'letter': 'ذ', 'name': 'Dhal', 'word': 'Dhib (Wolf)', 'emoji': '🐺'},
    {'letter': 'ر', 'name': 'Ra', 'word': 'Ruffun (Shelf)', 'emoji': '📚'},
    {'letter': 'ز', 'name': 'Zay', 'word': 'Zahrah (Flower)', 'emoji': '🌸'},
    {'letter': 'س', 'name': 'Sin', 'word': 'Sayyarah (Car)', 'emoji': '🚗'},
    {'letter': 'ش', 'name': 'Shin', 'word': 'Shamsun (Sun)', 'emoji': '☀️'},
    {'letter': 'ص', 'name': 'Sad', 'word': 'Sunduq (Box)', 'emoji': '📦'},
    {'letter': 'ض', 'name': 'Dad', 'word': 'Difadi (Frog)', 'emoji': '🐸'},
    {'letter': 'ط', 'name': 'Ta', 'word': 'Tairun (Bird)', 'emoji': '🐦'},
    {'letter': 'ظ', 'name': 'Zha', 'word': 'Zhafir (Nail)', 'emoji': '💅'},
    {'letter': 'ع', 'name': 'Ain', 'word': 'Inab (Grapes)', 'emoji': '🍇'},
    {'letter': 'غ', 'name': 'Ghain', 'word': 'Ghurab (Crow)', 'emoji': '🐦‍⬛'},
    {'letter': 'ف', 'name': 'Fa', 'word': 'Filun (Elephant)', 'emoji': '🐘'},
    {'letter': 'ق', 'name': 'Qaf', 'word': 'Qamarun (Moon)', 'emoji': '🌙'},
    {'letter': 'ك', 'name': 'Kaf', 'word': 'Kitabun (Book)', 'emoji': '📖'},
    {'letter': 'ل', 'name': 'Lam', 'word': 'Labanun (Milk)', 'emoji': '🥛'},
    {'letter': 'م', 'name': 'Mim', 'word': 'Muzun (Banana)', 'emoji': '🍌'},
    {'letter': 'ن', 'name': 'Nun', 'word': 'Nahrun (River)', 'emoji': '🌊'},
    {'letter': 'ه', 'name': 'Ha', 'word': 'Hadiyyah (Gift)', 'emoji': '🎁'},
    {'letter': 'و', 'name': 'Waw', 'word': 'Wardan (Rose)', 'emoji': '🌹'},
    {'letter': 'ي', 'name': 'Ya', 'word': 'Yadun (Hand)', 'emoji': '✋'},
  ];

  // Mendapatkan senarai aktif mengikut pilihan mod
  List<Map<String, String>> get _currentList => _isAbcMode ? _alphabetList : _hijaiyyahList;

  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _initTts();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _playSound(String name, String word) async {
    if (_isAbcMode) {
      await _flutterTts.speak("Letter $name is for $word");
    } else {
      await _flutterTts.speak("Letter $name. $word");
    }
  }

  Future<void> _checkDrawing() async {
    if (_points.isNotEmpty) {
      setState(() {
        _isSuccess = true;
      });
      _confettiController.play();

      if (_isAbcMode) {
        await _flutterTts.speak("Great job! Let's go to the next letter.");
      } else {
        await _flutterTts.speak("MashaAllah! Great job tracing!");
      }

      _autoNextTimer = Timer(const Duration(milliseconds: 2500), () {
        if (mounted) {
          _nextLetter();
        }
      });
    } else {
      await _flutterTts.speak("Please trace the letter inside the box!");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✍️ Please trace the letter inside the box first!'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _nextLetter() {
    _autoNextTimer?.cancel();
    setState(() {
      _points.clear();
      _isSuccess = false;
      if (_currentIndex < _currentList.length - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
    });
  }

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    _flutterTts.stop();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = _currentList[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            _autoNextTimer?.cancel();
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _currentList.length,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8CC63F)),
                  minHeight: 10,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_currentIndex + 1}/${_currentList.length}',
              style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, color: Colors.black54, fontSize: 14),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pilihan Mod (ABC vs Hijaiyyah Toggle Switch)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildModeButton('ABC Mode', true),
                    const SizedBox(width: 12),
                    _buildModeButton('Hijaiyyah Mode', false),
                  ],
                ),
                const SizedBox(height: 12),

                // Tajuk Modul
                Text(
                  _isAbcMode ? 'Let\'s Learn Alphabet!' : 'Let\'s Learn Hijaiyyah!',
                  style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D4059)),
                ),
                const SizedBox(height: 2),
                Text(
                  _isAbcMode
                      ? 'Trace the letter ${currentItem['letter']} and say its sound.'
                      : 'Trace the letter ${currentItem['name']} (${currentItem['letter']}) and learn its sound.',
                  style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // Bahagian Tengah (Papan Lukisan & Kad Objek)
                Expanded(
                  child: Row(
                    children: [
                      // 1. Kotak Papan Lukisan
                      Expanded(
                        flex: 3,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFF55B4D6), width: 3),
                            boxShadow: const [
                              BoxShadow(color: Color(0xFF4392AE), offset: Offset(0, 6), blurRadius: 0),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(21),
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    currentItem['letter']!,
                                    style: TextStyle(
                                      fontFamily: 'FredokaOne',
                                      fontSize: 120,
                                      color: Colors.grey.withValues(alpha: 0.2),
                                    ),
                                  ),
                                ),
                                Listener(
                                  onPointerDown: (details) {
                                    setState(() {
                                      _points.add(details.localPosition);
                                    });
                                  },
                                  onPointerMove: (details) {
                                    setState(() {
                                      _points.add(details.localPosition);
                                    });
                                  },
                                  onPointerUp: (details) {
                                    setState(() {
                                      _points.add(null);
                                    });
                                  },
                                  child: CustomPaint(
                                    painter: DrawingPainter(points: _points),
                                    size: Size.infinite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 2. Kad Ilustrasi Kanan
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEDD5),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFF59E0B), width: 2),
                              ),
                              child: Row(
                                children: [
                                  const Text('🐯', style: TextStyle(fontSize: 22)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _isAbcMode ? '${currentItem['letter']}! Excellent!' : '${currentItem['name']}! MashaAllah!',
                                      style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 10, color: Color(0xFFB45309)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            Expanded(
                              child: GestureDetector(
                                onTap: () => _playSound(currentItem['name']!, currentItem['word']!),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFFF2629E), width: 2.5),
                                    boxShadow: const [
                                      BoxShadow(color: Color(0xFFD2427E), offset: Offset(0, 4), blurRadius: 0),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _isAbcMode ? '${currentItem['letter']} is for' : currentItem['name']!,
                                        style: const TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        currentItem['word']!,
                                        style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 13, color: Color(0xFFF2629E)),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(currentItem['emoji']!, style: const TextStyle(fontSize: 35)),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: const BoxDecoration(color: Color(0xFFFCE7F3), shape: BoxShape.circle),
                                        child: const Icon(Icons.volume_up_rounded, color: Color(0xFFF2629E), size: 16),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Bar Kawalan Bawah
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
                        boxShadow: const [BoxShadow(color: Color(0xFF94A3B8), offset: Offset(0, 3), blurRadius: 0)],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2D4059)),
                        onPressed: () {
                          setState(() {
                            _points.clear();
                            _isSuccess = false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF8CC63F),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: const [
                            BoxShadow(color: Color(0xFF709D32), offset: Offset(0, 5), blurRadius: 0),
                          ],
                        ),
                        child: TextButton(
                          onPressed: _isSuccess ? _nextLetter : _checkDrawing,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isSuccess ? 'Next Letter ➡️' : 'Done! 🎉',
                                style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 15, color: Colors.white, letterSpacing: 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Widget Animasi Confetti Kejayaan
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              numberOfParticles: 30,
              gravity: 0.2,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),

          // Dialog Kejayaan (Auto-dismiss)
          if (_isSuccess)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.15),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.amber, width: 4),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15)],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🎉', style: TextStyle(fontSize: 50)),
                          const SizedBox(height: 8),
                          Text(
                            _isAbcMode ? 'Great Job!' : 'MashaAllah!',
                            style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 22, color: Color(0xFF8CC63F)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Moving to next letter...',
                            style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Widget Butang Pilihan Mod (ABC vs Hijaiyyah)
  Widget _buildModeButton(String title, bool isAbc) {
    bool isSelected = _isAbcMode == isAbc;
    return GestureDetector(
      onTap: () {
        setState(() {
          _isAbcMode = isAbc;
          _currentIndex = 0;
          _points.clear();
          _isSuccess = false;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7E22CE) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF7E22CE), width: 2),
          boxShadow: [
            if (isSelected)
              const BoxShadow(color: Color(0xFF581C87), offset: Offset(0, 3), blurRadius: 0),
          ],
        ),
        child: Text(
          title,
          style: TextStyle(
            fontFamily: 'FredokaOne',
            fontSize: 13,
            color: isSelected ? Colors.white : const Color(0xFF7E22CE),
          ),
        ),
      ),
    );
  }
}

// Pelukis Garisan Tepat di dalam Kotak
class DrawingPainter extends CustomPainter {
  final List<Offset?> points;
  DrawingPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xFFF2629E)
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true
      ..strokeWidth = 7.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}