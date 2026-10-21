import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ink = Color(0xFF5B4B5E);
const mutedInk = Color(0xFF9B8AA0);
const pinkMain = Color(0xFFFF8FBF);
const pinkSoft = Color(0xFFFFC2DC);
const skySoft = Color(0xFFBFE5FF);
const sunSoft = Color(0xFFFFF3BF);
const lineColor = Color(0xFFF0E4F5);
const mintMain = Color(0xFF4CC38A);

const List<BoxShadow> softShadow = [
  BoxShadow(color: Color(0x26000000), blurRadius: 12, offset: Offset(0, 4)),
];

const RoundedRectangleBorder kDialogShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(28)),
);

TextStyle cute(double size,
    {FontWeight w = FontWeight.w800, Color color = ink}) =>
    TextStyle(fontSize: size, fontWeight: w, color: color);

// =====================================================================
//  MODELS
// =====================================================================
int _idCounter = 0;
String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

/// Hours shown in the schedule table (5 am to 12 am).
const int startHour = 5;
const int endHour = 24;

String hourText(int h) {
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12 ${h >= 12 ? 'pm' : 'am'}';
}

String timeEmoji(int h) {
  if (h < 5) return '🌙';
  if (h < 11) return '🌅';
  if (h < 16) return '☀️';
  if (h < 19) return '🌇';
  return '🌙';
}

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> dayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

// days use DateTime.weekday numbers: 1 = Monday ... 7 = Sunday
const Set<int> everyDaySet = {1, 2, 3, 4, 5, 6, 7};
const Set<int> weekdaysSet = {1, 2, 3, 4, 5};
const Set<int> weekendSet = {6, 7};

bool sameDays(Set<int> a, Set<int> b) =>
    a.length == b.length && a.containsAll(b);

String daysLabel(Set<int> d) {
  if (d.isEmpty) return 'No day set';
  if (sameDays(d, everyDaySet)) return 'Every day';
  if (sameDays(d, weekdaysSet)) return 'Weekdays';
  if (sameDays(d, weekendSet)) return 'Weekend';
  final list = d.toList()..sort();
  return list.map((x) => dayShort[x - 1]).join(', ');
}

/// Emoji the parent can choose from when adding a custom action.
const List<String> pickableEmojis = [
  '⭐', '❤️', '⏰', '🛏️', '🚿', '🍽️', '💧', '🚶', '🚲', '⚽',
  '📺', '🧸', '🏫', '✏️', '📖', '🐶', '🧹', '🎵', '🎨', '😴',
  '🍎', '🥛', '🎒', '🧩', '🌳', '🚗', '🧼', '👕', '🎮', '🐱',
];

/// Pictures a schedule can use as its title picture.
const List<String> scheduleEmojis = [
  '🌈', '🦄', '🚀', '🐻', '🐥', '🌸', '🐶', '🐱', '🐼', '🦊',
  '🐰', '🐸', '🦋', '🐢', '🐳', '🌞', '🌙', '🍓', '🍭', '🎈',
  '🎨', '⚽', '🚗', '🏖️', '⭐', '🧸', '🎒', '🏡',
];

class Category {
  final String id;
  String name;
  final String emoji;
  final int color;

  Category(this.id, this.name, this.emoji, this.color);

  Color get fill => Color(color);

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'emoji': emoji, 'color': color};

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(j['id'], j['name'], j['emoji'], j['color']);
}

/// An action option (e.g. "Brush teeth") that lives under a category.
class ActionItem {
  final String id;
  String name;
  String categoryId;
  String emoji;
  String? asset;

  ActionItem(this.id, this.name, this.categoryId, this.emoji, [this.asset]);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'emoji': emoji,
    'asset': asset,
  };

  factory ActionItem.fromJson(Map<String, dynamic> j) =>
      ActionItem(j['id'], j['name'], j['categoryId'], j['emoji'], j['asset']);
}

/// One action card placed in a schedule at a given hour.
class Entry {
  final String id;
  int hour;
  final String actionId;

  Entry(this.id, this.hour, this.actionId);

  Map<String, dynamic> toJson() =>
      {'id': id, 'hour': hour, 'actionId': actionId};

  factory Entry.fromJson(Map<String, dynamic> j) =>
      Entry(j['id'], j['hour'], j['actionId']);
}

class Schedule {
  final String id;
  String name;
  String emoji; // the schedule's title picture
  Set<int> days; // which days it is for (1 = Monday ... 7 = Sunday)
  List<Entry> entries;

