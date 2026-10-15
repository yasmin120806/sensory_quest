import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

// ============================================================================
//  FEELINGS PLAYROOM  -  Autism-friendly game about identifying emotions
//  * Single Player Only
//  * Boy/Girl Selection
//  * Text-To-Speech (Reads questions and facts out loud)
//  * Certificate & Back to Home features included.
// ============================================================================

// ───────────────────────────── CONFIG ─────────────────────────────
const String kMascot = 'Buddy';
const String kFont = 'Nunito';
const List<String> kFontFallback = ['Comic Sans MS', 'Chalkboard SE', 'sans-serif'];

const Color kInk = Color(0xFF4A4A58);
const Color kPaper = Color(0xFFFFFAF0);
const Color kGreen = Color(0xFF8CCB9B);
const Color kGold = Color(0xFFF2C94C);
const Color kSkyBlue = Color(0xFFD3E8F8); // Added missing variable

enum Emotion { happy, sad, angry, surprised, scared, sleepy }

enum Reward { hat, badge, glasses, cape }

class OptionData {
  final String label;
  final Emotion face; // the picture shown on the answer button
  final bool correct;
  const OptionData(this.label, this.face, this.correct);
}

class StationData {
  final String title;
  final String question;
  final List<OptionData> options;
  final Reward reward;
  final String rewardLabel;
  final double x;
  final Color color;
  const StationData({
    required this.title,
    required this.question,
    required this.options,
    required this.reward,
    required this.rewardLabel,
    required this.x,
    required this.color,
  });
}

class GameConfig {
  static const String gameTitle = 'Feelings Playroom';
  static const String topic = 'Identifying Emotions';

  // ---- MASCOT COLORS ----
  static const Color skin = Color(0xFFF6D3B8);
  static const Color hair = Color(0xFF6B4A36);
  static const Color dress = Color(0xFFF2A0B4);
  static const Color shirt = Color(0xFF4A90E2); // Boy shirt color
  static const Color ribbon = Color(0xFF7FB7E6);

  static const double worldW = 2800;

  static const List<StationData> stations = [
    StationData(
      title: 'New Toy',
      question: 'You got a brand new toy! How do you feel?',
      options: [
        OptionData('Happy', Emotion.happy, true),
        OptionData('Sad', Emotion.sad, false),
        OptionData('Angry', Emotion.angry, false),
      ],
      reward: Reward.hat,
      rewardLabel: 'a party hat',
      x: 520,
      color: Color(0xFFF4B6C2),
    ),
    StationData(
      title: 'Dropped Ice Cream',
      question: 'You dropped your ice cream. How do you feel?',
      options: [
        OptionData('Happy', Emotion.happy, false),
        OptionData('Sad', Emotion.sad, true),
        OptionData('Sleepy', Emotion.sleepy, false),
      ],
      reward: Reward.badge,
      rewardLabel: 'a star badge',
      x: 1120,
      color: Color(0xFFA9D6E5),
    ),
    StationData(
      title: 'Surprise Party',
      question: 'Friends jump out and shout "Surprise!" How do you feel?',
      options: [
        OptionData('Surprised', Emotion.surprised, true),
        OptionData('Sleepy', Emotion.sleepy, false),
        OptionData('Sad', Emotion.sad, false),
      ],
      reward: Reward.glasses,
      rewardLabel: 'cool glasses',
      x: 1720,
      color: Color(0xFFB5E0B0),
    ),
    StationData(
      title: 'Toy Taken',
      question: 'Someone took your toy without asking. How do you feel?',
      options: [
        OptionData('Angry', Emotion.angry, true),
        OptionData('Happy', Emotion.happy, false),
        OptionData('Sleepy', Emotion.sleepy, false),
      ],
      reward: Reward.cape,
      rewardLabel: 'a magic cape',
      x: 2320,
      color: Color(0xFFE8CF8E),
    ),
  ];

  static const List<String> gentleMessages = [
    'Nice try! Have another look at the faces.',
    'Almost! You can try again.',
    'Good thinking! Look at the faces once more.',
  ];
}

// ───────────────────────────── AUDIO & VOICE ─────────────────────────────
class Sfx {
  static bool muted = false;
  static void _tick() {
    if (muted) return;
    try { SystemSound.play(SystemSoundType.click); } catch (_) {}
  }
  static void correct() {
    _tick();
    Future.delayed(const Duration(milliseconds: 150), _tick);
    Future.delayed(const Duration(milliseconds: 300), _tick);
  }
  static void gentle() => _tick();
}

class Voice {
  static final FlutterTts tts = FlutterTts();
  static bool initialized = false;

  static Future<void> init() async {
    if (initialized) return;
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.45);
    await tts.setPitch(1.0);
    initialized = true;
  }

  static Future<void> speak(String text) async {
    if (Sfx.muted) return;
    await tts.speak(text);
  }

  static Future<void> stop() async {
    await tts.stop();
  }
}

// ───────────────────────────── MODELS ─────────────────────────────
class StudentResult {
  final String name;
  final List<int> attempts = List<int>.filled(GameConfig.stations.length, 0);
  final List<bool> correct = List<bool>.filled(GameConfig.stations.length, false);
  final List<bool> firstTry = List<bool>.filled(GameConfig.stations.length, false);
  bool endedEarly = false;
  StudentResult(this.name);
  int get stars => correct.where((c) => c).length;
}

class GameState extends ChangeNotifier {
  double px = 140, py = 490, camX = 0, vw = 400, walkT = 0;
  bool facingRight = true, moving = false;
  bool isBoy = false; // Added Boy/Girl logic
  final List<bool> done = List<bool>.filled(GameConfig.stations.length, false);
  void repaint() => notifyListeners();
}

enum Dir { left, right, up, down }

