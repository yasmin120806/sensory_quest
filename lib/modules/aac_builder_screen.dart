import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AacBuilderScreen extends StatefulWidget {
  const AacBuilderScreen({super.key});

  @override
  State<AacBuilderScreen> createState() => _AacBuilderScreenState();
}

class _AacBuilderScreenState extends State<AacBuilderScreen> with SingleTickerProviderStateMixin {
  final List<Map<String, String>> _currentSentence = [];
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _initTts();

    _animController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5); // Kelajuan perlahan mesra kanak-kanak
    await _flutterTts.setPitch(1.0);
  }

  void _addWord(String word, String emoji) {
    setState(() {
      _currentSentence.add({'word': word, 'emoji': emoji});
    });
    _animController.forward(from: 0.0);
    // Nota: Arahan suara (_flutterTts.speak) kekal dibuang di sini supaya tiada audio keluar apabila kad ditekan.
  }

  // Fungsi Sebutan Suara Penuh (Hanya keluar bila tekan 'SPEAK SENTENCE')
  Future<void> _speakSentence() async {
    if (_currentSentence.isEmpty) return;
    String sentenceText = _currentSentence.map((e) => e['word']).join(' ');

    await _flutterTts.speak(sentenceText);

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🔊 Speaking: "$sentenceText"'),
          backgroundColor: const Color(0xFF8CC63F),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AAC Communication Board', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'FredokaOne')),
        backgroundColor: const Color(0xFFF2629E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Petak Paparan Ayat (Sentence Box)
          Container(
            height: 95,
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF55B4D6), width: 3),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 4))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _currentSentence.isEmpty
                      ? const Center(
                    child: Text(
                      'Tap cards below to build your sentence! 🧩',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Nunito'),
                    ),
                  )
                      : ListView(
                    scrollDirection: Axis.horizontal,
                    children: _currentSentence.map((item) {
                      return ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF6F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF55B4D6), width: 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(item['emoji']!, style: const TextStyle(fontSize: 22)),
                              Text(item['word']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Color(0xFF2D4059), fontFamily: 'Nunito')),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.backspace_rounded, color: Color(0xFFF2629E), size: 26),
                  onPressed: () {
                    setState(() {
                      _currentSentence.clear();
                    });
                  },
                ),
              ],
            ),
          ),

          // Butang Suara / Sebut (Speak Button) - Audio hanya keluar di sini
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8CC63F),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 4,
                ),
                icon: const Icon(Icons.volume_up_rounded, size: 24, color: Colors.white),
                label: const Text('SPEAK SENTENCE 🗣️', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white, fontFamily: 'FredokaOne')),
                onPressed: _currentSentence.isEmpty ? null : _speakSentence,
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select Words:',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF2D4059), fontFamily: 'Nunito'),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Grid Kad AAC Diperluaskan dengan Aktiviti Harian Kanak-kanak
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: [
                _aacTile('I Want', '🙋‍♂️', const Color(0xFF55B4D6)),
                _aacTile('Yes', '✅', const Color(0xFF10B981)),
                _aacTile('No', '❌', const Color(0xFFEF4444)),
                _aacTile('Food', '🍚', const Color(0xFFF59E0B)),
                _aacTile('Water', '💧', const Color(0xFF38BDF8)),
                _aacTile('Study', '📚', const Color(0xFF6366F1)),
                _aacTile('Go to School', '🏫', const Color(0xFFA855F7)),
                _aacTile('Tuition', '🎒', const Color(0xFFEC4899)),
                _aacTile('Homework', '📝', const Color(0xFF8B5CF6)),
                _aacTile('Playground', '🛝', const Color(0xFFF43F5E)),
                _aacTile('Listen Music', '🎧', const Color(0xFF0EA5E9)),
                _aacTile('TV', '📺', const Color(0xFF14B8A6)),
                _aacTile('Swimming', '🏊‍♂️', const Color(0xFF06B6D4)),
                _aacTile('Makeup', '💄', const Color(0xFFD946EF)),
                _aacTile('Mom', '👩‍🦰', const Color(0xFFF2629E)),
                _aacTile('Dad', '👨‍🦰', const Color(0xFF3B82F6)),
                _aacTile('Sleep', '🛌', const Color(0xFF64748B)),
                _aacTile('Toilet', '🚽', const Color(0xFF8CC63F)),
                _aacTile('Bath', '🛁', const Color(0xFF0D9488)),
                _aacTile('Brush Teeth', '🪥', const Color(0xFF0284C7)),
                _aacTile('Help', '🆘', const Color(0xFFDC2626)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aacTile(String word, String emoji, Color themeColor) {
    return GestureDetector(
      onTap: () => _addWord(word, emoji),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: themeColor, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: themeColor.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              word,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 11,
                color: themeColor,
                fontFamily: 'Nunito',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}