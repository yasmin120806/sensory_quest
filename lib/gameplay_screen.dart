import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'data.dart';

class SituationGameplayScreen extends StatefulWidget {
  final Situation situation;

  const SituationGameplayScreen({super.key, required this.situation});

  @override
  State<SituationGameplayScreen> createState() =>
      _SituationGameplayScreenState();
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
    // 1. Lock screen to landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initTTS();
    _loadCurrentStep();
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.42); // Slightly slower rate for children
    await _tts.setPitch(1.0);
    // Speak first NPC prompt once screen is ready
    Future.delayed(const Duration(milliseconds: 600), () {
      _speakNpcPrompt();
    });
  }

  void _loadCurrentStep() {
    _selectedWords.clear();
    _bankWords = List.from(_currentStep.targetWords)..shuffle();
  }

  Future<void> _speakNpcPrompt() async {
    await _tts.stop();
    await _tts.setPitch(1.0); // Natural tone for NPC
    await _tts.speak(_currentStep.npcPrompt);
  }

  Future<void> _speakWord(String word) async {
    await _tts.stop();
    await _tts.setPitch(1.15); // Slightly higher/friendly pitch for interactive chips
    await _tts.speak(word);
  }

  void _checkSentence() {
    final expected = _currentStep.targetWords.join(' ').toLowerCase();
    final current = _selectedWords.join(' ').toLowerCase();

    if (expected == current) {
      if (_currentStepIndex < widget.situation.steps.length - 1) {
        // Move to the next dialogue step
        Future.delayed(const Duration(milliseconds: 700), () {
          setState(() {
            _currentStepIndex++;
            _loadCurrentStep();
          });
          _speakNpcPrompt();
        });
      } else {
        // Completed all steps in this situation
        _showSuccessDialog();
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Adventure Completed!'),
        content: Text(
          'You completed all dialogues with ${widget.situation.npcName}!',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to choice page
            },
            child: const Text('Back to Map', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Restore portrait when exiting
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
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: Text(
          '${widget.situation.title} (${_currentStepIndex + 1}/${widget.situation.steps.length})',
        ),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded),
            tooltip: 'Replay dialogue',
            onPressed: _speakNpcPrompt,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // LEFT SIDE: NPC Portrait & Speech Bubble
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(widget.situation.npcEmoji, style: const TextStyle(fontSize: 44)),
                      const SizedBox(height: 4),
                      Text(
                        widget.situation.npcName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Divider(height: 16),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            child: Text(
                              '"${_currentStep.npcPrompt}"',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: Colors.blueGrey.shade800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.replay_circle_filled, color: Colors.teal),
                        onPressed: _speakNpcPrompt,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // RIGHT SIDE: Building Sentence & Word Bank
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _currentStep.objective,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Target Answer Zone
                    Container(
                      constraints: const Duration(milliseconds: 100).inMilliseconds > 0
                          ? const BoxConstraints(minHeight: 64)
                          : null,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.teal.shade300, width: 2),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _selectedWords.map((word) {
                          return ActionChip(
                            backgroundColor: Colors.teal.shade100,
                            label: Text(
                              word,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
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

                    const Spacer(),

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
                            foregroundColor: Colors.teal.shade800,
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
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}