// ───────────────────────────── APP ─────────────────────────────
class FeelingsApp extends StatelessWidget {
  const FeelingsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameConfig.gameTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF8CCB9B),
        scaffoldBackgroundColor: kPaper,
        fontFamily: kFont,
        fontFamilyFallback: kFontFallback,
      ),
      home: const GameRoot(),
    );
  }
}

enum Stage { start, play, results }

class GameRoot extends StatefulWidget {
  const GameRoot({super.key});
  @override
  State<GameRoot> createState() => _GameRootState();
}

class _GameRootState extends State<GameRoot> {
  Stage stage = Stage.start;
  StudentResult? current;
  bool _isBoy = false;

  @override
  void initState() {
    super.initState();
    Voice.init();
  }

  void _start(String name, bool isBoy) {
    setState(() {
      _isBoy = isBoy;
      current = StudentResult(name);
      stage = Stage.play;
    });
    Voice.speak("Welcome $name! Let's play the feelings game. Walk to the circles and press pick!");
  }

  void _finish(bool early) {
    if (current == null) return;
    current!.endedEarly = early;
    setState(() {
      stage = Stage.results;
    });
    Voice.speak("Great job, ${current!.name}! You have finished the game.");
  }

  void _home() => setState(() => stage = Stage.start);

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (stage) {
      case Stage.start:
        body = StartScreen(onStart: _start);
        break;
      case Stage.play:
        body = GameScreen(
          result: current!,
          isBoy: _isBoy,
          onFinish: _finish,
        );
        break;
      case Stage.results:
        body = ResultsScreen(
          result: current!,
          isBoy: _isBoy,
          onHome: _home,
        );
        break;
    }
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: body),
        // Always-visible MUTE button
        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Sfx.muted ? const Color(0xFFE0E0E0) : const Color(0xFFBFE3F5),
                shape: const CircleBorder(side: BorderSide(color: kInk, width: 2)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    setState(() {
                      Sfx.muted = !Sfx.muted;
                      if (Sfx.muted) Voice.stop();
                    });
                  },
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: Icon(Sfx.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, size: 34, color: kInk),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────────── START SCREEN ─────────────────────────────
class StartScreen extends StatefulWidget {
  final void Function(String name, bool isBoy) onStart;
  const StartScreen({super.key, required this.onStart});
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final _nameCtl = TextEditingController();
  bool _isBoy = false;
  String? error;

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  void _go() {
    final n = _nameCtl.text.trim();
    if (n.isEmpty) {
      setState(() => error = 'Please enter your full name');
      return;
    }
    widget.onStart(n, _isBoy);
  }

