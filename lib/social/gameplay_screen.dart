import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'data.dart';
import 'social_progress.dart';

class SituationGameplayScreen extends StatefulWidget {
  final Situation situation;

  const SituationGameplayScreen({super.key, required this.situation});

  @override
  State<SituationGameplayScreen> createState() => _SituationGameplayScreenState();
}

class _SituationGameplayScreenState extends State<SituationGameplayScreen> {
  final FlutterTts _tts = FlutterTts();
  int _currentStepIndex = 0;
  late List<String> _bankWords;
  final List<String> _selectedWords = [];

  DialogueStep get _currentStep => widget.situation.steps[_currentStepIndex];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initTTS();
    _loadCurrentStep();
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage("en-US");
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _speakNpcPrompt();
    });
  }

  void _loadCurrentStep() {
    _selectedWords.clear();
    _bankWords = List.from(_currentStep.targetWords)..shuffle();
  }

  // Voice differentiation for Boy, Woman, and Man
  Future<void> _configureVoiceProfile(NpcType type) async {
    switch (type) {
      case NpcType.boy:
        await _tts.setPitch(1.35);      // Higher childlike pitch
        await _tts.setSpeechRate(0.48);  // Faster, energetic pace
        break;
      case NpcType.woman:
        await _tts.setPitch(1.18);      // Feminine pitch
        await _tts.setSpeechRate(0.44);  // Balanced pace
        break;
      case NpcType.man:
        await _tts.setPitch(0.80);      // Deeper masculine pitch
        await _tts.setSpeechRate(0.42);  // Measured pace
        break;
    }
  }

  Future<void> _speakNpcPrompt() async {
    await _tts.stop();
    await _configureVoiceProfile(widget.situation.npcType);
    await _tts.speak(_currentStep.npcPrompt);
  }

  Future<void> _speakWord(String word) async {
    await _tts.stop();
    await _tts.setPitch(1.10);
    await _tts.setSpeechRate(0.45);
    await _tts.speak(word);
  }

  void _checkSentence() {
    final expected = _currentStep.targetWords.join(' ').toLowerCase();
    final current = _selectedWords.join(' ').toLowerCase();

    if (expected == current) {
      if (_currentStepIndex < widget.situation.steps.length - 1) {
        Future.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          setState(() {
            _currentStepIndex++;
            _loadCurrentStep();
          });
          _speakNpcPrompt();
        });
      } else {
        _showSuccessDialog();
      }
    }
  }

  Future<void> _showSuccessDialog() async {
    await SocialProgress.markCompleted(widget.situation.id);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Adventure Completed!'),
        content: Text('You finished talking with ${widget.situation.npcName}!'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back to Map', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue.shade50,
      appBar: AppBar(
        title: Text(
          '${widget.situation.title} (${_currentStepIndex + 1}/${widget.situation.steps.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightBlue.shade200,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded),
            tooltip: 'Replay dialogue',
            onPressed: _speakNpcPrompt,
          ),
        ],
      ),
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            if (orientation == Orientation.landscape) {
              return _buildLandscapeLayout();
            } else {
              return _buildPortraitLayout();
            }
          },
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // LEFT: Illustration + Dialogue Box
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Container(
                        color: Colors.lightBlue.shade50,
                        child: Image.asset(
                          widget.situation.characterAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.image_not_supported, size: 50),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.lightBlue.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.lightBlue.shade600),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Text(
                                  '${widget.situation.npcName}: "${_currentStep.npcPrompt}"',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.lightBlue.shade800,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.replay_circle_filled, color: Colors.teal),
                              tooltip: 'Replay dialogue',
                              onPressed: _speakNpcPrompt,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // RIGHT: Sentence Construction & Word Bank
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _currentStep.objective,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),

                  // Target Answer Zone
                  Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.lightBlue.shade600, width: 2),
                    ),
                    child: _selectedWords.isEmpty
                        ? Center(
                            child: Text(
                              'Tap words below to build sentence',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade400,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          )
                        : Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: _selectedWords.map((word) {
                              return ActionChip(
                                backgroundColor: Colors.lightBlue.shade100,
                                label: Text(
                                  word,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.lightBlue.shade700,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedWords.remove(word);
                                    _bankWords.add(word);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                  ),

                  const SizedBox(height: 10),

                  // Word Choices Bank
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: _bankWords.map((word) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.teal.shade900,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: Colors.teal.shade200),
                          ),
                        ),
                        onPressed: () {
                          _speakWord(word);
                          setState(() {
                            _bankWords.remove(word);
                            _selectedWords.add(word);
                          });
                          if (_bankWords.isEmpty) {
                            _checkSentence();
                          }
                        },
                        child: Text(
                          word,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Illustration + Dialogue Box
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Container(
                    color: Colors.lightBlue.shade50,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        widget.situation.characterAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.image_not_supported, size: 50),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.lightBlue.shade600),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${widget.situation.npcName}: "${_currentStep.npcPrompt}"',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.lightBlue.shade800,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.replay_circle_filled, color: Colors.teal),
                          tooltip: 'Replay dialogue',
                          onPressed: _speakNpcPrompt,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Objective
          Text(
            _currentStep.objective,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Target Answer Zone
          Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.lightBlue.shade600, width: 2),
            ),
            child: _selectedWords.isEmpty
                ? Center(
                    child: Text(
                      'Tap words below to build sentence',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _selectedWords.map((word) {
                      return ActionChip(
                        backgroundColor: Colors.lightBlue.shade100,
                        label: Text(
                          word,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.lightBlue.shade700,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedWords.remove(word);
                            _bankWords.add(word);
                          });
                        },
                      );
                    }).toList(),
                  ),
          ),

          const SizedBox(height: 16),

          // Word Choices Bank
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: _bankWords.map((word) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.teal.shade900,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Colors.teal.shade200),
                  ),
                ),
                onPressed: () {
                  _speakWord(word);
                  setState(() {
                    _bankWords.remove(word);
                    _selectedWords.add(word);
                  });
                  if (_bankWords.isEmpty) {
                    _checkSentence();
                  }
                },
                child: Text(
                  word,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
