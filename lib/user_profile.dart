import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'schedule/schdule.dart';
import 'social/data.dart';
import 'social/social_progress.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  static const Color sky = Color(0xFFB3E5FC);
  static const Color blue = Color(0xFF29B6F6);
  static const Color ink = Color(0xFF263238);

  static const List<String> avatars = [
    'assets/images/blackgirl.png',
    'assets/images/blackboy.png',
    'assets/images/browngirl.png',
    'assets/images/brownboy.png',
    'assets/images/whitegirl.png',
    'assets/images/whiteboy.png',
    'assets/images/cat.png',
    'assets/images/dinosaur.png',
    'assets/images/seahorse.png',
    'assets/images/sheep.png',
  ];

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _picture;
  Color _pictureBorderColor = const Color(0xFF8275F5);
  static const List<Color> _borderColors = [
    Color(0xFF8275F5),
    Color(0xFF29B6F6),
    Color(0xFFFF80AB),
    Color(0xFFFFB74D),
    Color(0xFF66BB6A),
    Color(0xFF263238),
    Color(0xFFFFFFFF),
  ];
  String _name = '';
  String _email = '';
  int? _age;
  bool _detailsLocked = false;
  bool _loading = true;
  int _abcCompleted = 0;
  int _hijaiyyahCompleted = 0;
  int _scenariosCompleted = 0;
  String _routineSubtitle = 'No schedule for today';
  String _routineDetail = 'Not set';
  String _routineProgressText = 'Add a schedule to see the current action';
  double _routineProgress = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    await store.ensureLoaded();
    final completedScenarioIds = await SocialProgress.loadCompletedIds();
    final abcCompleted = (prefs.getStringList('draw_abc_completed') ?? const [])
        .map(int.tryParse)
        .whereType<int>()
        .where((index) => index >= 0 && index < 26)
        .toSet()
        .length;
    final hijaiyyahCompleted =
        (prefs.getStringList('draw_hijaiyyah_completed') ?? const [])
            .map(int.tryParse)
            .whereType<int>()
            .where((index) => index >= 0 && index < 29)
            .toSet()
            .length;
    final validScenarioIds = fullGameSituations.map((s) => s.id).toSet();
    final scenariosCompleted =
        completedScenarioIds.intersection(validScenarioIds).length;
    final routine = _currentRoutineProgress();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString('profile_name') ?? '';
      _email = prefs.getString('profile_parent_email') ?? '';
      _age = prefs.getInt('profile_age');
      _picture = prefs.getString('profile_picture');
      _pictureBorderColor = Color(
        prefs.getInt('profile_picture_border_color') ?? 0xFF8275F5,
      );
      _detailsLocked = prefs.getBool('profile_details_locked') ?? false;
      _abcCompleted = abcCompleted;
      _hijaiyyahCompleted = hijaiyyahCompleted;
      _scenariosCompleted = scenariosCompleted;
      _routineSubtitle = routine.subtitle;
      _routineDetail = routine.detail;
      _routineProgressText = routine.progressText;
      _routineProgress = routine.progress;
      _nameController.text = _name;
      _emailController.text = _email;
      _loading = false;
    });
  }

  _RoutineProgress _currentRoutineProgress() {
    final schedule = todaySchedule();
    if (schedule == null) return const _RoutineProgress.empty();

    final entries = sortedEntries(schedule)
        .where((entry) => store.actionOf(entry.actionId) != null)
        .toList();
    if (entries.isEmpty) {
      return _RoutineProgress(
        subtitle: 'Current schedule: ${schedule.name}',
        detail: 'No actions',
        progressText: 'This schedule does not have any actions yet',
        progress: 0,
      );
    }

    final hour = DateTime.now().hour;
    final currentIndex = entries.lastIndexWhere((entry) => entry.hour <= hour);
    final displayIndex = currentIndex < 0 ? 0 : currentIndex;
    final entry = entries[displayIndex];
    final action = store.actionOf(entry.actionId)!;
    final isUpcoming = currentIndex < 0;

    return _RoutineProgress(
      subtitle: 'Current schedule: ${schedule.name}',
      detail: action.name,
      progressText:
          '${isUpcoming ? 'Next' : 'Current'} action • ${hourText(entry.hour)}',
      progress: isUpcoming ? 0 : (displayIndex + 1) / entries.length,
    );
  }

  Future<void> _saveDetails() async {
    if (!_formKey.currentState!.validate() || _age == null) {
      if (_age == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose an age first.')),
        );
      }
      return;
    }
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', name);
    await prefs.setString('profile_parent_email', email);
    await prefs.setInt('profile_age', _age!);
    await prefs.setBool('profile_details_locked', true);
    if (!mounted) return;
    setState(() {
      _name = name;
      _email = email;
      _detailsLocked = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile details saved! You can still change your picture anytime.')),
    );
  }

  Future<void> _chooseBorderColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('profile_picture_border_color', color.toARGB32());
    if (!mounted) return;
    setState(() => _pictureBorderColor = color);
  }

  Future<void> _choosePicture(String asset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_picture', asset);
    if (!mounted) return;
    setState(() => _picture = asset);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE1F5FE),
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: sky,
        foregroundColor: ink,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE1F5FE), Color(0xFFFFF8E1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _pictureBorderColor,
                          width: 3,
                        ),
                      ),
                      child: ClipOval(
                        child: _picture == null
                            ? const ColoredBox(
                          color: Color(0xFFCFD8DC),
                          child: Icon(
                            Icons.face_rounded,
                            size: 58,
                            color: Colors.white,
                          ),
                        )
                            : Image.asset(
                          _picture!,
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: 0,
                      child: Material(
                        color: const Color(0xFF0277BD),
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _showAvatarPicker,
                          child: const SizedBox(
                            width: 30,
                            height: 30,
                            child: Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (!_detailsLocked) ...[
                const Center(
                  child: Text(
                    'Your little learning space ✨',
                    style: TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _detailsLocked ? _readOnlyDetails() : _editDetails(),
              const SizedBox(height: 26),
              const Text('My progress', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 10),
              _progressCard(
                title: 'My routine',
                subtitle: _routineSubtitle,
                detail: _routineDetail,
                progress: _routineProgress,
                progressText: _routineProgressText,
                color: const Color(0xFF29B6F6),
                icon: Icons.schedule_rounded,
                backgroundAsset: 'assets/images/fish_extended.png',
              ),
              const SizedBox(height: 12),
              _progressCard(
                title: 'ABC letters',
                subtitle: 'Letters practised',
                detail: '$_abcCompleted / 26',
                progress: _abcCompleted / 26,
                progressText: '$_abcCompleted letters completed',
                color: const Color(0xFFFFD54F),
                icon: Icons.abc_rounded,
                backgroundAsset: 'assets/images/abc_extended.png',
              ),
              const SizedBox(height: 12),
              _progressCard(
                title: 'Hijaiyyah letters',
                subtitle: 'Letters practised',
                detail: '$_hijaiyyahCompleted / 29',
                progress: _hijaiyyahCompleted / 29,
                progressText: '$_hijaiyyahCompleted letters completed',
                color: const Color(0xFFB2FF59),
                icon: Icons.menu_book_rounded,
                backgroundAsset: 'assets/images/croco_extended.png',
              ),
              const SizedBox(height: 12),
              _progressCard(
                title: 'Scenarios',
                subtitle: 'Scenarios completed',
                detail:
                    '$_scenariosCompleted / ${fullGameSituations.length}',
                progress: fullGameSituations.isEmpty
                    ? 0
                    : _scenariosCompleted / fullGameSituations.length,
                progressText:
                    '$_scenariosCompleted ${_scenariosCompleted == 1 ? 'scenario' : 'scenarios'} completed so far',
                color: const Color(0xFFCE93D8),
                icon: Icons.emoji_people_rounded,
                backgroundAsset: 'assets/images/lion_extended.png',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editDetails() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add your details once. After saving, name, age and parent email will be locked.', style: TextStyle(color: Colors.blueGrey, height: 1.4)),
          const SizedBox(height: 14),
          _fieldLabel('Name'),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration('Enter your name', Icons.person_outline),
            validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a name' : null,
          ),
          const SizedBox(height: 12),
          _fieldLabel('Age'),
          DropdownButtonFormField<int>(
            value: _age,
            isExpanded: true,
            menuMaxHeight: 260,
            decoration: _inputDecoration('Scroll to choose age', Icons.cake_outlined),
            items: List.generate(18, (i) => i + 1)
                .map((age) => DropdownMenuItem(value: age, child: Text('$age ${age == 1 ? 'year' : 'years'} old')))
                .toList(),
            onChanged: (value) => setState(() => _age = value),
            validator: (value) => value == null ? 'Please choose an age' : null,
          ),
          const SizedBox(height: 12),
          _fieldLabel('Parent email'),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration('Enter parent email', Icons.email_outlined),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter parent email';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveDetails,
              icon: const Icon(Icons.lock_rounded),
              label: const Text('Save details'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0277BD), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readOnlyDetails() => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        _name.isEmpty ? 'Tinky Wongky' : _name,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 25,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF66BB6A),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          _age == null ? 'Age' : '$_age yrs',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: Text(
          _email,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.blueGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );

  Widget _detailRow(IconData icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: const Color(0xFFE1F5FE), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF0288D1), size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)), const SizedBox(height: 3), Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: ink))])),
    ],
  );

  Widget _progressCard({required String title, required String subtitle, required String detail, required double progress, required String progressText, required Color color, required IconData icon, required String backgroundAsset}) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(backgroundAsset, fit: BoxFit.cover, alignment: Alignment.center, errorBuilder: (_, __, ___) => ColoredBox(color: color.withValues(alpha: .35))),
          ColoredBox(color: Colors.white.withValues(alpha: .78)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: .75), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: ink, size: 24)),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: ink)), Text(subtitle, style: const TextStyle(color: Colors.blueGrey, fontSize: 12))])),
                Text(detail, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ink)),
              ]),
              const Spacer(),
              ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 11, backgroundColor: Colors.white.withValues(alpha: .9), valueColor: AlwaysStoppedAnimation<Color>(color))),
              const SizedBox(height: 8),
              Text(progressText, style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _sectionCard({required String title, required IconData icon, required Widget child}) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .96), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .07), blurRadius: 10, offset: const Offset(0, 4))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: const Color(0xFF0288D1)), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ink))]),
      const SizedBox(height: 14),
      child,
    ]),
  );

  Widget _fieldLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, color: ink)));

  InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: const Color(0xFF0288D1)),
    filled: true,
    fillColor: const Color(0xFFF5FBFF),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFB3E5FC))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFB3E5FC))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF0288D1), width: 2)),
  );

  Future<void> _showAvatarPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.30),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              top: false,
              child: Container(
            height: MediaQuery.of(dialogContext).size.height * 0.70,
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFEFA),
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBDBDBD),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Upload your photo\nor choose an avatar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Choose a border colour',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: _borderColors.map((color) {
                    final selectedColor = color.toARGB32() ==
                        _pictureBorderColor.toARGB32();
                    return GestureDetector(
                      onTap: () {
                        setSheetState(() => _pictureBorderColor = color);
                        _chooseBorderColor(color);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedColor
                                ? ink
                                : Colors.black12,
                            width: selectedColor ? 2.5 : 1,
                          ),
                        ),
                        child: selectedColor
                            ? Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: color.computeLuminance() > 0.55
                              ? Colors.black87
                              : Colors.white,
                        )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: GridView.builder(
                    itemCount: avatars.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (context, index) {
                      final asset = avatars[index];
                      final selected = asset == _picture;
                      return InkWell(
                        onTap: () async {
                          await _choosePicture(asset);
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                        },
                        customBorder: const CircleBorder(),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 100,
                            height: 100,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                color: _pictureBorderColor,
                                width: 3.5,
                              )
                                  : null,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                asset,
                                fit: BoxFit.cover,
                                alignment: Alignment.center,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                  color: Color(0xFFE1F5FE),
                                  child: Icon(Icons.face_rounded, size: 38),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _picture == null
                        ? null
                        : () => Navigator.pop(dialogContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8275F5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Select the photo'),
                  ),
                ),
              ],
            ),
              ),
            );
          },
        );
      },
    );
  }

  String _avatarLabel(String asset) {
    final file = asset.split('/').last.replaceAll('.png', '');
    return file[0].toUpperCase() + file.substring(1);
  }
}

class _RoutineProgress {
  final String subtitle;
  final String detail;
  final String progressText;
  final double progress;

  const _RoutineProgress({
    required this.subtitle,
    required this.detail,
    required this.progressText,
    required this.progress,
  });

  const _RoutineProgress.empty()
      : subtitle = 'No schedule for today',
        detail = 'Not set',
        progressText = 'Add a schedule to see the current action',
        progress = 0;
}