  Widget _charButton(String label, IconData icon, bool isBoyVal) {
    bool selected = _isBoy == isBoyVal;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isBoy = isBoyVal),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 90,
          decoration: BoxDecoration(
            color: selected ? (isBoyVal ? kSkyBlue : const Color(0xFFF7B8CF)) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? kInk : const Color(0x33000000), width: selected ? 4 : 2),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 36, color: kInk),
            const SizedBox(height: 4),
            FittedBox(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kInk))),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3DC), Color(0xFFDDEFE6)])),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 70, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox(width: 64, height: 64, child: FaceIcon(emotion: Emotion.happy, size: 64)),
                  SizedBox(width: 8),
                  SizedBox(width: 64, height: 64, child: FaceIcon(emotion: Emotion.surprised, size: 64)),
                  SizedBox(width: 8),
                  SizedBox(width: 64, height: 64, child: FaceIcon(emotion: Emotion.sad, size: 64)),
                ]),
                const SizedBox(height: 10),
                const FittedBox(child: Text(GameConfig.gameTitle, style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: kInk))),
                const SizedBox(height: 4),
                const Text('Topic: ${GameConfig.topic}', style: TextStyle(fontSize: 18, color: kInk, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),

                // Character Selection
                const Text('Choose your character:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kInk)),
                const SizedBox(height: 10),
                Row(children: [
                  _charButton('Girl', Icons.face_3, false),
                  const SizedBox(width: 12),
                  _charButton('Boy', Icons.face, true),
                ]),
                const SizedBox(height: 24),

                // Name Input
                TextField(
                  controller: _nameCtl,
                  maxLength: 40,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'Enter your full name',
                    errorText: error,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: kInk, width: 3)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: kInk, width: 3)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Color(0xFF6FA3DC), width: 4)),
                  ),
                  onChanged: (_) {
                    if (error != null) setState(() => error = null);
                  },
                ),
                const SizedBox(height: 24),

                // Start Button
                SizedBox(
                  width: double.infinity,
                  height: 72,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: kGreen, foregroundColor: kInk, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
                    onPressed: _go,
                    icon: const Icon(Icons.play_arrow_rounded, size: 40),
                    label: const Text('Start Playing', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),

                // EXIT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade800,
                        side: BorderSide(color: Colors.red.shade800, width: 3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.exit_to_app_rounded, size: 30),
                    label: const Text('Exit to App', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── GAME SCREEN ─────────────────────────────
class GameScreen extends StatefulWidget {
  final StudentResult result;
  final bool isBoy;
  final void Function(bool early) onFinish;
  const GameScreen({super.key, required this.result, required this.isBoy, required this.onFinish});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final GameState gs;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final Set<Dir> _held = {};
  final Set<LogicalKeyboardKey> _keys = {};
  final List<bool> _armed = List<bool>.filled(GameConfig.stations.length, true);
  final FocusNode _focus = FocusNode();
  int? quizIdx;
  bool allDone = false;
  bool _paused = false;
  Timer? _doneTimer;

  static const double speed = 250;

  @override
  void initState() {
    super.initState();
    gs = GameState();
    gs.isBoy = widget.isBoy; // Set the chosen character!
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _doneTimer?.cancel();
    _focus.dispose();
    gs.dispose();
    super.dispose();
  }

  bool get _canMove => quizIdx == null && !_paused && !allDone;

  bool _blocked(double x, double y) {
    if (x < 40 || x > GameConfig.worldW - 40 || y < 360 || y > 570) return true;
    final foot = Rect.fromCenter(center: Offset(x, y), width: 40, height: 14);
    for (final s in GameConfig.stations) {
      if (foot.overlaps(Rect.fromLTWH(s.x - 78, 350, 156, 70))) return true;
    }
    return false;
  }

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05).toDouble();
    _last = elapsed;
    double dx = 0, dy = 0;
    if (_canMove) {
      final l = _held.contains(Dir.left) || _keys.contains(LogicalKeyboardKey.arrowLeft) || _keys.contains(LogicalKeyboardKey.keyA);
      final r = _held.contains(Dir.right) || _keys.contains(LogicalKeyboardKey.arrowRight) || _keys.contains(LogicalKeyboardKey.keyD);
      final u = _held.contains(Dir.up) || _keys.contains(LogicalKeyboardKey.arrowUp) || _keys.contains(LogicalKeyboardKey.keyW);
      final d = _held.contains(Dir.down) || _keys.contains(LogicalKeyboardKey.arrowDown) || _keys.contains(LogicalKeyboardKey.keyS);
      dx = (r ? 1.0 : 0.0) - (l ? 1.0 : 0.0);
      dy = (d ? 1.0 : 0.0) - (u ? 1.0 : 0.0);
    }
    if (dx != 0 || dy != 0) {
      final len = math.sqrt(dx * dx + dy * dy);
      dx /= len;
      dy /= len;
      final step = speed * dt;
      final nx = gs.px + dx * step;
      if (!_blocked(nx, gs.py)) gs.px = nx;
      final ny = gs.py + dy * step * 0.8;
      if (!_blocked(gs.px, ny)) gs.py = ny;
      gs.moving = true;
      gs.walkT += dt;
      if (dx != 0) gs.facingRight = dx > 0;
    } else {
      gs.moving = false;
    }
    final maxCam = math.max(0.0, GameConfig.worldW - gs.vw);
    final target = (gs.px - gs.vw / 2).clamp(0.0, maxCam).toDouble();
    gs.camX += (target - gs.camX) * math.min(1.0, dt * 4);

    for (var i = 0; i < GameConfig.stations.length; i++) {
      final s = GameConfig.stations[i];
      final inside = (gs.px - s.x).abs() < 95 && gs.py >= 425 && gs.py <= 505;
      if (!inside) {
        _armed[i] = true;
      } else if (_armed[i] && !gs.done[i] && quizIdx == null && _canMove) {
        _armed[i] = false;
        _held.clear();
        _keys.clear();
        _openQuiz(i);
      }
    }
    gs.repaint();
  }

  void _openQuiz(int i) {
    setState(() => quizIdx = i);
    Voice.speak(GameConfig.stations[i].question); // Reads question aloud
  }

  void _attempt(int i) {
    widget.result.attempts[i]++;
  }

  void _correct(int i) {
    if (!mounted) return;
    final r = widget.result;
    r.correct[i] = true;
    r.firstTry[i] = r.attempts[i] == 1;
    gs.done[i] = true;
    setState(() => quizIdx = null);
    _focus.requestFocus();

    Voice.speak("Great job! You earned ${GameConfig.stations[i].rewardLabel}!"); // Reads reward aloud

    if (gs.done.every((d) => d)) {
      _doneTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => allDone = true);
      });
    }
  }

  void _closeQuiz() {
    setState(() => quizIdx = null);
    _focus.requestFocus();
    Voice.stop();
  }

  Future<void> _confirmEnd() async {
    _held.clear();
    _keys.clear();
    _paused = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End early?'),
        content: const Text('The stars collected so far will be saved.', style: TextStyle(fontSize: 18)),
        actions: [
          TextButton(style: TextButton.styleFrom(minimumSize: const Size(64, 52)), onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep playing', style: TextStyle(fontSize: 18))),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(64, 52)), onPressed: () => Navigator.pop(ctx, true), child: const Text('End now', style: TextStyle(fontSize: 18))),
        ],
      ),
    );
    if (!mounted) return;
    _paused = false;
    if (ok == true) {
      widget.onFinish(true);
    } else {
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onFocusChange: (f) {
        if (!f) _keys.clear();
      },
      onKeyEvent: (node, e) {
        final k = e.logicalKey;
        final isMove = {
          LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD,
          LogicalKeyboardKey.keyW, LogicalKeyboardKey.keyS,
        }.contains(k);
        if (!isMove) return KeyEventResult.ignored;
        if (e is KeyDownEvent) _keys.add(k);
        if (e is KeyUpEvent) _keys.remove(k);
        return KeyEventResult.handled;
      },
      child: Container(
        color: kPaper,
        child: Column(children: [
          SafeArea(bottom: false, child: _hud()),
          Expanded(
            child: LayoutBuilder(builder: (ctx, c) {
              final scale = c.maxHeight / 500;
              gs.vw = c.maxWidth / scale;
              return ClipRect(
                child: Stack(children: [
                  Positioned.fill(child: CustomPaint(painter: WorldPainter(gs))),

                  // QUIZ OVERLAY
                  if (quizIdx != null)
                    Positioned.fill(
                      child: Container(
                        color: const Color(0x66FFFFFF),
                        child: Center(
                          child: SingleChildScrollView(
                            child: QuizCard(
                              key: ValueKey('quiz$quizIdx'),
                              station: GameConfig.stations[quizIdx!],
                              number: quizIdx! + 1,
                              onAttempt: () => _attempt(quizIdx!),
                              onCorrect: () => _correct(quizIdx!),
                              onClose: _closeQuiz,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // FINISHED OVERLAY
                  if (allDone)
                    Positioned.fill(
                      child: Container(
                        color: const Color(0x88FFFFFF),
                        child: Center(
                          child: Container(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(color: kPaper, borderRadius: BorderRadius.circular(28), border: Border.all(color: kGold, width: 5)),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.star_rounded, size: 70, color: kGold),
                              const Text('You did it!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: kInk)),
                              const SizedBox(height: 14),
                              SizedBox(
                                height: 64,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(backgroundColor: kGreen, foregroundColor: kInk),
                                  onPressed: () => widget.onFinish(false),
                                  icon: const Icon(Icons.arrow_forward_rounded, size: 30),
                                  label: const Text('See my stars', style: TextStyle(fontSize: 22)),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                ]),
              );
            }),
          ),
          SafeArea(top: false, child: _controls()),
        ]),
      ),
    );
  }

  Widget _hud() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _confirmEnd,
                  icon: const Icon(Icons.flag_rounded),
                  label: const Text('End Early'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52), foregroundColor: kInk, backgroundColor: Colors.white70, side: const BorderSide(color: kInk, width: 2)),
                ),
                const SizedBox(width: 10),
                Text(widget.result.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kInk)),
                const SizedBox(width: 10),
                for (var i = 0; i < GameConfig.stations.length; i++)
                  Icon(Icons.star_rounded, size: 28, color: gs.done[i] ? kGold : const Color(0x22000000)),
              ],
            ),

            // EXIT BUTTON
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.exit_to_app_rounded),
              label: const Text('Exit'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52), foregroundColor: Colors.red.shade800, backgroundColor: Colors.white70, side: BorderSide(color: Colors.red.shade800, width: 2)),
            ),
          ]),
    );
  }

  Widget _arrow(Dir d, IconData icon, double size) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _held.add(d),
      onPointerUp: (_) => _held.remove(d),
      onPointerCancel: (_) => _held.remove(d),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: const Color(0xFFBFE3F5), borderRadius: BorderRadius.circular(22), border: Border.all(color: kInk, width: 3)),
        child: Icon(icon, size: size * 0.6, color: kInk),
      ),
    );
  }

  Widget _controls() {
    return LayoutBuilder(builder: (ctx, c) {
      final b = ((c.maxWidth - 64) / 4).clamp(56.0, 84.0).toDouble();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [_arrow(Dir.left, Icons.arrow_back_rounded, b), const SizedBox(width: 12), _arrow(Dir.right, Icons.arrow_forward_rounded, b)]),
          Row(children: [_arrow(Dir.up, Icons.arrow_upward_rounded, b), const SizedBox(width: 12), _arrow(Dir.down, Icons.arrow_downward_rounded, b)]),
        ]),
      );
    });
  }
}