  Schedule(this.id, this.name, this.emoji, this.days, this.entries);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'days': (days.toList()..sort()),
    'entries': entries.map((e) => e.toJson()).toList(),
  };

  factory Schedule.fromJson(Map<String, dynamic> j) => Schedule(
    j['id'],
    j['name'],
    j['emoji'] ?? '🌈',
    ((j['days'] as List?) ?? const []).map((e) => e as int).toSet(),
    (j['entries'] as List)
        .map((e) => Entry.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}

/// What is being dragged: either a NEW card from the panel (actionId)
/// or a card that is ALREADY in the schedule (entryId) being moved.
class DragPayload {
  final String? actionId;
  final String? entryId;
  const DragPayload.action(this.actionId) : entryId = null;
  const DragPayload.entry(this.entryId) : actionId = null;
}

/// Entries sorted by hour, keeping the order they were added within an hour.
List<Entry> sortedEntries(Schedule s) {
  final idx = {for (var i = 0; i < s.entries.length; i++) s.entries[i].id: i};
  final list = [...s.entries];
  list.sort((a, b) {
    final c = a.hour.compareTo(b.hour);
    return c != 0 ? c : idx[a.id]!.compareTo(idx[b.id]!);
  });
  return list;
}

// =====================================================================
//  STORE (saved on the phone with shared_preferences)
// =====================================================================
class Store extends ChangeNotifier {
  static const _key = 'kids_routine_v2';

  List<Category> categories = [];
  List<ActionItem> actions = [];
  List<Schedule> schedules = [];

  Future<void>? _loading;
  bool _storageOk = true;

  String? overrideId;
  String? overrideDate;

  /// Loads saved data once. Safe to call many times.
  Future<void> ensureLoaded() => _loading ??= _load();

  Category catOf(String id) =>
      categories.firstWhere((c) => c.id == id, orElse: () => categories.first);

  ActionItem? actionOf(String id) {
    for (final a in actions) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> _load() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _storageOk = false;
    }

    var loaded = false;
    final raw = prefs?.getString(_key);
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        categories = (m['categories'] as List)
            .map((e) => Category.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        actions = (m['actions'] as List)
            .map((e) => ActionItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        schedules = (m['schedules'] as List)
            .map((e) => Schedule.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        overrideId = m['overrideId'] as String?;
        overrideDate = m['overrideDate'] as String?;
        loaded = categories.isNotEmpty;
      } catch (_) {
        loaded = false;
      }
    }

    if (!loaded) {
      _seed();
      await save();
    }
  }

  Future<void> save() async {
    if (!_storageOk) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'categories': categories.map((e) => e.toJson()).toList(),
          'actions': actions.map((e) => e.toJson()).toList(),
          'schedules': schedules.map((e) => e.toJson()).toList(),
          'overrideId': overrideId,
          'overrideDate': overrideDate,
        }),
      );
    } catch (_) {
    }
  }

  /// Call after any change: refreshes the screens and saves.
  void changed() {
    notifyListeners();
    save();
  }

  void deleteAction(ActionItem a) {
    actions.remove(a);
    for (final s in schedules) {
      s.entries.removeWhere((e) => e.actionId == a.id);
    }
    changed();
  }

  static String dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// The schedule picked for today with "Use for today" (null if none or
  /// if it was picked on an earlier day).
  Schedule? get overrideToday {
    if (overrideId == null || overrideDate != dateKey(DateTime.now())) {
      return null;
    }
    for (final s in schedules) {
      if (s.id == overrideId) return s;
    }
    return null;
  }

  /// Pass a schedule id to use it for today, or null to go back to automatic.
  void setTodayOverride(String? id) {
    overrideId = id;
    overrideDate = id == null ? null : dateKey(DateTime.now());
    changed();
  }

  void deleteSchedule(Schedule s) {
    schedules.remove(s);
    if (overrideId == s.id) {
      overrideId = null;
      overrideDate = null;
    }
    changed();
  }

  void _seed() {
    categories = [
      Category('morning', 'Morning', '🌅', 0xFFFFD89B),
      Category('hygiene', 'Hygiene', '🧼', 0xFFA8E6F5),
      Category('food', 'Food', '🍎', 0xFFFFF0A0),
      Category('play', 'Play', '🧸', 0xFFBDF2B0),
      Category('school', 'School', '🎒', 0xFFA9C4FF),
      Category('prayer', 'Prayer', '🕌', 0xFFDCC6FF),
      Category('chores', 'Chores', '🧹', 0xFFFFADAD),
      Category('night', 'Night', '🌙', 0xFFB8C0FF),
      Category('custom', 'Custom', '⭐', 0xFFFFD1E8),
    ];

    actions = [];

    ActionItem add(String name, String cat, String emoji, {String? asset}) {
      final a = ActionItem(newId(), name, cat, emoji, asset);
      actions.add(a);
      return a;
    }

    // Morning
    final wake = add('Wake up', 'morning', '⏰');
    final makeBed = add('Make bed', 'morning', '🛏️');

    // Hygiene
    final shower = add('Shower', 'hygiene', '🚿');
    final bath = add('Bath', 'hygiene', '🛁');
    final teeth = add('Brush teeth', 'hygiene', '🦷');
    add('Use toilet', 'hygiene', '🚽');
    add('Get dressed', 'hygiene', '👕');

    // Food
    final breakfast = add('Breakfast', 'food', '🍞');
    final lunch = add('Lunch', 'food', '🍱');
    final dinner = add('Dinner', 'food', '🍛');
    add('Snack', 'food', '🍪');
    add('Water', 'food', '💧');

    // Play
    final outdoor = add('Outdoor play', 'play', '⚽');
    final screen = add('Screen time', 'play', '📺');
    final play = add('Play time', 'play', '🧸');

    // School
    final school = add('School', 'school', '🏫');
    add('Homework', 'school', '✏️');

    // Prayer
    final subuh = add('Subuh', 'prayer', '🌄');
    add('Zuhur', 'prayer', '☀️');
    add('Asar', 'prayer', '🌤️');
    add('Maghrib', 'prayer', '🌇');
    add('Isyak', 'prayer', '🌙');
    add('Reciting Quran', 'prayer', '📖');

    // Chores
    add('Put away toys', 'chores', '🧺');
    add('Clean room', 'chores', '🧹');
    add('Feed pet', 'chores', '🐱');

    // Night
    final nap = add('Nap', 'night', '😴');
    final sleep = add('Sleep', 'night', '🌙');

    schedules = [
      Schedule(newId(), 'Weekday', '🎒', {...weekdaysSet}, [
        Entry(newId(), 6, subuh.id),
        Entry(newId(), 7, wake.id),
        Entry(newId(), 7, makeBed.id),
        Entry(newId(), 7, teeth.id),
        Entry(newId(), 8, breakfast.id),
        Entry(newId(), 9, school.id),
        Entry(newId(), 12, lunch.id),
        Entry(newId(), 16, play.id),
        Entry(newId(), 18, dinner.id),
        Entry(newId(), 19, shower.id),
        Entry(newId(), 20, sleep.id),
      ]),
      Schedule(newId(), 'Weekend', '🧸', {...weekendSet}, [
        Entry(newId(), 6, subuh.id),
        Entry(newId(), 8, wake.id),
        Entry(newId(), 8, makeBed.id),
        Entry(newId(), 9, breakfast.id),
        Entry(newId(), 10, outdoor.id),
        Entry(newId(), 12, lunch.id),
        Entry(newId(), 13, nap.id),
        Entry(newId(), 16, screen.id),
        Entry(newId(), 18, dinner.id),
        Entry(newId(), 19, bath.id),
        Entry(newId(), 20, sleep.id),
      ]),
    ];
  }
}

final store = Store();

