import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  // ---------------------------------------------------------------------
  // Right / wrong checking (works offline, for English AND Arabic letters)
  //
  // The faint guide letter is drawn on the board. When the child presses
  // "Done", the letter shape and the child's lines are drawn into hidden
  // pictures and compared:
  //   coverage = how much of the letter the child's lines went over
  //   accuracy = how much of the child's lines stayed on the letter
  // Both must be high enough (with some tolerance) to count as right.
  // ---------------------------------------------------------------------

  // Tolerance: 0.0 - 1.0. Lower = easier, higher = stricter.
  static const double _minCoverage = 0.60;
  static const double _minAccuracy = 0.60;

  // The guide letter is drawn at this size relative to the board.
  Size _boardSize = Size.zero;

  bool _isChecking = false;
  bool _isWrong = false;
  int _wrongCount = 0;
  String? _wrongLetterKey;
  Timer? _wrongTimer;

  // Locally stored learning progress.
  int _abcSavedIndex = 0;
  int _hijaiyyahSavedIndex = 0;
  final Set<int> _abcCompleted = <int>{};
  final Set<int> _hijaiyyahCompleted = <int>{};
  bool _progressLoaded = false;

  // Soft colours for the letter cards in the level picker.
  static const List<Color> _cardColors = [
    Color(0xFFFFE0F0),
    Color(0xFFDDF1FF),
    Color(0xFFE4F8D8),
    Color(0xFFFFF0C8),
    Color(0xFFEBDDFF),
  ];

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

  Set<int> get _currentCompleted => _isAbcMode ? _abcCompleted : _hijaiyyahCompleted;

  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _initTts();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));

    _loadProgress();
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

  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _abcSavedIndex = (prefs.getInt('draw_abc_index') ?? 0)
          .clamp(0, _alphabetList.length - 1)
          .toInt();
      _hijaiyyahSavedIndex = (prefs.getInt('draw_hijaiyyah_index') ?? 0)
          .clamp(0, _hijaiyyahList.length - 1)
          .toInt();
      _abcCompleted.addAll(prefs.getStringList('draw_abc_completed')
          ?.map(int.tryParse)
          .whereType<int>() ??
          const <int>[]);
      _hijaiyyahCompleted.addAll(prefs.getStringList('draw_hijaiyyah_completed')
          ?.map(int.tryParse)
          .whereType<int>() ??
          const <int>[]);
      if (!mounted) return;
      setState(() {
        _currentIndex = _isAbcMode ? _abcSavedIndex : _hijaiyyahSavedIndex;
        _progressLoaded = true;
      });
    } catch (e) {
      debugPrint('Could not load drawing progress: $e');
      if (mounted) setState(() => _progressLoaded = true);
    }
  }

  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('draw_abc_index', _abcSavedIndex);
      await prefs.setInt('draw_hijaiyyah_index', _hijaiyyahSavedIndex);
      await prefs.setStringList(
          'draw_abc_completed', _abcCompleted.map((e) => e.toString()).toList());
      await prefs.setStringList('draw_hijaiyyah_completed',
          _hijaiyyahCompleted.map((e) => e.toString()).toList());
    } catch (e) {
      debugPrint('Could not save drawing progress: $e');
    }
  }

  // =====================================================================
  // Handwriting / tracing check
  // =====================================================================

  /// Draws something into a hidden picture and returns a 0/1 mask of every
  /// pixel that was painted.
  Future<Uint8List> _renderMask(
      int w, int h, void Function(Canvas canvas) draw) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
    draw(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    picture.dispose();

    final rgba = data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final mask = Uint8List(w * h);
    for (int i = 0; i < mask.length; i++) {
      mask[i] = rgba[i * 4 + 3] > 60 ? 1 : 0; // alpha channel
    }
    return mask;
  }

  /// Simple fallback if the picture comparison cannot run for some reason:
  /// the child must have drawn something with real movement.
  bool _basicTraceCheck() {
    final pts = _points.whereType<Offset>().toList();
    if (pts.length < 8) return false;
    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;
    for (final p in pts) {
      minX = min(minX, p.dx);
      minY = min(minY, p.dy);
      maxX = max(maxX, p.dx);
      maxY = max(maxY, p.dy);
    }
    return (maxX - minX) >= 18 || (maxY - minY) >= 18;
  }

  /// true = the trace matches the letter well enough, false = try again.
  Future<bool> _isWritingCorrect() async {
    // not enough drawing at all (a tap or a tiny scribble)
    if (_points.whereType<Offset>().length < 8) return false;

    final size = _boardSize;
    final w = size.width.floor();
    final h = size.height.floor();
    if (w < 40 || h < 40) return _basicTraceCheck();

    try {
      final letter = _currentList[_currentIndex]['letter']!;
      final fs = GlyphPainter.fontSizeFor(size);
      final reach = fs * 0.18; // how far a line "covers" the letter around it
      final slack = fs * 0.22; // how far outside the letter still counts

      // 1. the letter itself
      final glyph = await _renderMask(w, h, (c) {
        GlyphPainter.drawGlyph(c, size, letter, Paint()..color = Colors.black);
      });

      // 2. the letter made a bit fatter (tolerance for wobbly lines)
      final glyphWide = await _renderMask(w, h, (c) {
        GlyphPainter.drawGlyph(c, size, letter, Paint()..color = Colors.black);
        GlyphPainter.drawGlyph(
          c,
          size,
          letter,
          Paint()
            ..color = Colors.black
            ..style = PaintingStyle.stroke
            ..strokeWidth = slack * 2
            ..strokeJoin = StrokeJoin.round,
        );
      });

      // 3. the child's lines (thin) and the same lines made fatter
      final thin = await _renderMask(w, h, (c) => paintStrokes(c, _points, Colors.black, 7));
      final wide = await _renderMask(w, h, (c) => paintStrokes(c, _points, Colors.black, reach * 2));

      int glyphCount = 0, covered = 0;
      int lineCount = 0, onLetter = 0;
      for (int i = 0; i < glyph.length; i++) {
        if (glyph[i] == 1) {
          glyphCount++;
          if (wide[i] == 1) covered++;
        }
        if (thin[i] == 1) {
          lineCount++;
          if (glyphWide[i] == 1) onLetter++;
        }
      }

      // the letter could not be drawn -> do not block the child
      if (glyphCount < 50) return _basicTraceCheck();
      if (lineCount == 0) return false;

      final coverage = covered / glyphCount;
      final accuracy = onLetter / lineCount;
      debugPrint('Trace check "$letter": coverage=${coverage.toStringAsFixed(2)} '
          '(need $_minCoverage)  accuracy=${accuracy.toStringAsFixed(2)} (need $_minAccuracy)');
      return coverage >= _minCoverage && accuracy >= _minAccuracy;
    } catch (e) {
      debugPrint('Trace check failed, using the basic check: $e');
      return _basicTraceCheck();
    }
  }

  /// Friendly retry: a kind message, then the board is cleared to write again.
  void _showTryAgain() {
    final key = '$_isAbcMode-$_currentIndex';
    if (_wrongLetterKey != key) {
      _wrongLetterKey = key;
      _wrongCount = 0;
    }
    setState(() {
      _isWrong = true;
      _wrongCount++;
    });
    _flutterTts.speak("Oops! Let's try again. Trace the letter slowly.");

    _wrongTimer?.cancel();
    _wrongTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      setState(() {
        _points.clear();
        _isWrong = false;
      });
      // After a few tries, play the letter sound again as a hint.
      if (_wrongCount >= 3) {
        final item = _currentList[_currentIndex];
        _playSound(item['name']!, item['word']!);
      }
    });
  }

  Future<void> _checkDrawing() async {
    if (_isChecking || _isWrong) return;
    if (_points.isNotEmpty) {
      setState(() => _isChecking = true);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      final correct = await _isWritingCorrect();
      if (!mounted) return;
      setState(() => _isChecking = false);

      if (!correct) {
        _showTryAgain();
        return;
      }

      // Save the completed letter immediately, so closing the app does not
      // lose the child's progress.
      if (_isAbcMode) {
        _abcCompleted.add(_currentIndex);
      } else {
        _hijaiyyahCompleted.add(_currentIndex);
      }
      await _saveProgress();
      if (!mounted) return;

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
      if (_isAbcMode) {
        _abcSavedIndex = _currentIndex;
      } else {
        _hijaiyyahSavedIndex = _currentIndex;
      }
    });
    _saveProgress();
  }

  // =====================================================================
  // Level picker + progress reset
  // =====================================================================

  /// Jump straight to a letter chosen in the level picker.
  void _goToLetter(int index) {
    _autoNextTimer?.cancel();
    _wrongTimer?.cancel();
    setState(() {
      _points.clear();
      _isSuccess = false;
      _isWrong = false;
      _isChecking = false;
      _currentIndex = index;
      if (_isAbcMode) {
        _abcSavedIndex = index;
      } else {
        _hijaiyyahSavedIndex = index;
      }
    });
    _saveProgress();
    final item = _currentList[index];
    _playSound(item['name']!, item['word']!); // say the letter that was picked
  }

  /// A sheet showing the whole alphabet as cards. Tap one to practise it.
  void _showLevelPicker() {
    if (_isChecking) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final done = _currentCompleted;
        final list = _currentList;
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.78,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isAbcMode ? 'Pick a letter' : 'Pick a Hijaiyyah letter',
                        style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 20, color: Color(0xFF2D4059)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3BF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '⭐ ${done.length}/${list.length}',
                        style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF2D4059)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final item = list[i];
                    final isCurrent = i == _currentIndex;
                    final isDone = done.contains(i);
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _goToLetter(i);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: _cardColors[i % _cardColors.length],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isCurrent ? const Color(0xFF7E22CE) : Colors.white,
                            width: isCurrent ? 3.5 : 3,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3)),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item['letter']!,
                                    style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 34, color: Color(0xFF2D4059)),
                                  ),
                                  Text(
                                    item['name']!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 10, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            if (isDone)
                              const Positioned(
                                top: 4,
                                right: 4,
                                child: Icon(Icons.check_circle_rounded, color: Color(0xFF4CC38A), size: 20),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmReset() async {
    if (_isChecking) return;
    final modeName = _isAbcMode ? 'ABC' : 'Hijaiyyah';
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Reset progress?',
          style: TextStyle(fontFamily: 'FredokaOne', fontSize: 20, color: Color(0xFF2D4059)),
        ),
        content: const Text(
          'This clears the finished letters and starts again from the first letter.',
          style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.bold, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'mode'),
            child: Text('$modeName only'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, 'all'),
            child: const Text('Reset all'),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    _resetProgress(all: choice == 'all');
  }

  void _resetProgress({required bool all}) {
    _autoNextTimer?.cancel();
    _wrongTimer?.cancel();
    setState(() {
      if (all || _isAbcMode) {
        _abcCompleted.clear();
        _abcSavedIndex = 0;
      }
      if (all || !_isAbcMode) {
        _hijaiyyahCompleted.clear();
        _hijaiyyahSavedIndex = 0;
      }
      _currentIndex = _isAbcMode ? _abcSavedIndex : _hijaiyyahSavedIndex;
      _points.clear();
      _isSuccess = false;
      _isWrong = false;
      _isChecking = false;
      _wrongCount = 0;
      _wrongLetterKey = null;
    });
    _saveProgress();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✨ Progress reset. Let\'s start again!'),
        backgroundColor: Color(0xFF8CC63F),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    _wrongTimer?.cancel();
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
        actions: [
          IconButton(
            tooltip: 'Pick a letter',
            icon: const Icon(Icons.grid_view_rounded, color: Color(0xFF7E22CE)),
            onPressed: _showLevelPicker,
          ),
          IconButton(
            tooltip: 'Reset progress',
            icon: const Icon(Icons.restart_alt_rounded, color: Colors.black54),
            onPressed: _confirmReset,
          ),
        ],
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
                            // The guide letter and the drawing share the same
                            // size, so the check can compare them exactly.
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                _boardSize = Size(constraints.maxWidth, constraints.maxHeight);
                                return Stack(
                                  children: [
                                    CustomPaint(
                                      painter: GlyphPainter(
                                        text: currentItem['letter']!,
                                        color: Colors.grey.withValues(alpha: 0.2),
                                      ),
                                      size: Size.infinite,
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
                                );
                              },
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

          // "Checking your writing..." (blocks taps for a moment)
          if (_isChecking)
            Positioned.fill(
              child: AbsorbPointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.08),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Checking your writing... 🔍',
                            style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF2D4059)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Friendly retry message (the board clears itself afterwards)
          if (_isWrong)
            Positioned.fill(
              child: AbsorbPointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.15),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.orange, width: 4),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15)],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🤔', style: TextStyle(fontSize: 50)),
                          const SizedBox(height: 8),
                          const Text(
                            'Let\'s try again!',
                            style: TextStyle(fontFamily: 'FredokaOne', fontSize: 22, color: Color(0xFFF59E0B)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _wrongCount >= 3
                                ? 'Listen to the letter, then trace it again 🔊'
                                : 'Trace the letter ${currentItem['letter']} slowly 🐢',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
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
          _currentIndex = isAbc ? _abcSavedIndex : _hijaiyyahSavedIndex;
          _points.clear();
          _isSuccess = false;
          _isWrong = false;
        });
        _saveProgress();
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