// ───────────────────────────── QUIZ CARD ─────────────────────────────
class QuizCard extends StatefulWidget {
  final StationData station;
  final int number;
  final VoidCallback onAttempt, onCorrect, onClose;
  const QuizCard({super.key, required this.station, required this.number, required this.onAttempt, required this.onCorrect, required this.onClose});
  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> {
  final Set<int> _dimmed = {};
  bool _solved = false;
  String? _message;
  int _tries = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tap(int i) {
    if (_solved || _dimmed.contains(i)) return;
    widget.onAttempt();
    final o = widget.station.options[i];
    if (o.correct) {
      Sfx.correct();
      setState(() => _solved = true);
      _timer = Timer(const Duration(seconds: 1), widget.onCorrect);
    } else {
      Sfx.gentle();
      setState(() {
        _dimmed.add(i);
        _message = GameConfig.gentleMessages[_tries % GameConfig.gentleMessages.length];
        _tries++;
      });
      Voice.speak("Oops. " + _message!); // Reads incorrect feedback out loud
    }
  }

  Widget _option(int i, double size) {
    final o = widget.station.options[i];
    final dim = _dimmed.contains(i);
    final win = _solved && o.correct;
    final hide = _solved && !o.correct;
    return GestureDetector(
      onTap: () => _tap(i),
      child: AnimatedOpacity(
        opacity: dim ? 0.2 : (hide ? 0.35 : 1),
        duration: const Duration(milliseconds: 400),
        child: AnimatedScale(
          scale: win ? 1.08 : 1,
          duration: const Duration(milliseconds: 300),
          child: Container(
            width: size,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: win ? kGreen : const Color(0x22000000), width: win ? 5 : 2)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              FaceIcon(emotion: o.face, size: size - 22),
              const SizedBox(height: 4),
              FittedBox(child: Text(o.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kInk))),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _msg() {
    if (_solved) {
      return Row(key: const ValueKey('ok'), mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.star_rounded, color: kGold, size: 34),
        const SizedBox(width: 6),
        Flexible(child: Text('Great job! You got ${widget.station.rewardLabel}!', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF3F8F5A)))),
      ]);
    }
    if (_message != null) {
      return Text(_message!, key: ValueKey('m$_tries'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, color: kInk));
    }
    return const SizedBox(key: ValueKey('empty'), height: 28);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Container(
      constraints: const BoxConstraints(maxWidth: 640),
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: s.color, width: 6),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          CircleAvatar(radius: 22, backgroundColor: s.color, child: Text('${widget.number}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kInk))),
          const SizedBox(width: 10),
          Expanded(child: Text(s.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kInk))),
          if (!_solved)
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 52), foregroundColor: kInk),
              onPressed: widget.onClose,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back', style: TextStyle(fontSize: 17)),
            ),
        ]),
        const SizedBox(height: 10),
        Text(s.question, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: kInk)),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (ctx, c) {
          final size = ((c.maxWidth - 24) / 3).clamp(72.0, 160.0).toDouble();
          return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < s.options.length; i++) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _option(i, size)),
          ]);
        }),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: _msg())),
        ),
      ]),
    );
  }
}