/// The schedule for today. A schedule set for specific days beats a
/// weekday/weekend one (the one with the fewest days wins).
Schedule? todaySchedule() {
  final picked = store.overrideToday; // chosen by hand with "Use for today"
  if (picked != null) return picked;
  final wd = DateTime.now().weekday;
  Schedule? best;
  for (final s in store.schedules) {
    if (!s.days.contains(wd)) continue;
    if (best == null || s.days.length < best.days.length) best = s;
  }
  return best;
}

/// True if [s] is the schedule being used today.
bool isTodaysPick(Schedule s) => todaySchedule()?.id == s.id;

// =====================================================================
//  SHARED CUTE WIDGETS
// =====================================================================
class CuteBackground extends StatelessWidget {
  final Widget child;
  const CuteBackground({super.key, required this.child});

  Widget _deco(String e, double size, double opacity) => IgnorePointer(
    child: Opacity(
      opacity: opacity,
      child: Text(e, style: TextStyle(fontSize: size)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDFF3FF), Color(0xFFFFF0F7), Color(0xFFFFF9E8)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: 50, right: -8, child: _deco('☁️', 72, 0.7)),
          Positioned(top: 170, left: -16, child: _deco('☁️', 56, 0.55)),
          Positioned(bottom: 110, right: 12, child: _deco('⭐', 32, 0.6)),
          Positioned(bottom: 230, left: 8, child: _deco('✨', 28, 0.6)),
          child,
        ],
      ),
    );
  }
}

class RoundBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const RoundBtn({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: softShadow,
          ),
          child: Icon(icon, color: ink, size: 22),
        ),
      ),
    );
  }
}

class CuteHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool back;
  final List<Widget> actions;

  const CuteHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.back = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          if (back) ...[
            RoundBtn(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              onTap: () => Navigator.maybePop(context),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: cute(24, w: FontWeight.w900)),
                if (subtitle != null)
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: cute(13, w: FontWeight.w600, color: mutedInk)),
              ],
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 8), a],
        ],
      ),
    );
  }
}

Future<String?> askText(BuildContext context, String title, String initial) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: kDialogShape,
      title: Text(title, style: cute(20)),
      content: TextField(
        controller: c,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('OK')),
      ],
    ),
  );
}

void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: cute(15, color: Colors.white)),
    backgroundColor: mintMain,
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 2),
  ));
}

Future<bool> confirm(BuildContext context, String title, String yes) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: kDialogShape,
      title: Text(title, style: cute(20)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return r == true;
}

// =====================================================================
//  ACTION CARD (sticker style: picture window + name, category colour)
// =====================================================================

class ActionCard extends StatelessWidget {
  final ActionItem action;
  final Category category;
  final double width;
  final double height;
  final bool selected;
  final bool highlight;
  final bool done;
  final bool faded; // dimmed while it is being dragged
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? badge; // top-right (remove button)
  final Widget? handle; // top-left (drag grip)

  const ActionCard({
    super.key,
    required this.action,
    required this.category,
    this.width = 84,
    this.height = 104,
    this.selected = false,
    this.highlight = false,
    this.done = false,
    this.faded = false,
    this.onTap,
    this.onLongPress,
    this.badge,
    this.handle,
  });

  Widget _picture() {
    final emoji = Center(
      child: Text(action.emoji, style: TextStyle(fontSize: width * 0.42)),
    );
    final a = action.asset;
    return Container(
      color: Colors.white,
      child: a != null
          ? Image.asset(a,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => emoji)
          : emoji,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strong = selected || highlight;

    Widget card = Container(
      width: width,
      height: height,
      padding: const EdgeInsets.fromLTRB(5, 5, 5, 4),
      decoration: BoxDecoration(
        color: category.fill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: strong ? ink : Colors.white, width: 3),
        boxShadow: softShadow,
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox.expand(child: _picture()),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              action.name,
              maxLines: 1,
              style: cute(width > 100 ? 18 : 12),
            ),
          ),
        ],
      ),
    );

    if (done) card = Opacity(opacity: 0.5, child: card);
    if (faded) card = Opacity(opacity: 0.3, child: card);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          card,
          if (done)
            Positioned.fill(
              child: Center(
                child: Icon(Icons.check_circle_rounded,
                    color: mintMain, size: width * 0.45),
              ),
            ),
          if (handle != null) Positioned(top: 4, left: 4, child: handle!),
          if (badge != null) Positioned(top: -8, right: -8, child: badge!),
        ],
      ),
    );
  }
}

class ScheduleTable extends StatelessWidget {
  final Schedule schedule;
  final bool editable;
  final Color? addColor;
  final void Function(int hour)? onAdd;
  final void Function(Entry e)? onRemove;
  final void Function(Entry e)? onTapEntry;
  final void Function(int hour, DragPayload payload)? onDrop;
  final Widget Function(Entry e, Widget card)? wrapCard;
  final Widget? Function(Entry e)? handleBuilder;
  final String? draggingEntryId;
  final Set<String> doneIds;
  final String? highlightId;
  final int? currentHour;
  final GlobalKey? currentKey;
  final ScrollController? controller; // scroll controller for the rows
  final GlobalKey? viewKey; // key on the scrolling area (used for auto-scroll)

  const ScheduleTable({
    super.key,
    required this.schedule,
    this.editable = false,
    this.addColor,
    this.onAdd,
    this.onRemove,
    this.onTapEntry,
    this.onDrop,
    this.wrapCard,
    this.handleBuilder,
    this.draggingEntryId,
    this.doneIds = const {},
    this.highlightId,
    this.currentHour,
    this.currentKey,
    this.controller,
    this.viewKey,
  });