/// Draws the guide letter in the middle of the board. The very same drawing
/// code is used for the hidden picture the check compares against, so the
/// faint letter you see and the letter that is checked are always identical
/// (English or Arabic).
class GlyphPainter extends CustomPainter {
  final String text;
  final Color color;
  GlyphPainter({required this.text, required this.color});

  static double fontSizeFor(Size size) =>
      (min(size.width, size.height) * 0.62).clamp(70.0, 190.0).toDouble();

  static void drawGlyph(Canvas canvas, Size size, String text, Paint paint) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'FredokaOne',
          fontSize: fontSizeFor(size),
          foreground: paint,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    drawGlyph(canvas, size, text, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant GlyphPainter old) =>
      old.text != text || old.color != color;
}

/// Draws the child's lines (also used for the hidden comparison picture).
/// A single tap is drawn as a dot, so Arabic dots count too.
void paintStrokes(Canvas canvas, List<Offset?> points, Color color, double width) {
  final paint = Paint()
    ..color = color
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true
    ..strokeWidth = width;

  for (int i = 0; i < points.length; i++) {
    final p = points[i];
    if (p == null) continue;
    final prevIsNull = i == 0 || points[i - 1] == null;
    final nextIsNull = i == points.length - 1 || points[i + 1] == null;
    if (prevIsNull && nextIsNull) {
      canvas.drawCircle(p, width / 2, paint);
    } else if (!nextIsNull) {
      canvas.drawLine(p, points[i + 1]!, paint);
    }
  }
}