// ───────────────────────────── RESULTS SCREEN ─────────────────────────────
class ResultsScreen extends StatelessWidget {
  final StudentResult result;
  final bool isBoy;
  final VoidCallback onHome;
  const ResultsScreen({super.key, required this.result, required this.isBoy, required this.onHome});

  void _showCertificate(BuildContext context) {
    Voice.speak("Here is your certificate, ${result.name}!");
    showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            width: 800,
            height: 520,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFF8C5E3F), width: 8),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF8C5E3F), width: 3),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Text("Certificate", style: TextStyle(fontSize: 58, fontWeight: FontWeight.w900, color: Color(0xFF5A3B28))),
                  const Text("Well done!", style: TextStyle(fontSize: 28, color: Color(0xFF5A3B28))),
                  Text(result.name, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Color(0xFF5A3B28))),
                  Text("Emotions Learned: ${result.stars}/${GameConfig.stations.length}. Great job!", style: const TextStyle(fontSize: 22, color: Color(0xFF5A3B28))),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      FaceIcon(emotion: Emotion.happy, size: 70),
                      FaceIcon(emotion: Emotion.surprised, size: 70),
                      FaceIcon(emotion: Emotion.sad, size: 70),
                      FaceIcon(emotion: Emotion.angry, size: 70),
                    ],
                  ),
                  Text("${DateTime.now().month}/${DateTime.now().day}/${DateTime.now().year}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF5A3B28))),
                ],
              ),
            ),
          ),
        )
    );
  }

  @override
  Widget build(BuildContext context) {
    final bigShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));
    const bigSize = Size(double.infinity, 68);
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3DC), Color(0xFFDDEFE6)])),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 70, 20, 24), children: [
              Text(result.endedEarly ? 'Good effort, ${result.name}!' : 'Well done, ${result.name}!', textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: kInk)),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < GameConfig.stations.length; i++) Icon(Icons.star_rounded, size: 48, color: result.correct[i] ? kGold : const Color(0x22000000)),
              ]),
              if (result.endedEarly) const Padding(padding: EdgeInsets.only(top: 4), child: Text('(Ended early. Partial results saved.)', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: kInk))),
              const SizedBox(height: 14),
              for (var i = 0; i < GameConfig.stations.length; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: GameConfig.stations[i].color, width: 3)),
                  child: Row(children: [
                    Icon(result.correct[i] ? Icons.check_circle_rounded : Icons.hourglass_empty_rounded, color: result.correct[i] ? const Color(0xFF3F8F5A) : Colors.black38),
                    const SizedBox(width: 10),
                    Expanded(child: Text('${i + 1}. ${GameConfig.stations[i].title}', style: const TextStyle(fontSize: 17, color: kInk))),
                    Text('Tries: ${result.attempts[i]}', style: const TextStyle(fontSize: 16, color: kInk)),
                    const SizedBox(width: 8),
                    Icon(Icons.star_rounded, color: result.firstTry[i] ? kGold : const Color(0x11000000)),
                  ]),
                ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: bigSize, shape: bigShape, backgroundColor: const Color(0xFFCDEBD3), foregroundColor: kInk),
                      onPressed: () => _showCertificate(context),
                      icon: const Icon(Icons.card_membership_rounded, size: 30),
                      label: const Text('Certificate', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: bigSize, shape: bigShape, backgroundColor: kGreen, foregroundColor: kInk),
                      onPressed: onHome,
                      icon: const Icon(Icons.replay_rounded, size: 30),
                      label: const Text('Play again', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: bigSize, shape: bigShape, foregroundColor: Colors.red.shade800, side: BorderSide(color: Colors.red.shade800, width: 3)),
                onPressed: () => Navigator.of(context).pop(), // Exits to app home screen
                icon: const Icon(Icons.exit_to_app_rounded, size: 28),
                label: const Text('Exit to App', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── FACES (answer pictures) ─────────────────────────────
Color emotionColor(Emotion e) {
  switch (e) {
    case Emotion.happy:
      return const Color(0xFFF8E08E);
    case Emotion.sad:
      return const Color(0xFFBCD8EE);
    case Emotion.angry:
      return const Color(0xFFF2B3A6);
    case Emotion.surprised:
      return const Color(0xFFD9C8EE);
    case Emotion.scared:
      return const Color(0xFFBFE3D0);
    case Emotion.sleepy:
      return const Color(0xFFE6D5C3);
  }
}

Color shade(Color c, double d) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + d).clamp(0.0, 1.0).toDouble()).toColor();
}

class FaceIcon extends StatelessWidget {
  final Emotion emotion;
  final double size;
  const FaceIcon({super.key, required this.emotion, required this.size});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: FacePainter(emotion));
}

class FacePainter extends CustomPainter {
  final Emotion e;
  FacePainter(this.e);

  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2;
    final o = Offset(r, r);
    final base = emotionColor(e);
    c.drawCircle(
      o,
      r * 0.94,
      Paint()..shader = RadialGradient(center: const Alignment(-0.3, -0.4), colors: [shade(base, 0.1), base]).createShader(Rect.fromCircle(center: o, radius: r)),
    );
    c.drawCircle(o, r * 0.94, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.06..color = const Color(0xAA4A4A58));
    final ink = Paint()..color = kInk..style = PaintingStyle.stroke..strokeWidth = r * 0.07..strokeCap = StrokeCap.round;
    final dot = Paint()..color = kInk;
    final blue = Paint()..color = const Color(0xAA7FB7E6);
    Offset p(double x, double y) => Offset(r + x * r, r + y * r);
    void cheeks() {
      final ch = Paint()..color = const Color(0x55F29CA8);
      c.drawCircle(p(-0.58, 0.18), r * 0.13, ch);
      c.drawCircle(p(0.58, 0.18), r * 0.13, ch);
    }