  Widget _header() {
    return Container(
      color: const Color(0xFFFFE4F0),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: Center(child: Text('⏰', style: cute(18))),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text("Today's plan ✨", style: cute(15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(int h) {
    if (onDrop == null) return _rowBody(h, false);
    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onDrop!(h, d.data),
      builder: (context, candidates, rejected) =>
          _rowBody(h, candidates.isNotEmpty),
    );
  }

  Widget _rowBody(int h, bool hover) {
    final entries = schedule.entries.where((e) => e.hour == h).toList();
    final isNow = currentHour == h;

    final cards = <Widget>[];
    for (final e in entries) {
      final action = store.actionOf(e.actionId);
      if (action == null) continue;
      final card = ActionCard(
        action: action,
        category: store.catOf(action.categoryId),
        highlight: e.id == highlightId,
        done: doneIds.contains(e.id),
        faded: e.id == draggingEntryId,
        handle: editable ? handleBuilder?.call(e) : null,
        onTap: editable ? null : () => onTapEntry?.call(e),
        badge: editable
            ? GestureDetector(
          onTap: () => onRemove?.call(e),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: const Color(0xFFFF7A8A),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.close_rounded,
                size: 16, color: Colors.white),
          ),
        )
            : null,
      );
      cards.add(wrapCard != null ? wrapCard!(e, card) : card);
    }

    if (editable) {
      cards.add(
        GestureDetector(
          onTap: () => onAdd?.call(h),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: addColor ?? const Color(0xFFFFE0EE),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: softShadow,
            ),
            child: const Icon(Icons.add_rounded, color: ink),
          ),
        ),
      );
    }

    final bg = hover
        ? const Color(0xFFFFD6EA)
        : (isNow
        ? sunSoft
        : (h.isEven ? Colors.white : const Color(0xFFFFFAFD)));