    switch (e) {
      case Emotion.happy:
        c.drawCircle(p(-0.35, -0.2), r * 0.09, dot);
        c.drawCircle(p(0.35, -0.2), r * 0.09, dot);
        c.drawArc(Rect.fromCenter(center: p(0, 0.12), width: r * 1.0, height: r * 0.8), 0.15 * math.pi, 0.7 * math.pi, false, ink);
        cheeks();
        break;
      case Emotion.sad:
        c.drawLine(p(-0.6, -0.38), p(-0.2, -0.52), ink);
        c.drawLine(p(0.6, -0.38), p(0.2, -0.52), ink);
        c.drawCircle(p(-0.35, -0.15), r * 0.09, dot);
        c.drawCircle(p(0.35, -0.15), r * 0.09, dot);
        c.drawOval(Rect.fromCenter(center: p(-0.38, 0.14), width: r * 0.12, height: r * 0.2), blue);
        c.drawArc(Rect.fromCenter(center: p(0, 0.62), width: r * 0.9, height: r * 0.6), 1.15 * math.pi, 0.7 * math.pi, false, ink);
        break;
      case Emotion.angry:
        c.drawLine(p(-0.62, -0.52), p(-0.15, -0.3), ink);
        c.drawLine(p(0.62, -0.52), p(0.15, -0.3), ink);
        c.drawCircle(p(-0.35, -0.1), r * 0.09, dot);
        c.drawCircle(p(0.35, -0.1), r * 0.09, dot);
        c.drawArc(Rect.fromCenter(center: p(0, 0.58), width: r * 0.6, height: r * 0.35), 1.1 * math.pi, 0.8 * math.pi, false, ink);
        cheeks();
        break;
      case Emotion.surprised:
        c.drawArc(Rect.fromCenter(center: p(-0.35, -0.5), width: r * 0.4, height: r * 0.25), 1.1 * math.pi, 0.8 * math.pi, false, ink);
        c.drawArc(Rect.fromCenter(center: p(0.35, -0.5), width: r * 0.4, height: r * 0.25), 1.1 * math.pi, 0.8 * math.pi, false, ink);
        c.drawCircle(p(-0.35, -0.15), r * 0.11, dot);
        c.drawCircle(p(0.35, -0.15), r * 0.11, dot);
        final mouth = Rect.fromCenter(center: p(0, 0.4), width: r * 0.3, height: r * 0.42);
        c.drawOval(mouth, Paint()..color = const Color(0x88B8695F));
        c.drawOval(mouth, ink);
        break;
      case Emotion.scared:
        c.drawLine(p(-0.62, -0.45), p(-0.2, -0.58), ink);
        c.drawLine(p(0.62, -0.45), p(0.2, -0.58), ink);
        for (final x in [-0.35, 0.35]) {
          c.drawCircle(p(x, -0.15), r * 0.17, Paint()..color = Colors.white);
          c.drawCircle(p(x, -0.15), r * 0.17, ink);
          c.drawCircle(p(x, -0.15), r * 0.06, dot);
        }
        final z = Path()
          ..moveTo(p(-0.3, 0.5).dx, p(-0.3, 0.5).dy)
          ..lineTo(p(-0.15, 0.4).dx, p(-0.15, 0.4).dy)
          ..lineTo(p(0, 0.5).dx, p(0, 0.5).dy)
          ..lineTo(p(0.15, 0.4).dx, p(0.15, 0.4).dy)
          ..lineTo(p(0.3, 0.5).dx, p(0.3, 0.5).dy);
        c.drawPath(z, ink);
        c.drawOval(Rect.fromCenter(center: p(0.7, -0.3), width: r * 0.12, height: r * 0.2), blue);
        break;
      case Emotion.sleepy:
        c.drawArc(Rect.fromCenter(center: p(-0.35, -0.1), width: r * 0.4, height: r * 0.25), 0.1 * math.pi, 0.8 * math.pi, false, ink);
        c.drawArc(Rect.fromCenter(center: p(0.35, -0.1), width: r * 0.4, height: r * 0.25), 0.1 * math.pi, 0.8 * math.pi, false, ink);
        c.drawCircle(p(0, 0.42), r * 0.08, ink);
        cheeks();
        final tp = TextPainter(text: TextSpan(text: 'z', style: TextStyle(fontSize: r * 0.4, color: kInk, fontWeight: FontWeight.bold)), textDirection: TextDirection.ltr)..layout();
        tp.paint(c, p(0.52, -0.82));
        break;
    }
  }

  @override
  bool shouldRepaint(FacePainter o) => o.e != e;
}

// ───────────────────────────── WORLD PAINTER (2.5D playroom) ─────────────────────────────
void hatch(Canvas c, Rect r, Color col) {
  c.save();
  c.clipRect(r);
  final p = Paint()..color = col..strokeWidth = 1.1;
  for (double x = r.left - r.height; x < r.right; x += 9) {
    c.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), p);
  }
  c.restore();
}

class WorldPainter extends CustomPainter {
  final GameState g;
  WorldPainter(this.g) : super(repaint: g);

  @override
  void paint(Canvas c, Size size) {
    final scale = size.height / 500;
    c.save();
    c.scale(scale);
    c.translate(-g.camX, -100);
    final x0 = g.camX, x1 = g.camX + size.width / scale;
    _room(c, x0, x1);
    for (var i = 0; i < GameConfig.stations.length; i++) {
      final s = GameConfig.stations[i];
      if (s.x + 150 < x0 || s.x - 150 > x1) continue;
      _station(c, i, s, g.done[i]);
    }
    _character(c);
    c.restore();
  }

  void _text(Canvas c, String s, Offset center, double size, Color col) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size, color: col, fontWeight: FontWeight.bold, fontFamily: kFont, fontFamilyFallback: kFontFallback)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _room(Canvas c, double x0, double x1) {
    const w = GameConfig.worldW;
    const wallRect = Rect.fromLTRB(0, 0, w, 330);
    c.drawRect(wallRect, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3DC), Color(0xFFFCE3CF)]).createShader(wallRect));
    final start = (x0 / 70).floor() * 70.0;
    for (double x = start; x < x1 + 70; x += 70) {
      for (var row = 0; row < 4; row++) {
        final px = x + (row.isOdd ? 35 : 0);
        c.drawCircle(Offset(px, 150 + row * 45.0), 5, Paint()..color = (row.isEven ? const Color(0x33F29CA8) : const Color(0x337FB7E6)));
      }
    }
    const dado = Rect.fromLTRB(0, 296, w, 332);
    c.drawRect(dado, Paint()..color = const Color(0xFFF0D3B5));
    hatch(c, Rect.fromLTRB(x0, 296, x1, 332), const Color(0x22A0724A));
    const floorRect = Rect.fromLTRB(0, 332, w, 600);
    c.drawRect(floorRect, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEBCFA9), Color(0xFFDDB98B)]).createShader(floorRect));
    final seam = Paint()..color = const Color(0x22906030)..strokeWidth = 1.5;
    for (var k = 0; k < 8; k++) {
      final y = 332 + k * 34.0;
      c.drawLine(Offset(x0, y), Offset(x1, y), seam);
      final sx = (x0 / 120).floor() * 120.0;
      for (double x = sx; x < x1 + 120; x += 120) {
        final xx = x + (k.isOdd ? 60 : 0);
        c.drawLine(Offset(xx, y), Offset(xx, y + 34), seam);
      }
    }
    for (var k = 0; k < 5; k++) {
      final wx = 260 + 640.0 * k;
      if (wx + 160 < x0 || wx > x1) continue;
      final r = Rect.fromLTWH(wx, 120, 150, 130);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCDEBFA), Color(0xFFEAF6FB)]).createShader(r));
      final frame = Paint()..color = const Color(0xFFFFFFFF)..style = PaintingStyle.stroke..strokeWidth = 8;
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), frame);
      final thin = Paint()..color = const Color(0xFFFFFFFF)..style = PaintingStyle.stroke..strokeWidth = 5;
      c.drawLine(Offset(wx + 75, 120), Offset(wx + 75, 250), thin);
      c.drawLine(Offset(wx, 185), Offset(wx + 150, 185), thin);
      c.drawCircle(Offset(wx + 110, 160), 16, Paint()..color = const Color(0x88F8E08E));
    }
    const cols = [Color(0xFFF4B6C2), Color(0xFFA9D6E5), Color(0xFFB5E0B0), Color(0xFFE8CF8E)];
    for (double sx = 0; sx < w; sx += 400) {
      if (sx + 400 < x0 || sx > x1) continue;
      final a = Offset(sx, 108), cc = Offset(sx + 200, 168), b = Offset(sx + 400, 108);
      final path = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(cc.dx, cc.dy, b.dx, b.dy);
      c.drawPath(path, Paint()..color = const Color(0xFF8A7A6A)..style = PaintingStyle.stroke..strokeWidth = 2);
      for (var i = 1; i <= 5; i++) {
        final t = i / 6;
        final px = (1 - t) * (1 - t) * a.dx + 2 * (1 - t) * t * cc.dx + t * t * b.dx;
        final py = (1 - t) * (1 - t) * a.dy + 2 * (1 - t) * t * cc.dy + t * t * b.dy;
        final tri = Path()..moveTo(px - 14, py)..lineTo(px + 14, py)..lineTo(px, py + 30)..close();
        c.drawPath(tri, Paint()..color = cols[i % cols.length]);
      }
    }
    const blocks = [Offset(300, 545), Offset(830, 530), Offset(1420, 548), Offset(2020, 535), Offset(2580, 545)];
    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (b.dx < x0 - 40 || b.dx > x1 + 40) continue;
      final col = cols[i % cols.length];
      c.drawRect(Rect.fromLTWH(b.dx, b.dy, 28, 24), Paint()..color = col);
      c.drawPath(Path()..moveTo(b.dx, b.dy)..lineTo(b.dx + 8, b.dy - 8)..lineTo(b.dx + 36, b.dy - 8)..lineTo(b.dx + 28, b.dy)..close(), Paint()..color = shade(col, 0.1));
      c.drawPath(Path()..moveTo(b.dx + 28, b.dy)..lineTo(b.dx + 36, b.dy - 8)..lineTo(b.dx + 36, b.dy + 16)..lineTo(b.dx + 28, b.dy + 24)..close(), Paint()..color = shade(col, -0.1));
    }
  }

  void _station(Canvas c, int i, StationData s, bool done) {
    final x = s.x;
    c.drawOval(Rect.fromCenter(center: Offset(x, 468), width: 230, height: 84), Paint()..color = s.color.withAlpha(done ? 70 : 140));
    c.drawOval(Rect.fromCenter(center: Offset(x, 468), width: 230, height: 84), Paint()..color = shade(s.color, -0.15).withAlpha(150)..style = PaintingStyle.stroke..strokeWidth = 3);
    final front = Rect.fromLTWH(x - 70, 330, 140, 90);
    c.drawRect(front, Paint()..color = s.color);
    hatch(c, front, const Color(0x2255443A));
    c.drawPath(Path()..moveTo(x - 70, 330)..lineTo(x - 50, 312)..lineTo(x + 90, 312)..lineTo(x + 70, 330)..close(), Paint()..color = shade(s.color, 0.12));
    c.drawPath(Path()..moveTo(x + 70, 330)..lineTo(x + 90, 312)..lineTo(x + 90, 402)..lineTo(x + 70, 420)..close(), Paint()..color = shade(s.color, -0.12));
    final edge = Paint()..color = const Color(0x554A4A58)..style = PaintingStyle.stroke..strokeWidth = 2;
    c.drawRect(front, edge);
    const pc = [Color(0xFFF29CA8), Color(0xFF7FB7E6), Color(0xFFF2C94C)];
    c.drawCircle(Offset(x - 40, 302), 13, Paint()..color = pc[i % 3]);
    c.drawRect(Rect.fromLTWH(x - 8, 292, 26, 24), Paint()..color = pc[(i + 1) % 3]);
    c.drawPath(Path()..moveTo(x + 32, 314)..lineTo(x + 48, 314)..lineTo(x + 40, 292)..close(), Paint()..color = pc[(i + 2) % 3]);
    c.drawRect(Rect.fromLTWH(x - 4, 262, 8, 50), Paint()..color = const Color(0xFF9A7B5C));
    final board = RRect.fromRectAndRadius(Rect.fromLTWH(x - 48, 168, 96, 96), const Radius.circular(18));
    c.drawRRect(board, Paint()..color = kPaper);
    c.drawRRect(board, Paint()..color = shade(s.color, -0.15)..style = PaintingStyle.stroke..strokeWidth = 5);
    if (done) {
      final ck = Path()..moveTo(x - 22, 218)..lineTo(x - 6, 236)..lineTo(x + 24, 198);
      c.drawPath(ck, Paint()..color = const Color(0xFF3F8F5A)..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    } else {
      _text(c, '${i + 1}', Offset(x, 206), 54, kInk);
      _text(c, '?', Offset(x + 34, 186), 22, shade(s.color, -0.25));
    }
  }

  void _character(Canvas c) {
    final x = g.px, y = g.py;
    final t = g.walkT * 11;
    final swing = g.moving ? math.sin(t) : 0.0;
    final bob = g.moving ? -math.sin(t * 2).abs() * 3.0 : 0.0;

    c.save();
    c.translate(x, y);
    if (!g.facingRight) c.scale(-1, 1);
    c.translate(0, bob);

    final skin = Paint()..color = GameConfig.skin;
    final hair = Paint()..color = g.isBoy ? const Color(0xFF4A3B32) : GameConfig.hair;
    final ink = Paint()..color = kInk..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round;

    c.drawOval(Rect.fromCenter(center: const Offset(0, 3), width: 54, height: 15), Paint()..color = const Color(0x33000000));

    final leg = Paint()..color = GameConfig.skin..strokeWidth = 8..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(-8, -28), Offset(-8 + swing * 8, -5), leg);
    c.drawLine(const Offset(8, -28), Offset(8 - swing * 8, -5), leg);

    final shoe = Paint()..color = const Color(0xFF7FB7E6);
    c.drawOval(Rect.fromCenter(center: Offset(-8 + swing * 8 + 3, -3), width: 17, height: 9), shoe);
    c.drawOval(Rect.fromCenter(center: Offset(8 - swing * 8 + 3, -3), width: 17, height: 9), shoe);

    final arm = Paint()..color = GameConfig.skin..strokeWidth = 7..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(-16, -70), Offset(-25, -46 - swing * 5), arm);
    c.drawLine(const Offset(16, -70), Offset(25, -46 + swing * 5), arm);

    if (g.isBoy) {
      c.drawRect(Rect.fromCenter(center: const Offset(0, -52), width: 34, height: 46), Paint()..color = GameConfig.shirt);
      c.drawRect(Rect.fromCenter(center: const Offset(0, -52), width: 34, height: 46), ink);
    } else {
      final dress = Path()..moveTo(-16, -76)..lineTo(16, -76)..lineTo(27, -30)..lineTo(-27, -30)..close();
      c.drawPath(dress, Paint()..color = GameConfig.dress);
      c.drawLine(const Offset(-25, -33), const Offset(25, -33), Paint()..color = shade(GameConfig.dress, -0.12)..strokeWidth = 3);
    }

    if (g.isBoy) {
      c.drawArc(Rect.fromCircle(center: const Offset(0, -100), radius: 26), math.pi, math.pi, true, hair);
      c.drawArc(Rect.fromCircle(center: const Offset(0, -100), radius: 26), math.pi, math.pi, true, ink);
    } else {
      c.drawOval(Rect.fromCenter(center: const Offset(-31, -84), width: 18, height: 32), hair);
      c.drawOval(Rect.fromCenter(center: const Offset(31, -84), width: 18, height: 32), hair);
    }

    final head = const Offset(0, -100);
    c.drawCircle(head, 25, skin);
    c.drawArc(Rect.fromCircle(center: head, radius: 26), math.pi, math.pi, true, hair);

    c.drawCircle(head + const Offset(-6, 3), 2.8, Paint()..color = kInk);
    c.drawCircle(head + const Offset(12, 3), 2.8, Paint()..color = kInk);
    c.drawArc(Rect.fromCenter(center: head + const Offset(3, 11), width: 14, height: 9), 0.1 * math.pi, 0.8 * math.pi, false, ink);
    final cheek = Paint()..color = const Color(0x55F29CA8);
    c.drawCircle(head + const Offset(-12, 10), 4, cheek);
    c.drawCircle(head + const Offset(18, 10), 4, cheek);

    c.restore();
  }

  @override
  bool shouldRepaint(WorldPainter old) => true;
}