    return Container(
      key: isNow ? currentKey : null,
      decoration: BoxDecoration(
        color: bg,
        border: const Border(bottom: BorderSide(color: lineColor, width: 1.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 74,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                children: [
                  Text(timeEmoji(h), style: const TextStyle(fontSize: 22)),
                  Text(hourText(h), style: cute(15)),
                  if (isNow)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD04D),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('NOW', style: cute(10, w: FontWeight.w900)),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 116),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: lineColor, width: 1.5)),
              ),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: cards,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // the gap above keeps the table clear of the panel above it
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: softShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(
          children: [
            // "Today's plan" stays pinned here while the rows scroll below it
            _header(),
            Expanded(
              child: SingleChildScrollView(
                key: viewKey,
                controller: controller,
                child: Column(
                  children: [
                    for (int h = startHour; h <= endHour; h++) _row(h),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
//  SCHEDULE SETTINGS DIALOG (name + title picture + which days)
// =====================================================================

class ScheduleSettings {
  final String name;
  final String emoji;
  final Set<int> days;
  const ScheduleSettings(this.name, this.emoji, this.days);
}

class ScheduleDialog extends StatefulWidget {
  final Schedule? existing;
  final Set<int>? presetDays;
  const ScheduleDialog({super.key, this.existing, this.presetDays});

  @override
  State<ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends State<ScheduleDialog> {
  late final TextEditingController name;
  late String emoji;
  late Set<int> days;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    name = TextEditingController(text: e?.name ?? '');
    emoji = e?.emoji ?? '🌈';
    days = e != null
        ? Set<int>.from(e.days)
        : Set<int>.from(widget.presetDays ?? {DateTime.now().weekday});
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Widget _quick(String label, Set<int> set) {
    final sel = sameDays(days, set);
    return GestureDetector(
      onTap: () => setState(() => days = Set<int>.from(set)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? pinkSoft : const Color(0xFFF7F2FA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: sel ? ink : Colors.transparent, width: 2),
        ),
        child: Text(label, style: cute(13)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: kDialogShape,
      title: Text(
        widget.existing == null ? 'New schedule' : 'Schedule settings',
        style: cute(20),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE0F0),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: softShadow,
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 42)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. School day',
                filled: true,
                fillColor: const Color(0xFFFFF0F7),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Picture',
                style: cute(12, w: FontWeight.w600, color: mutedInk)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in scheduleEmojis)
                  GestureDetector(
                    onTap: () => setState(() => emoji = e),
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: e == emoji
                            ? const Color(0xFFFFE0F0)
                            : const Color(0xFFF7F2FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: e == emoji ? ink : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Which days is it for?',
                style: cute(12, w: FontWeight.w600, color: mutedInk)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _quick('Every day', everyDaySet),
                _quick('Weekdays', weekdaysSet),
                _quick('Weekend', weekendSet),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (int d = 1; d <= 7; d++)
                  GestureDetector(
                    onTap: () => setState(() {
                      if (days.contains(d)) {
                        days.remove(d);
                      } else {
                        days.add(d);
                      }
                    }),
                    child: Container(
                      width: 46,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: days.contains(d)
                            ? pinkSoft
                            : const Color(0xFFF7F2FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: days.contains(d) ? ink : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(dayShort[d - 1], style: cute(12)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Opens on: ${daysLabel(days)}',
                style: cute(13, w: FontWeight.w700)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final n = name.text.trim().isEmpty ? 'My Day' : name.text.trim();
            Navigator.pop(context, ScheduleSettings(n, emoji, days));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Opens the settings dialog for an existing schedule and applies the result.
Future<void> editScheduleSettings(BuildContext context, Schedule s) async {
  final r = await showDialog<ScheduleSettings>(
    context: context,
    builder: (_) => ScheduleDialog(existing: s),
  );
  if (r != null) {
    s.name = r.name;
    s.emoji = r.emoji;
    s.days = r.days;
    store.changed();
  }
}

/// Opens the dialog for a new schedule, creates it, then opens the editor.
Future<void> createScheduleFlow(BuildContext context,
    {Set<int>? days}) async {
  final r = await showDialog<ScheduleSettings>(
    context: context,
    builder: (_) => ScheduleDialog(presetDays: days),
  );
  if (r == null) return;
  final s = Schedule(newId(), r.name, r.emoji, r.days, []);
  store.schedules.add(s);
  store.changed();
  if (context.mounted) {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => EditPage(scheduleId: s.id)));
  }
}

// =====================================================================
//  ENTRY PAGE (home.dart opens this): shows TODAY's schedule at once
// =====================================================================

class SchedulesPage extends StatefulWidget {
  const SchedulesPage({super.key});

  @override
  State<SchedulesPage> createState() => _SchedulesPageState();
}

class _SchedulesPageState extends State<SchedulesPage> {
  Timer? ticker;

  @override
  void initState() {
    super.initState();
    // re-check once a minute so it switches over when the day changes
    ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: store.ensureLoaded(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: CuteBackground(
              child: Center(child: Text('🌈', style: TextStyle(fontSize: 64))),
            ),
          );
        }
        return AnimatedBuilder(
          animation: store,
          builder: (context, _) {
            final t = todaySchedule();
            if (t == null) return const NoScheduleToday();
            return ViewPage(key: ValueKey(t.id), scheduleId: t.id);
          },
        );
      },
    );
  }
}

class NoScheduleToday extends StatelessWidget {
  const NoScheduleToday({super.key});

  @override
  Widget build(BuildContext context) {
    final wd = DateTime.now().weekday;
    final day = weekdayNames[wd - 1];

    return Scaffold(
      body: CuteBackground(
        child: SafeArea(
          child: Column(
            children: [
              CuteHeader(
                title: '🌈 Daily routine',
                subtitle: day,
                back: true,
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🧸', style: TextStyle(fontSize: 72)),
                        const SizedBox(height: 12),
                        Text('No schedule for $day yet',
                            textAlign: TextAlign.center,
                            style: cute(22, w: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text('Make one for today, or open another schedule.',
                            textAlign: TextAlign.center,
                            style: cute(14,
                                w: FontWeight.w600, color: mutedInk)),
                        const SizedBox(height: 22),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: pinkMain,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            minimumSize: const Size(240, 50),
                          ),
                          onPressed: () =>
                              createScheduleFlow(context, days: {wd}),
                          child: Text('Make a schedule for $day',
                              style: cute(15, color: Colors.white)),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ink,
                            side: const BorderSide(color: pinkMain, width: 2),
                            shape: const StadiumBorder(),
                            minimumSize: const Size(240, 50),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ScheduleListPage()),
                          ),
                          child:
                          Text('See all schedules', style: cute(15)),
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
    );
  }
}

// =====================================================================
//  LIST OF ALL SCHEDULES
// =====================================================================

class ScheduleListPage extends StatelessWidget {
  const ScheduleListPage({super.key});

  static const tileColors = [
    Color(0xFFFFE0F0),
    Color(0xFFDDF1FF),
    Color(0xFFE4F8D8),
    Color(0xFFFFF0C8),
    Color(0xFFEBDDFF),
  ];

  Future<void> _menu(BuildContext context, String v, Schedule s) async {
    if (v == 'use') {
      store.setTodayOverride(s.id);
      if (context.mounted) showToast(context, 'Using "${s.name}" for today ⭐');
    } else if (v == 'unuse') {
      store.setTodayOverride(null);
      if (context.mounted) showToast(context, 'Back to the automatic schedule');
    } else if (v == 'settings') {
      await editScheduleSettings(context, s);
    } else if (v == 'copy') {
      final copy = Schedule(
        newId(),
        '${s.name} copy',
        s.emoji,
        Set<int>.from(s.days),
        s.entries.map((e) => Entry(newId(), e.hour, e.actionId)).toList(),
      );
      store.schedules.insert(store.schedules.indexOf(s) + 1, copy);
      store.changed();
    } else if (v == 'delete') {
      if (await confirm(context, 'Delete "${s.name}"?', 'Delete')) {
        store.deleteSchedule(s);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => createScheduleFlow(context),
            backgroundColor: pinkMain,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            icon: const Icon(Icons.add_rounded),
            label: Text('New schedule', style: cute(16, color: Colors.white)),
          ),
          body: CuteBackground(
            child: SafeArea(
              child: Column(
                children: [
                  const CuteHeader(
                    title: '🌈 My Schedules',
                    subtitle: 'Tap one to open it',
                    back: true,
                  ),
                  Expanded(
                    child: store.schedules.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🌈',
                              style: TextStyle(fontSize: 64)),
                          const SizedBox(height: 8),
                          Text('No schedules yet', style: cute(20)),
                          Text('Tap "New schedule" to begin',
                              style: cute(14,
                                  w: FontWeight.w600, color: mutedInk)),
                        ],
                      ),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.only(top: 6, bottom: 100),
                      itemCount: store.schedules.length,
                      itemBuilder: (context, i) {
                        final s = store.schedules[i];
                        final isToday = isTodaysPick(s);
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    ViewPage(scheduleId: s.id)),
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 7),
                            padding:
                            const EdgeInsets.fromLTRB(14, 14, 6, 14),
                            decoration: BoxDecoration(
                              color: tileColors[i % tileColors.length],
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                  color: Colors.white, width: 3),
                              boxShadow: softShadow,
                            ),
                            child: Row(
                              children: [
                                // tap the picture to change it
                                GestureDetector(
                                  onTap: () =>
                                      editScheduleSettings(context, s),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(s.emoji,
                                            style: const TextStyle(
                                                fontSize: 30)),
                                      ),
                                      Positioned(
                                        right: -2,
                                        bottom: -2,
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            color: pinkSoft,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white,
                                                width: 2),
                                          ),
                                          child: const Icon(
                                              Icons.edit_rounded,
                                              size: 12,
                                              color: ink),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(s.name,
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: cute(21,
                                                    w: FontWeight.w900)),
                                          ),
                                          if (isToday) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets
                                                  .symmetric(
                                                  horizontal: 7,
                                                  vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                    0xFFFFD04D),
                                                borderRadius:
                                                BorderRadius.circular(
                                                    10),
                                              ),
                                              child: Text('TODAY',
                                                  style: cute(9,
                                                      w: FontWeight
                                                          .w900)),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                          '${daysLabel(s.days)} · ${s.entries.length} things',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: cute(13,
                                              w: FontWeight.w600,
                                              color: mutedInk)),
                                    ],
                                  ),
                                ),
                                RoundBtn(
                                  icon: Icons.edit_rounded,
                                  tooltip: 'Edit',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            EditPage(scheduleId: s.id)),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(
                                      Icons.more_vert_rounded,
                                      color: ink),
                                  onSelected: (v) => _menu(context, v, s),
                                  itemBuilder: (_) => [
                                    if (store.overrideToday?.id == s.id)
                                      const PopupMenuItem(
                                          value: 'unuse',
                                          child: Text(
                                              'Stop using for today'))
                                    else if (!isToday)
                                      const PopupMenuItem(
                                          value: 'use',
                                          child:
                                          Text('⭐ Use for today')),
                                    const PopupMenuItem(
                                        value: 'settings',
                                        child: Text(
                                            'Name, picture & days')),
                                    const PopupMenuItem(
                                        value: 'copy',
                                        child: Text('Duplicate')),
                                    const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete')),
                                  ],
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
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
//  EDIT PAGE: category panel on top, schedule table below
//  Cards can be dragged from the panel onto an hour, or moved between hours.
// =====================================================================

/// Keeps the dragged card's feedback just above the finger so it stays visible.
Offset _anchorAbove(Draggable<Object> d, BuildContext c, Offset position) =>
    const Offset(42, 90);

class EditPage extends StatefulWidget {
  final String scheduleId;
  const EditPage({super.key, required this.scheduleId});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late String catId;
  String? selectedActionId;
  String? draggingEntryId;

  // drag + auto-scroll
  final ScrollController scroll = ScrollController();
  final GlobalKey viewKey = GlobalKey();
  Offset? dragPos;
  Timer? scrollTimer;

  Schedule? get schedule {
    for (final s in store.schedules) {
      if (s.id == widget.scheduleId) return s;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    catId = store.categories.first.id;
  }

  @override
  void dispose() {
    scrollTimer?.cancel();
    scroll.dispose();
    super.dispose();
  }

  void _beginDrag({String? entryId, String? selectAction}) {
    setState(() {
      draggingEntryId = entryId;
      if (selectAction != null) selectedActionId = selectAction;
    });
    scrollTimer?.cancel();
    scrollTimer = Timer.periodic(
        const Duration(milliseconds: 16), (_) => _autoScroll());
  }

  void _endDrag() {
    scrollTimer?.cancel();
    scrollTimer = null;
    dragPos = null;
    if (mounted) setState(() => draggingEntryId = null);
  }

  /// Scrolls the table when the finger is near its top or bottom edge.
  void _autoScroll() {
    final p = dragPos;
    if (p == null || !scroll.hasClients) return;
    final box = viewKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    const zone = 90.0;
    const maxSpeed = 16.0;

    double delta = 0;
    if (p.dy >= top && p.dy < top + zone) {
      delta = -((top + zone - p.dy) / zone) * maxSpeed;
    } else if (p.dy > bottom - zone) {
      delta = (((p.dy - (bottom - zone)) / zone).clamp(0.0, 1.0)) * maxSpeed;
    }
    if (delta == 0) return;

    final target = (scroll.offset + delta)
        .clamp(scroll.position.minScrollExtent, scroll.position.maxScrollExtent)
        .toDouble();
    if (target != scroll.offset) scroll.jumpTo(target);
  }

  Widget _feedback(ActionItem a, Category cat, double w, double h) {
    return Material(
      type: MaterialType.transparency,
      child: Transform.scale(
        scale: 1.1,
        child: ActionCard(
          action: a,
          category: cat,
          width: w,
          height: h,
          highlight: true,
        ),
      ),
    );
  }

  /// Panel cards start dragging as soon as you drag DOWN, so swiping
  /// sideways still scrolls the panel.
  Widget _panelDrag(Widget card, ActionItem a, Category cat) {
    return Draggable<DragPayload>(
      data: DragPayload.action(a.id),
      affinity: Axis.vertical,
      dragAnchorStrategy: _anchorAbove,
      feedback: _feedback(a, cat, 80, 102),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      onDragStarted: () => _beginDrag(selectAction: a.id),
      onDragUpdate: (d) => dragPos = d.globalPosition,
      onDragEnd: (_) => _endDrag(),
      child: card,
    );
  }

  /// Cards already in the table: press & hold the card, then drag.
  Widget _entryDrag(Entry e, Widget card) {
    final a = store.actionOf(e.actionId);
    if (a == null) return card;
    return LongPressDraggable<DragPayload>(
      data: DragPayload.entry(e.id),
      delay: const Duration(milliseconds: 150),
      dragAnchorStrategy: _anchorAbove,
      feedback: _feedback(a, store.catOf(a.categoryId), 84, 104),
      childWhenDragging: card,
      onDragStarted: () => _beginDrag(entryId: e.id),
      onDragUpdate: (d) => dragPos = d.globalPosition,
      onDragEnd: (_) => _endDrag(),
      child: card,
    );
  }

  /// The little grip on a placed card: drag it right away, no holding.
  Widget? _entryHandle(Entry e) {
    final a = store.actionOf(e.actionId);
    if (a == null) return null;
    final grip = Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: softShadow,
      ),
      child: const Icon(Icons.drag_indicator_rounded, size: 18, color: ink),
    );
    return Draggable<DragPayload>(
      data: DragPayload.entry(e.id),
      dragAnchorStrategy: _anchorAbove,
      feedback: _feedback(a, store.catOf(a.categoryId), 84, 104),
      onDragStarted: () => _beginDrag(entryId: e.id),
      onDragUpdate: (d) => dragPos = d.globalPosition,
      onDragEnd: (_) => _endDrag(),
      child: grip,
    );
  }

  /// Called when a card is dropped on an hour row.
  void _drop(Schedule s, int hour, DragPayload p) {
    if (p.entryId != null) {
      // moving a card that is already in the schedule
      final i = s.entries.indexWhere((e) => e.id == p.entryId);
      if (i == -1) return;
      final e = s.entries[i];
      if (e.hour == hour) return;
      e.hour = hour;
      s.entries.removeAt(i);
      s.entries.add(e); // appears last in its new hour
      store.changed();
    } else if (p.actionId != null) {
      // new card from the panel
      s.entries.add(Entry(newId(), hour, p.actionId!));
      store.changed();
    }
  }

  void _place(Schedule s, int hour) {
    final a =
    selectedActionId == null ? null : store.actionOf(selectedActionId!);
    if (a == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Drag a card down to a time 👆',
            style: cute(15, color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    s.entries.add(Entry(newId(), hour, a.id));
    store.changed();
  }

  void _remove(Schedule s, Entry e) {
    s.entries.removeWhere((x) => x.id == e.id);
    store.changed();
  }

  Future<void> _renameCategory(Category c) async {
    final r = await askText(context, 'Category name', c.name);
    if (r != null && r.isNotEmpty) {
      c.name = r;
      store.changed();
    }
  }

  Future<void> _addAction(Category cat) async {
    final r = await showDialog<Object>(
      context: context,
      builder: (_) => ActionDialog(category: cat),
    );
    if (r is ActionItem) {
      store.actions.add(r);
      selectedActionId = r.id;
      store.changed();
    }
  }

  Future<void> _editAction(ActionItem a, Category cat) async {
    final r = await showDialog<Object>(
      context: context,
      builder: (_) => ActionDialog(category: cat, existing: a),
    );
    if (r == 'delete') {
      if (selectedActionId == a.id) selectedActionId = null;
      store.deleteAction(a);
    } else if (r is ActionItem) {
      a.name = r.name;
      a.emoji = r.emoji;
      store.changed();
    }
  }

  Widget _pill(Category k, double w) {
    final sel = k.id == catId;
    return GestureDetector(
      onTap: () => setState(() {
        catId = k.id;
        selectedActionId = null;
      }),
      onLongPress: () => _renameCategory(k),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: w,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: k.fill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: sel ? ink : Colors.white,
            width: sel ? 3 : 2,
          ),
          boxShadow: sel ? softShadow : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(k.emoji, style: const TextStyle(fontSize: 18)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(k.name, style: cute(10.5)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(Category cat, List<ActionItem> acts, ActionItem? selected) {
    final selectedHere =
    selected != null && selected.categoryId == cat.id ? selected : null;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: softShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 32) / 5 - 0.5;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final k in store.categories) _pill(k, w)],
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: Row(
              children: [
                Text('${cat.emoji} ${cat.name}', style: cute(16)),
                const Spacer(),
                if (selectedHere != null)
                  GestureDetector(
                    onTap: () => _editAction(selectedHere, cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: pinkSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text('Edit card ✏️', style: cute(12)),
                    ),
                  )
                else
                  Text('drag a card down ⬇️',
                      style: cute(11, w: FontWeight.w600, color: mutedInk)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 108,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                for (final a in acts)
                  Padding(
                    padding: const EdgeInsets.only(right: 10, bottom: 4),
                    child: _panelDrag(
                      ActionCard(
                        action: a,
                        category: cat,
                        width: 80,
                        height: 102,
                        selected: a.id == selectedActionId,
                        onTap: () => setState(() => selectedActionId = a.id),
                      ),
                      a,
                      cat,
                    ),
                  ),
                GestureDetector(
                  onTap: () => _addAction(cat),
                  child: Container(
                    width: 80,
                    height: 102,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F7),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: pinkMain, width: 2.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('➕', style: TextStyle(fontSize: 26)),
                        const SizedBox(height: 4),
                        Text('New', style: cute(13)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final s = schedule;
        if (s == null) {
          return const Scaffold(body: Center(child: Text('Schedule removed')));
        }
        final cat = store.catOf(catId);
        final acts = store.actions.where((a) => a.categoryId == catId).toList();
        final selected =
        selectedActionId == null ? null : store.actionOf(selectedActionId!);

        return Scaffold(
          body: CuteBackground(
            child: SafeArea(
              child: Column(
                children: [
                  CuteHeader(
                    title: '${s.emoji} ${s.name}',
                    subtitle: 'Edit mode ✏️ · ${daysLabel(s.days)}',
                    back: true,
                    actions: [
                      RoundBtn(
                        icon: Icons.tune_rounded,
                        tooltip: 'Name, picture & days',
                        onTap: () => editScheduleSettings(context, s),
                      ),
                      RoundBtn(
                        icon: Icons.visibility_rounded,
                        tooltip: 'View',
                        color: pinkSoft,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ViewPage(scheduleId: s.id)),
                        ),
                      ),
                    ],
                  ),
                  _panel(cat, acts, selected),
                  Expanded(
                    child: ScheduleTable(
                      controller: scroll,
                      viewKey: viewKey,
                      schedule: s,
                      editable: true,
                      draggingEntryId: draggingEntryId,
                      addColor: selected == null
                          ? null
                          : store.catOf(selected.categoryId).fill,
                      onAdd: (h) => _place(s, h),
                      onRemove: (e) => _remove(s, e),
                      onDrop: (h, p) => _drop(s, h, p),
                      wrapCard: _entryDrag,
                      handleBuilder: _entryHandle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
//  ADD / EDIT ACTION DIALOG (name + placeholder emoji)
// =====================================================================

class ActionDialog extends StatefulWidget {
  final Category category;
  final ActionItem? existing;
  const ActionDialog({super.key, required this.category, this.existing});

  @override
  State<ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<ActionDialog> {
  late final TextEditingController name;
  late String emoji;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.existing?.name ?? '');
    emoji = widget.existing?.emoji ?? '⭐';
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;

    return AlertDialog(
      shape: kDialogShape,
      title: Text(
        widget.existing == null ? 'New ${cat.name} card' : 'Edit card',
        style: cute(20),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: cat.fill,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: softShadow,
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 52)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Brush teeth',
                filled: true,
                fillColor: const Color(0xFFFFF0F7),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Placeholder picture',
                  style: cute(12, w: FontWeight.w600, color: mutedInk)),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in pickableEmojis)
                  GestureDetector(
                    onTap: () => setState(() => emoji = e),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: e == emoji ? cat.fill : const Color(0xFFF7F2FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: e == emoji ? ink : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () => Navigator.pop(context, 'delete'),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final n = name.text.trim().isEmpty ? cat.name : name.text.trim();
            Navigator.pop(
              context,
              ActionItem(widget.existing?.id ?? newId(), n, cat.id, emoji,
                  widget.existing?.asset),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// =====================================================================
//  VIEW PAGE: just the schedule + First / Then cards for the child
// =====================================================================

class ViewPage extends StatefulWidget {
  final String scheduleId;
  const ViewPage({super.key, required this.scheduleId});

  @override
  State<ViewPage> createState() => _ViewPageState();
}

class _ViewPageState extends State<ViewPage> {
  final Set<String> done = {};
  String? manualId; // card the child/parent tapped to make it "First"
  bool showIfThen = true;
  Timer? ticker;
  final GlobalKey currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = currentKey.currentContext;
      if (c != null) Scrollable.ensureVisible(c, alignment: 0.1);
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  /// Shown when this schedule is not the one used today, or was picked by hand.
  Widget _todayBar(Schedule sch, bool isChosen) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: isChosen
          ? Container(
        padding: const EdgeInsets.fromLTRB(14, 2, 6, 2),
        decoration: BoxDecoration(
          color: sunSoft,
          borderRadius: BorderRadius.circular(22),
          boxShadow: softShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text('⭐ Chosen for today', style: cute(14)),
            ),
            TextButton(
              onPressed: () {
                store.setTodayOverride(null);
                showToast(context, 'Back to the automatic schedule');
              },
              child: Text('Undo', style: cute(14, color: pinkMain)),
            ),
          ],
        ),
      )
          : FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: pinkMain,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          minimumSize: const Size.fromHeight(44),
        ),
        onPressed: () {
          store.setTodayOverride(sch.id);
          showToast(context, 'Using "${sch.name}" for today ⭐');
        },
        child: Text('⭐ Use this schedule for today',
            style: cute(15, color: Colors.white)),
      ),
    );
  }

  Widget _chip(String label, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    decoration: BoxDecoration(
      color: c,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(label, style: cute(18, w: FontWeight.w900)),
  );

  Widget _slot(String label, Color chipColor, Entry? e, double w, double h,
      {required String emptyEmoji, required String emptyText}) {
    final action = e == null ? null : store.actionOf(e.actionId);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _chip(label, chipColor),
        const SizedBox(height: 8),
        if (action != null)
          ActionCard(
            action: action,
            category: store.catOf(action.categoryId),
            width: w,
            height: h,
          )
        else
          Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F0FA),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: softShadow,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emptyEmoji, style: TextStyle(fontSize: w * 0.38)),
                const SizedBox(height: 4),
                Text(emptyText,
                    style: cute(13, w: FontWeight.w700, color: mutedInk)),
              ],
            ),
          ),
        if (e != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('${timeEmoji(e.hour)} ${hourText(e.hour)}',
                style: cute(14, w: FontWeight.w700, color: mutedInk)),
          ),
      ],
    );
  }

  Widget _ifThen(Entry? now, Entry? next, bool allDone) {
    final n = now;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: softShadow,
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _slot('First', pinkSoft, now, 124, 140,
                    emptyEmoji: allDone ? '🎉' : '🧸',
                    emptyText: allDone ? 'All done!' : 'Free time'),
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 84, 12, 0),
                  child: Icon(Icons.arrow_forward_rounded,
                      size: 38, color: pinkMain),
                ),
                _slot('Then', skySoft, next, 96, 112,
                    emptyEmoji: '🏁', emptyText: 'Nothing'),
              ],
            ),
          ),
          if (n != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: mintMain,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                setState(() {
                  done.add(n.id);
                  manualId = null;
                });
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Great job! ⭐',
                      style: cute(16, color: Colors.white)),
                  backgroundColor: mintMain,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 1),
                ));
              },
              child: Text('Done! 🎉', style: cute(20, color: Colors.white)),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        Schedule? s;
        for (final x in store.schedules) {
          if (x.id == widget.scheduleId) s = x;
        }
        if (s == null) {
          return const Scaffold(body: Center(child: Text('Schedule removed')));
        }
        final sch = s;

        final pending = sortedEntries(sch)
            .where((e) =>
        !done.contains(e.id) && store.actionOf(e.actionId) != null)
            .toList();
        final nowDate = DateTime.now();
        final hour = nowDate.hour;
        final isPick = todaySchedule()?.id == sch.id;
        final isChosen = store.overrideToday?.id == sch.id;

        Entry? now;
        Entry? next;
        final mi =
        manualId == null ? -1 : pending.indexWhere((e) => e.id == manualId);
        if (mi != -1) {
          now = pending[mi];
          next = mi + 1 < pending.length ? pending[mi + 1] : null;
        } else {
          final ni = pending.indexWhere((e) => e.hour == hour);
          if (ni != -1) {
            now = pending[ni];
            next = ni + 1 < pending.length ? pending[ni + 1] : null;
          } else {
            final up = pending.where((e) => e.hour > hour);
            next = up.isEmpty ? null : up.first;
          }
        }

        return Scaffold(
          body: CuteBackground(
            child: SafeArea(
              child: Column(
                children: [
                  CuteHeader(
                    title: '${sch.emoji} ${sch.name}',
                    subtitle: isPick
                        ? 'Today · ${weekdayNames[nowDate.weekday - 1]}'
                        : daysLabel(sch.days),
                    back: true,
                    actions: [
                      RoundBtn(
                        icon: Icons.apps_rounded,
                        tooltip: 'All schedules',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ScheduleListPage()),
                        ),
                      ),
                      RoundBtn(
                        icon: Icons.edit_rounded,
                        tooltip: 'Edit this schedule',
                        color: pinkSoft,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => EditPage(scheduleId: sch.id)),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'More',
                        padding: EdgeInsets.zero,
                        onSelected: (v) {
                          if (v == 'ifthen') {
                            setState(() => showIfThen = !showIfThen);
                          } else if (v == 'reset') {
                            setState(() {
                              done.clear();
                              manualId = null;
                            });
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'ifthen',
                            child: Text(showIfThen
                                ? 'Hide First & Then'
                                : 'Show First & Then'),
                          ),
                          const PopupMenuItem(
                            value: 'reset',
                            child: Text('Start over'),
                          ),
                        ],
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: softShadow,
                          ),
                          child: const Icon(Icons.more_horiz_rounded,
                              color: ink, size: 22),
                        ),
                      ),
                    ],
                  ),
                  if (!isPick || isChosen) _todayBar(sch, isChosen),
                  if (showIfThen) _ifThen(now, next, pending.isEmpty),
                  Expanded(
                    child: ScheduleTable(
                      schedule: sch,
                      doneIds: done,
                      highlightId: now?.id,
                      currentHour: hour,
                      currentKey: currentKey,
                      onTapEntry: (e) => setState(() {
                        done.remove(e.id);
                        manualId = e.id;
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}