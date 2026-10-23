import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_tts/flutter_tts.dart'; // REQUIRED FOR VOICE

// =============================================================================
//  FLOWER GARDEN  -  an autism-friendly 3D flower-picking game (native Flutter)
//
//  * ONE file. No packages except flutter_tts. No WebView.
//  * Custom 3D engine drawn with CustomPainter / Canvas.
//  * Includes Text-to-Speech & Certificate Generator.
//  * >>> ANIMALS: a cat, a little dinosaur and fish in a pond were added.
// =============================================================================

// ============================ CONSTANTS & DATA ===============================
const double _twoPi = math.pi * 2;
const double kNear = 0.3;
const double kPickRange = 1.9;

const Color kOut = Color(0xFF8C5E3F);
const Color kInk = Color(0xFF5A3B28);
const Color kCream = Color(0xFFFFF8E8);
const Color kMint = Color(0xFFCDEBD3);
const Color kLav = Color(0xFFDDD2F3);
const Color kPeach = Color(0xFFF9D9C4);
const Color kSkyBlue = Color(0xFFD3E8F8);
const Color kSun = Color(0xFFFFE7A3);
const Color kGood = Color(0xFFBFE3A8);
const Color kSkin = Color(0xFFFBD9C0);
const Color kShoe = Color(0xFFEBB08F);
const Color kBlue = Color(0xFFA9CDEB);
const Color kShirt = Color(0xFFFFF1B5);
const Color kEye = Color(0xFF5B3A29);

class FlowerType {
  final String name;
  final double h;
  final Color dot;
  const FlowerType(this.name, this.h, this.dot);
}

const List<FlowerType> kTypes = [
  FlowerType('White Trumpet Lily', 1.25, Color(0xFFFFFFFF)),
  FlowerType('Red Rose', 1.0, Color(0xFFE8606C)),
  FlowerType('Pink Magnolia', 1.15, Color(0xFFF4A6C0)),
  FlowerType('White Daisy', 0.8, Color(0xFFF8DF7B)),
  FlowerType('Red Hibiscus', 1.05, Color(0xFFF59E6B)),
];

const Map<String, Color> kNamedColors = {
  'White': Color(0xFFFFFFFF),
  'Red': Color(0xFFE8606C),
  'Pink': Color(0xFFF4A6C0),
  'Yellow': Color(0xFFF8DF7B),
  'Blue': Color(0xFF8EC5F0),
  'Green': Color(0xFF8CC08A),
  'Purple': Color(0xFFB9A3E3),
  'Orange': Color(0xFFF5B27A),
  'Black': Color(0xFF4A4A4A),
  'Gray': Color(0xFFC4C4C4),
  'Brown': Color(0xFFB5835A),
};

class Quiz {
  final String cat, q, fact;
  final List<String> options;
  const Quiz(this.cat, this.q, this.options, this.fact);
}

const List<List<Quiz>> kQuizzes = [
  // 0 - Lily
  [
    Quiz('Color', 'What color is this lily?', ['White', 'Blue', 'Green'],
        'This lily has white petals. Many people use white lilies at Easter.'),
    Quiz('Shape', 'What shape is a lily flower?', ['A trumpet', 'A square', 'A triangle'],
        'A lily is shaped like a trumpet. It is narrow at the bottom and wide at the top.'),
    Quiz('Habitat', 'Where does a lily grow?', ['In the soil', 'In the sky', 'In the sea'],
        'Lilies grow from a bulb under the soil.'),
    Quiz('Features', 'How does a lily smell?', ['Sweet', 'Like fish', 'Like smoke'],
        'Many lilies smell sweet. The smell can be strong.'),
    Quiz('Uses', 'What do people do with lilies?', ['Put them in a vase', 'Wear them as shoes', 'Cook them for dinner'],
        'People put lilies in vases. Lilies are not safe for cats to eat.'),
  ],
  // 1 - Rose
  [
    Quiz('Color', 'What color is this rose?', ['Red', 'Green', 'Blue'],
        'This rose is red. Roses can also be pink, white or yellow.'),
    Quiz('Shape', 'What does the middle of a rose look like?', ['A swirl', 'A square', 'A zigzag'],
        'The petals curl around the middle in a swirl.'),
    Quiz('Habitat', 'Where do roses grow?', ['In gardens', 'Under the sea', 'On ice'],
        'Roses grow in gardens. They like sunny places.'),
    Quiz('Features', 'What grows on a rose stem?', ['Thorns', 'Fur', 'Feathers'],
        'Rose stems have thorns. Thorns can be sharp, so be gentle.'),
    Quiz('Uses', 'What can be made from rose petals?', ['Perfume', 'Cars', 'Shoes'],
        'Some perfume is made from roses.'),
  ],
  // 2 - Magnolia
  [
    Quiz('Color', 'What color is this magnolia?', ['Pink', 'Black', 'Orange'],
        'This magnolia is pink. Some magnolias are white or purple.'),
    Quiz('Shape', 'What shape are many magnolia flowers?', ['Like a cup', 'Like a needle', 'Like a ladder'],
        'Many magnolia flowers look like a cup or a bowl.'),
    Quiz('Habitat', 'What does a magnolia grow on?', ['A tree', 'A rock', 'A fish'],
        'Magnolias grow on trees and big bushes.'),
    Quiz('Features', 'Are magnolia petals big or tiny?', ['Big', 'Tiny', 'There are none'],
        'Magnolia petals are big and thick.'),
    Quiz('Uses', 'Why do people plant magnolia trees?', ['To make gardens pretty', 'To build boats', 'To make soup'],
        'People plant magnolia trees to make gardens and parks pretty.'),
  ],
  // 3 - Daisy
  [
    Quiz('Color', 'What color is the middle of a daisy?', ['Yellow', 'Purple', 'Blue'],
        'The middle of a daisy is yellow. The petals are white.'),
    Quiz('Shape', 'What shape is a daisy?', ['Flat and round', 'Like a trumpet', 'Like a triangle'],
        'A daisy is flat and round. The petals go all around the middle.'),
    Quiz('Habitat', 'Where do daisies often grow?', ['In grass', 'In the sea', 'In a cave'],
        'Daisies often grow in grass in sunny places.'),
    Quiz('Features', 'When does a daisy open?', ['In the day', 'At night', 'Never'],
        'A daisy opens in the day and closes at night.'),
    Quiz('Uses', 'What can children make with daisies?', ['A daisy chain', 'A car', 'A phone'],
        'Children can link daisies together to make a daisy chain.'),
  ],
  // 4 - Hibiscus
  [
    Quiz('Color', 'What color is this hibiscus?', ['Red', 'Gray', 'Brown'],
        'This hibiscus is red. Some hibiscus flowers are pink, yellow or white.'),
    Quiz('Shape', 'What sticks out of the middle of a hibiscus?', ['A long thin part', 'A feather', 'A spoon'],
        'A long thin part sticks out of the middle. It has yellow dust called pollen.'),
    Quiz('Habitat', 'What weather do hibiscus like?', ['Warm', 'Very cold', 'Snowy'],
        'Hibiscus grow best in warm places. It is the national flower of Malaysia.'),
    Quiz('Features', 'How many petals does this hibiscus have?', ['5', '2', '20'],
        'Most hibiscus flowers have 5 big petals.'),
    Quiz('Uses', 'What can people make from some hibiscus flowers?', ['Tea', 'Shoes', 'Bricks'],
        'Some hibiscus flowers are used to make tea.'),
  ],
];

// ================================ MATH =======================================
double _hyp(double a, double b) => math.sqrt(a * a + b * b);
double _cl(double v, double a, double b) => v < a ? a : (v > b ? b : v);

class V3 {
  final double x, y, z;
  const V3(this.x, this.y, this.z);
}

class Cam {
  double tx = 0, ty = 0.9, tz = 5;
  double yaw = 0.35, pitch = 0.5, dist = 10;
  double gYaw = 0.35, uPitch = 0.5, uDist = 10;
  double px = 0, py = 0, pz = 0;
  double fx = 0, fy = 0, fz = -1;
  double rx = 1, rz = 0;
  double ux = 0, uy = 1, uz = 0;

  void compute() {
    final cy = math.cos(yaw), sy = math.sin(yaw), cp = math.cos(pitch), sp = math.sin(pitch);
    fx = -cp * sy;
    fy = -sp;
    fz = -cp * cy;
    rx = cy;
    rz = -sy;
    ux = -sy * sp;
    uy = cp;
    uz = -sp * cy;
    px = tx - fx * dist;
    py = ty - fy * dist;
    pz = tz - fz * dist;
  }
}

class Proj {
  final Cam cam;
  final double f, cx, cy;
  Proj(this.cam, this.f, this.cx, this.cy);

  V3 view(double x, double y, double z) {
    final dx = x - cam.px, dy = y - cam.py, dz = z - cam.pz;
    return V3(dx * cam.rx + dz * cam.rz, dx * cam.ux + dy * cam.uy + dz * cam.uz,
        dx * cam.fx + dy * cam.fy + dz * cam.fz);
  }

  Offset? pt(V3 p) {
    final v = view(p.x, p.y, p.z);
    if (v.z < kNear) return null;
    return Offset(cx + v.x / v.z * f, cy - v.y / v.z * f);
  }

  List<Offset> poly(List<V3> pts) {
    final v = pts.map((p) => view(p.x, p.y, p.z)).toList();
    final out = <V3>[];
    for (var i = 0; i < v.length; i++) {
      final a = v[i], b = v[(i + 1) % v.length];
      final ia = a.z >= kNear, ib = b.z >= kNear;
      if (ia) out.add(a);
      if (ia != ib) {
        final t = (kNear - a.z) / (b.z - a.z);
        out.add(V3(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, kNear));
      }
    }
    return out.map((p) => Offset(cx + p.x / p.z * f, cy - p.y / p.z * f)).toList();
  }
}

// ============================ WORLD OBJECTS ==================================
class Flower {
  final int type;
  final double x, z, ph;
  bool picked = false;
  Flower(this.type, this.x, this.z, this.ph);
}

class House {
  final double x, z, hx, hz, h, rh;
  final int wall, roof;
  final String door;
  const House(this.x, this.z, this.hx, this.hz, this.h, this.rh, this.wall, this.roof, this.door);
}

class Tree {
  final double x, z, sc;
  final Color col, col2;
  const Tree(this.x, this.z, this.sc, this.col, this.col2);
}

class Tuft {
  final double x, z, sc;
  const Tuft(this.x, this.z, this.sc);
}

class Patch {
  final List<V3> pts;
  final Color col;
  const Patch(this.pts, this.col);
}

class Butterfly {
  final double bx, bz, ph, sp;
  final Color col, col2;
  const Butterfly(this.bx, this.bz, this.ph, this.sp, this.col, this.col2);
}

class Flyer {
  final int type;
  final double x, z, t0;
  Flyer(this.type, this.x, this.z, this.t0);
}

class Player {
  double x = 0, z = 5, vx = 0, vz = 0, fx = 0, fz = 1, phase = 0, move = 0;
  CharView view = CharView.front;
  bool flip = false;
  double blinkT = 2.5, blinkOn = 0;
}

// >>> ANIMALS: pond, fish, and walking animals (cat = 0, dinosaur = 1) --------
class Pond {
  final double x, z, rx, rz;
  const Pond(this.x, this.z, this.rx, this.rz);
}

class Fish {
  final Pond pond;
  final double ph, sp, k;
  final Color col, col2;
  Fish(this.pond, this.ph, this.sp, this.k, this.col, this.col2);

  // returns [x, y, z, headingX, headingZ]
  List<double> at(double t) {
    final a = t * 0.5 * sp + ph;
    final x = pond.x + math.cos(a) * pond.rx * k;
    final z = pond.z + math.sin(a) * pond.rz * k;
    final s = sp < 0 ? -1.0 : 1.0;
    final hx = -math.sin(a) * pond.rx * k * s;
    final hz = math.cos(a) * pond.rz * k * s;
    final cyc = (t * 0.12 * sp.abs() + ph) % 1.0;
    final y = cyc < 0.08 ? math.sin(cyc / 0.08 * math.pi) * 0.55 : 0.0;
    return [x, y, z, hx, hz];
  }
}

class Animal {
  final int kind; // 0 = cat, 1 = dinosaur
  final double sp;
  double x, z, tx, tz;
  double dx = 1, dz = 0, ph = 0, wait = 1, move = 0, talk = 0, stuck = 0;
  Animal(this.kind, this.x, this.z, this.sp, this.ph)
      : tx = x,
        tz = z;
}
// <<< ANIMALS ----------------------------------------------------------------

// ============================== GAME ENGINE ==================================
class GardenEngine extends ChangeNotifier {
  GardenEngine({required this.isGirl}) {
    _build();
  }

  final bool isGirl;
  final math.Random rnd = math.Random();
  final Cam cam = Cam();
  Size size = const Size(800, 600);
  double get focal => 0.95 * math.min(size.width, size.height);

  double t = 0;
  bool calm = true, autoPick = false, questionsOn = true;
  bool mapMode = false, mapRotate = true, modal = false;
  double mapBlend = 0;
  final Set<String> pad = <String>{}, keys = <String>{};

  final Player player = Player();
  final List<House> houses = [];
  final List<Tree> trees = [];
  final List<Flower> flowers = [];
  final List<Tuft> tufts = [];
  final List<Patch> patches = [];
  final List<Butterfly> butterflies = [];
  final List<V3> pathPoly = [];
  final List<int> basket = [];
  final List<Flyer> flyers = [];
  // >>> ANIMALS
  final List<Pond> ponds = [];
  final List<Fish> fish = [];
  final List<Animal> animals = [];
  // <<< ANIMALS
  int picked = 0;
  final List<int> counts = [0, 0, 0, 0, 0];
  final List<bool> asked = [false, false, false, false, false];
  Flower? nearest;
  double nearD = 1e9;
  Flower? autoTarget;
  double autoTime = 0, dwell = 0;

  // callbacks to the UI
  void Function(String)? onToast;
  void Function(Flower)? onAsk;
  void Function(String)? onSound;
  void Function(Flower)? onCollected;
  void Function(String)? onAnimal; // >>> ANIMALS

  int get typesCollected => counts.where((c) => c > 0).length;

  // >>> ANIMALS: is a point inside the pond (with extra margin m)?
  bool _inPond(double x, double z, double m) {
    for (final pd in ponds) {
      final dx = (x - pd.x) / (pd.rx + m), dz = (z - pd.z) / (pd.rz + m);
      if (dx * dx + dz * dz < 1) return true;
    }
    return false;
  }

  void _build() {
    houses.addAll(const [
      House(-11, -6, 1.7, 1.5, 2.1, 1.3, 0xFFFFF0C4, 0xFFF4A9A8, 'x+'),
      House(5, 9.5, 1.6, 1.6, 2.0, 1.4, 0xFFCFE6F5, 0xFFC9B6E4, 'z-'),
      House(12.5, 3, 1.5, 1.8, 2.2, 1.2, 0xFFD4EFD8, 0xFFF7C9A0, 'x-'),
    ]);
    ponds.add(const Pond(-5, -7.5, 2.8, 1.9)); // >>> ANIMALS
    const greens = [
      [Color(0xFF9ED19A), Color(0xFFB6E0AA)],
      [Color(0xFFA8D8A0), Color(0xFFC0E8B2)],
      [Color(0xFF97CC9A), Color(0xFFB0DDAD)],
    ];
    const n = 40;
    for (var i = 0; i < n; i++) {
      final a = i / n * _twoPi + (rnd.nextDouble() - 0.5) * 0.05;
      final r = 17.8 + (rnd.nextDouble() - 0.5) * 0.8;
      final g = greens[i % 3];
      trees.add(Tree(math.cos(a) * r, math.sin(a) * r, 0.9 + rnd.nextDouble() * 0.3, g[0], g[1]));
    }
    cam.yaw = 0.35;
    cam.gYaw = 0.35;
    player.fx = math.sin(cam.yaw);
    player.fz = math.cos(cam.yaw);
    cam.tx = player.x;
    cam.tz = player.z;

    for (var type = 0; type < 5; type++) {
      for (var k = 0; k < 3; k++) {
        double bx = 0, bz = 0;
        var found = false;
        for (var tries = 0; tries < 400 && !found; tries++) {
          final a = rnd.nextDouble() * _twoPi;
          final r = math.sqrt(rnd.nextDouble()) * 14.5;
          final x = math.cos(a) * r, z = math.sin(a) * r;
          var ok = _hyp(x - player.x, z - player.z) > 3.5;
          for (final h in houses) {
            if ((x - h.x).abs() < h.hx + 1.6 && (z - h.z).abs() < h.hz + 1.6) ok = false;
          }
          for (final o in flowers) {
            if (_hyp(x - o.x, z - o.z) < 2.4) ok = false;
          }
          if (_inPond(x, z, 1.6)) ok = false; // >>> ANIMALS
          if (ok) {
            bx = x;
            bz = z;
            found = true;
          }
        }
        if (!found) {
          bx = (rnd.nextDouble() - 0.5) * 20;
          bz = (rnd.nextDouble() - 0.5) * 20;
        }
        flowers.add(Flower(type, bx, bz, rnd.nextDouble() * _twoPi));
      }
    }
    for (var i = 0; i < 100; i++) {
      final a = rnd.nextDouble() * _twoPi;
      final r = math.sqrt(rnd.nextDouble()) * 16.5;
      final x = math.cos(a) * r, z = math.sin(a) * r;
      var ok = true;
      for (final h in houses) {
        if ((x - h.x).abs() < h.hx + 1.2 && (z - h.z).abs() < h.hz + 1.2) ok = false;
      }
      if (_inPond(x, z, 0.6)) ok = false; // >>> ANIMALS
      if (ok) tufts.add(Tuft(x, z, 0.8 + rnd.nextDouble() * 0.7));
    }
    for (var i = 0; i < 30; i++) {
      final a = rnd.nextDouble() * _twoPi;
      final r = math.sqrt(rnd.nextDouble()) * 16;
      final cx = math.cos(a) * r, cz = math.sin(a) * r;
      final rad = 1.5 + rnd.nextDouble() * 2;
      final ph = rnd.nextDouble() * 6;
      final pts = <V3>[];
      for (var k = 0; k < 14; k++) {
        final aa = k / 14 * _twoPi;
        final rr = rad * (0.8 + 0.2 * math.sin(aa * 3 + ph));
        pts.add(V3(cx + math.cos(aa) * rr, 0, cz + math.sin(aa) * rr));
      }
      patches.add(Patch(pts, i.isEven ? const Color(0xFFCBE8B0) : const Color(0xFFB7DFA2)));
    }
    const cps = [
      [-17.0, 10.0], [-12.0, 6.5], [-7.0, 8.0], [-2.0, 3.5], [2.0, -0.5],
      [7.0, 1.5], [11.0, -4.5], [13.5, -9.0], [16.0, -12.0],
    ];
    final line = <List<double>>[];
    for (var i = 0; i < cps.length - 1; i++) {
      final p0 = cps[math.max(0, i - 1)], p1 = cps[i], p2 = cps[i + 1];
      final p3 = cps[math.min(cps.length - 1, i + 2)];
      for (var s = 0; s < 10; s++) {
        final tt = s / 10, t2 = tt * tt, t3 = t2 * tt;
        double c(int k) =>
            0.5 * ((2 * p1[k]) + (-p0[k] + p2[k]) * tt + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t2 +
                (-p0[k] + 3 * p1[k] - 3 * p2[k] + p3[k]) * t3);
        line.add([c(0), c(1)]);
      }
    }
    line.add(cps.last);
    final left = <V3>[], right = <V3>[];
    for (var i = 0; i < line.length; i++) {
      final a = line[math.max(0, i - 1)], b = line[math.min(line.length - 1, i + 1)];
      var dx = b[0] - a[0], dz = b[1] - a[1];
      final l = _hyp(dx, dz);
      if (l > 0) {
        dx /= l;
        dz /= l;
      }
      left.add(V3(line[i][0] - dz * 0.9, 0, line[i][1] + dx * 0.9));
      right.add(V3(line[i][0] + dz * 0.9, 0, line[i][1] - dx * 0.9));
    }
    pathPoly
      ..addAll(left)
      ..addAll(right.reversed);
    const bc = [
      [Color(0xFFC9B6E4), Color(0xFFE3D8F5)],
      [Color(0xFFF7C9A0), Color(0xFFFBE0C6)],
      [Color(0xFFBFE0F5), Color(0xFFDDF0FB)],
      [Color(0xFFF8E7A0), Color(0xFFFBF1C7)],
      [Color(0xFFF4B4CC), Color(0xFFF9D5E3)],
    ];
    for (var i = 0; i < 7; i++) {
      final c = bc[i % bc.length];
      butterflies.add(Butterfly((rnd.nextDouble() - 0.5) * 24, (rnd.nextDouble() - 0.5) * 24,
          rnd.nextDouble() * _twoPi, 0.7 + rnd.nextDouble() * 0.6, c[0], c[1]));
    }

    // >>> ANIMALS: fish in the pond, a cat and a little dinosaur on the grass
    final pond = ponds.first;
    const fishColors = [
      [Color(0xFFF5B27A), Color(0xFFF9D0A8)],
      [Color(0xFFF8DF7B), Color(0xFFFBEEB0)],
      [Color(0xFFF4A6C0), Color(0xFFF9CFDD)],
      [Color(0xFF8EC5F0), Color(0xFFBBDDF6)],
      [Color(0xFFE8606C), Color(0xFFF2A0A7)],
    ];
    for (var i = 0; i < 5; i++) {
      final fc = fishColors[i % fishColors.length];
      fish.add(Fish(pond, rnd.nextDouble() * _twoPi, (0.8 + rnd.nextDouble() * 0.5) * (i.isEven ? 1 : -1),
          0.35 + 0.1 * i, fc[0], fc[1]));
    }
    animals.add(Animal(0, -3, 6.5, 0.9, 0.0));
    animals.add(Animal(1, 6.5, -5, 0.6, 1.0));
    // <<< ANIMALS
  }

  void _collide(Player p) {
    const r = 0.32;
    for (final tr in trees) {
      final dx = p.x - tr.x, dz = p.z - tr.z, rr = 1.0 + r;
      final d2 = dx * dx + dz * dz;
      if (d2 < rr * rr) {
        final d = math.max(math.sqrt(d2), 0.0001);
        p.x = tr.x + dx / d * rr;
        p.z = tr.z + dz / d * rr;
      }
    }
    for (final h in houses) {
      final ex = h.hx + r, ez = h.hz + r, dx = p.x - h.x, dz = p.z - h.z;
      if (dx.abs() < ex && dz.abs() < ez) {
        final px = ex - dx.abs(), pz = ez - dz.abs();
        if (px < pz) {
          p.x = h.x + (dx < 0 ? -1 : 1) * ex;
        } else {
          p.z = h.z + (dz < 0 ? -1 : 1) * ez;
        }
      }
    }
    // >>> ANIMALS: the player cannot walk into the pond
    for (final pd in ponds) {
      final ax = pd.rx + r, az = pd.rz + r, dx = p.x - pd.x, dz = p.z - pd.z;
      final nd = _hyp(dx / ax, dz / az);
      if (nd < 1) {
        final ux = nd < 1e-4 ? 1.0 : dx / ax / nd;
        final uz = nd < 1e-4 ? 0.0 : dz / az / nd;
        p.x = pd.x + ux * ax * 1.002;
        p.z = pd.z + uz * az * 1.002;
      }
    }
    // <<< ANIMALS
    final d = _hyp(p.x, p.z);
    if (d > 17) {
      p.x *= 17 / d;
      p.z *= 17 / d;
    }
  }

  // >>> ANIMALS: keep animals out of houses and the pond
  void _animalSolid(Animal a) {
    for (final h in houses) {
      final ex = h.hx + 0.6, ez = h.hz + 0.6, dx = a.x - h.x, dz = a.z - h.z;
      if (dx.abs() < ex && dz.abs() < ez) {
        if (ex - dx.abs() < ez - dz.abs()) {
          a.x = h.x + (dx < 0 ? -1 : 1) * ex;
        } else {
          a.z = h.z + (dz < 0 ? -1 : 1) * ez;
        }
      }
    }
    for (final pd in ponds) {
      final ax = pd.rx + 0.5, az = pd.rz + 0.5, dx = a.x - pd.x, dz = a.z - pd.z;
      final nd = _hyp(dx / ax, dz / az);
      if (nd < 1) {
        final ux = nd < 1e-4 ? 1.0 : dx / ax / nd;
        final uz = nd < 1e-4 ? 0.0 : dz / az / nd;
        a.x = pd.x + ux * ax * 1.002;
        a.z = pd.z + uz * az * 1.002;
      }
    }
  }

  void _updateAnimals(double dt) {
    final p = player;
    for (final a in animals) {
      if (a.talk > 0) a.talk -= dt;
      if (a.wait > 0) {
        a.wait -= dt;
        a.move += (0 - a.move) * (1 - math.exp(-dt * 6));
      } else {
        final ddx = a.tx - a.x, ddz = a.tz - a.z, dd = _hyp(ddx, ddz);
        a.stuck += dt;
        if (dd < 0.2 || a.stuck > 8) {
          a.stuck = 0;
          a.tx = a.x;
          a.tz = a.z;
          a.wait = 1.5 + rnd.nextDouble() * 3;
          final ang = rnd.nextDouble() * _twoPi, rr = 1.5 + rnd.nextDouble() * 3.5;
          var nx = a.x + math.cos(ang) * rr, nz = a.z + math.sin(ang) * rr;
          final l = _hyp(nx, nz);
          if (l > 13) {
            nx *= 13 / l;
            nz *= 13 / l;
          }
          a.tx = nx;
          a.tz = nz;
        } else {
          a.dx = ddx / dd;
          a.dz = ddz / dd;
          a.x += a.dx * a.sp * dt;
          a.z += a.dz * a.sp * dt;
          a.move += (1 - a.move) * (1 - math.exp(-dt * 6));
          a.ph += dt * a.sp * (a.kind == 0 ? 6 : 4);
          _animalSolid(a);
        }
      }
      if (a.talk <= 0 && !modal && !mapMode && _hyp(a.x - p.x, a.z - p.z) < 2.0) {
        a.talk = 14;
        onAnimal?.call(a.kind == 0 ? 'Meow! The cat says hello.' : 'Rawr! The little dinosaur says hello.');
      }
    }
  }
  // <<< ANIMALS

  void update(double dt) {
    t += dt;
    final p = player;
    final canMove = !modal && !mapMode;
    bool d(String k) => pad.contains(k) || keys.contains(k);
    final ix = canMove ? ((d('right') ? 1 : 0) - (d('left') ? 1 : 0)).toDouble() : 0.0;
    final iy = canMove ? ((d('up') ? 1 : 0) - (d('down') ? 1 : 0)).toDouble() : 0.0;
    final sy = math.sin(cam.yaw), cy = math.cos(cam.yaw);
    double wx = 0, wz = 0;
    if (ix != 0 || iy != 0) {
      autoTarget = null;
      wx = cy * ix - sy * iy;
      wz = -sy * ix - cy * iy;
      final l = _hyp(wx, wz);
      if (l > 1) {
        wx /= l;
        wz /= l;
      }
    } else if (autoTarget != null && canMove) {
      final f = autoTarget!;
      final dx = f.x - p.x, dz = f.z - p.z, dd = _hyp(dx, dz);
      autoTime += dt;
      if (f.picked || autoTime > 15) {
        autoTarget = null;
      } else if (dd < 1.2) {
        autoTarget = null;
        tryPick(f);
      } else {
        wx = dx / dd;
        wz = dz / dd;
      }
    }
    final spd = calm ? 1.6 : 3.6;
    final k = 1 - math.exp(-dt * 5);
    p.vx += (wx * spd - p.vx) * k;
    p.vz += (wz * spd - p.vz) * k;
    p.x += p.vx * dt;
    p.z += p.vz * dt;
    _collide(p);
    final sp = _hyp(p.vx, p.vz);
    if (sp > 0.12) {
      final kf = 1 - math.exp(-dt * 8);
      p.fx += (p.vx / sp - p.fx) * kf;
      p.fz += (p.vz / sp - p.fz) * kf;
      final l = _hyp(p.fx, p.fz);
      if (l > 0) {
        p.fx /= l;
        p.fz /= l;
      }
    }
    p.move += (_cl(sp / 1.6, 0, 1.3) - p.move) * (1 - math.exp(-dt * 6));
    p.phase += dt * sp * 3.4;
    p.blinkT -= dt;
    if (p.blinkT <= 0) {
      p.blinkOn = 0.14;
      p.blinkT = 2.5 + rnd.nextDouble() * 2.5;
    }
    if (p.blinkOn > 0) p.blinkOn -= dt;

    final rx = math.cos(cam.yaw), rz = -math.sin(cam.yaw);
    final fgx = -math.sin(cam.yaw), fgz = -math.cos(cam.yaw);
    final a = p.fx * rx + p.fz * rz, b = p.fx * fgx + p.fz * fgz;
    final ra = a.abs() / (b.abs() + 1e-4);
    if (p.view == CharView.side) {
      if (ra < 0.55) p.view = b > 0 ? CharView.back : CharView.front;
    } else if (ra > 0.9) {
      p.view = CharView.side;
    } else {
      p.view = b > 0 ? CharView.back : CharView.front;
    }
    if (p.view == CharView.side && a.abs() > 0.15) p.flip = a < 0;

    Flower? best;
    var bd = 1e9;
    for (final f in flowers) {
      if (f.picked) continue;
      final dd = _hyp(f.x - p.x, f.z - p.z);
      if (dd < bd) {
        bd = dd;
        best = f;
      }
    }
    nearest = best;
    nearD = bd;
    if (autoPick && !modal && !mapMode && best != null && bd < 1.4) {
      dwell += dt;
      if (dwell > 0.6) {
        dwell = 0;
        tryPick(best);
      }
    } else {
      dwell = 0;
    }

    flyers.removeWhere((f) {
      if (t - f.t0 > 0.9) {
        basket.add(f.type);
        return true;
      }
      return false;
    });

    _updateAnimals(dt); // >>> ANIMALS

    final trans = (mapBlend - (mapMode ? 1 : 0)).abs() > 0.02;
    mapBlend += ((mapMode ? 1.0 : 0.0) - mapBlend) * (1 - math.exp(-dt * 2));
    final kp = 1 - math.exp(-dt * (trans ? 1.6 : 2.6));
    final ka = 1 - math.exp(-dt * (trans ? 1.6 : 3.2));
    final gx = mapMode ? 0.0 : p.x, gz = mapMode ? 0.0 : p.z, gy = mapMode ? 0.0 : 0.9;
    cam.tx += (gx - cam.tx) * kp;
    cam.ty += (gy - cam.ty) * kp;
    cam.tz += (gz - cam.tz) * kp;
    if (mapMode && mapRotate && mapBlend > 0.6) cam.gYaw += 0.09 * dt;
    final mapDist = 20.5 * focal / (0.5 * math.min(size.width, size.height));
    cam.yaw += (cam.gYaw - cam.yaw) * ka;
    cam.pitch += ((mapMode ? 1.5 : cam.uPitch) - cam.pitch) * ka;
    cam.dist += ((mapMode ? mapDist : cam.uDist) - cam.dist) * ka;
    notifyListeners();
  }

  void pickAction() {
    if (modal || mapMode) return;
    final f = nearest;
    if (f == null) {
      onToast?.call('All flowers are picked.');
      return;
    }
    if (nearD <= kPickRange) {
      tryPick(f);
    } else {
      autoTarget = f;
      autoTime = 0;
      onToast?.call('Walking to the glowing flower.');
    }
  }

  void tryPick(Flower f) {
    if (f.picked || modal) return;
    autoTarget = null;
    if (questionsOn && !asked[f.type]) {
      asked[f.type] = true;
      modal = true;
      onAsk?.call(f);
    } else {
      collect(f);
    }
  }

  void collect(Flower f) {
    if (f.picked) return;
    f.picked = true;
    picked++;
    counts[f.type]++;
    flyers.add(Flyer(f.type, f.x, f.z, t));
    onSound?.call('pop');
    onCollected?.call(f);
  }

  void toggleMap() {
    if (modal) return;
    mapMode = !mapMode;
    mapRotate = true;
    autoTarget = null;
    if (mapMode) onToast?.call('This is the map. Touch it to stop turning.');
  }
}

// ============================ DRAWING HELPERS ================================
final Paint _pf = Paint()
  ..style = PaintingStyle.fill
  ..isAntiAlias = true;
final Paint _ps = Paint()
  ..style = PaintingStyle.stroke
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round
  ..isAntiAlias = true;

void _path(Canvas c, Path p, Color fill, {double lw = 0.045}) {
  _pf.color = fill;
  c.drawPath(p, _pf);
  _ps.color = kOut;
  _ps.strokeWidth = lw;
  c.drawPath(p, _ps);
}

void _strokeP(Canvas c, Path p, Color col, double w) {
  _ps.color = col;
  _ps.strokeWidth = w;
  c.drawPath(p, _ps);
}

void _lineW(Canvas c, Offset a, Offset b, double w, Color col) {
  _ps.color = col;
  _ps.strokeWidth = w;
  c.drawLine(a, b, _ps);
}

void _oval(Canvas c, double cx, double cy, double rx, double ry, Color fill,
    {double lw = 0.045, double rot = 0}) {
  c.save();
  c.translate(cx, cy);
  if (rot != 0) c.rotate(rot);
  final r = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
  _pf.color = fill;
  c.drawOval(r, _pf);
  if (lw > 0) {
    _ps.color = kOut;
    _ps.strokeWidth = lw;
    c.drawOval(r, _ps);
  }
  c.restore();
}

void _circ(Canvas c, double x, double y, double r, Color fill, {double lw = 0.045}) =>
    _oval(c, x, y, r, r, fill, lw: lw);

void _petal(Canvas c, double ang, double len, double wid, Color fill, double lw, [double off = 0]) {
  c.save();
  c.rotate(ang);
  _oval(c, off + len / 2, 0, len / 2, wid / 2, fill, lw: lw);
  c.restore();
}

// ------------------------------- FLOWERS -------------------------------------
void drawFlowerHead(Canvas c, int type, [double lw = 0.045]) {
  switch (type) {
    case 0: // White Trumpet Lily
      c.save();
      c.translate(0, -0.22);
      _petal(c, -2.5, 0.46, 0.2, const Color(0xFFFFFDF8), lw);
      _petal(c, -0.64, 0.46, 0.2, const Color(0xFFFFFDF8), lw);
      _petal(c, -1.57, 0.5, 0.22, const Color(0xFFFFFFFF), lw);
      c.restore();
      final tp = Path()
        ..moveTo(-0.06, 0.32)
        ..quadraticBezierTo(-0.1, 0.0, -0.34, -0.22)
        ..quadraticBezierTo(0, -0.42, 0.34, -0.22)
        ..quadraticBezierTo(0.1, 0.0, 0.06, 0.32)
        ..close();
      _path(c, tp, const Color(0xFFFFFFFF), lw: lw);
      _oval(c, 0, -0.22, 0.3, 0.08, const Color(0xFFF7F1B8), lw: lw);
      for (final k in const [-1.0, 0.0, 1.0]) {
        _lineW(c, const Offset(0, -0.22), Offset(k * 0.1, -0.46), lw * 0.7, kOut);
        _circ(c, k * 0.1, -0.47, 0.032, const Color(0xFFF5C86B), lw: lw * 0.7);
      }
      break;
    case 1: // Red Rose
      for (var k = 0; k < 6; k++) {
        final a = k / 6 * _twoPi;
        _circ(c, math.cos(a) * 0.18, math.sin(a) * 0.18, 0.15, const Color(0xFFEE8A92), lw: lw);
      }
      _circ(c, 0, 0, 0.21, const Color(0xFFE9737F), lw: lw);
      final sp = Path();
      for (var a = 0.0; a < 10; a += 0.3) {
        final r = 0.02 + a * 0.016;
        final x = math.cos(a) * r, y = math.sin(a) * r;
        if (a == 0) {
          sp.moveTo(x, y);
        } else {
          sp.lineTo(x, y);
        }
      }
      _strokeP(c, sp, const Color(0xFFB8505F), lw * 0.8);
      break;
    case 2: // Pink Magnolia
      c.save();
      c.translate(0, 0.12);
      _petal(c, -1.57 - 1.15, 0.52, 0.3, const Color(0xFFF4B4CC), lw);
      _petal(c, -1.57 + 1.15, 0.52, 0.3, const Color(0xFFF4B4CC), lw);
      _petal(c, -1.57 - 0.6, 0.58, 0.34, const Color(0xFFF8C7DA), lw);
      _petal(c, -1.57 + 0.6, 0.58, 0.34, const Color(0xFFF8C7DA), lw);
      _petal(c, -1.57, 0.64, 0.38, const Color(0xFFFBD6E4), lw);
      c.restore();
      final bowl = Path()
        ..moveTo(-0.22, 0.14)
        ..arcTo(Rect.fromCenter(center: const Offset(0, 0.14), width: 0.44, height: 0.24), math.pi, -math.pi, false)
        ..close();
      _path(c, bowl, const Color(0xFFF8C7DA), lw: lw);
      break;
    case 3: // White Daisy
      for (var k = 0; k < 14; k++) {
        _petal(c, k / 14 * _twoPi, 0.3, 0.11, const Color(0xFFFFFFFF), lw, 0.08);
      }
      _circ(c, 0, 0, 0.13, const Color(0xFFF8DF7B), lw: lw);
      for (final d in const [Offset(-0.04, -0.03), Offset(0.05, 0.0), Offset(-0.01, 0.05)]) {
        _pf.color = const Color(0xFFE9C75C);
        c.drawCircle(d, 0.017, _pf);
      }
      break;
    default: // Red Hibiscus
      for (var k = 0; k < 5; k++) {
        _petal(c, k / 5 * _twoPi - 1.57, 0.4, 0.36, const Color(0xFFF07F8A), lw);
      }
      _circ(c, 0, 0, 0.11, const Color(0xFFC9505E), lw: lw);
      final st = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(0.12, -0.1, 0.22, -0.28);
      _strokeP(c, st, kOut, lw * 0.8);
      for (final d in const [Offset(0.22, -0.3), Offset(0.28, -0.25), Offset(0.17, -0.32)]) {
        _circ(c, d.dx, d.dy, 0.035, const Color(0xFFF8DF7B), lw: lw * 0.8);
      }
  }
}

void _leaf(Canvas c, double x, double y, double ang, double len, double w) {
  c.save();
  c.translate(x, y);
  c.rotate(ang);
  final p = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(len * 0.5, -w, len, 0)
    ..quadraticBezierTo(len * 0.5, w, 0, 0);
  _path(c, p, const Color(0xFFB3DBA3));
  c.restore();
}

void drawFlowerPlant(Canvas c, int type, double sway) {
  final fh = kTypes[type].h;
  c.save();
  c.rotate(sway);
  final stem = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(0.06, -fh * 0.5, 0, -fh);
  _strokeP(c, stem, kOut, 0.14);
  _strokeP(c, stem, const Color(0xFF9BCB93), 0.08);
  _leaf(c, 0.03, -fh * 0.28, -0.5, 0.4, 0.11);
  _leaf(c, 0.02, -fh * 0.5, -2.64, 0.38, 0.1);
  if (type == 1) {
    for (final t in const [Offset(0.07, 0.25), Offset(-0.07, 0.42), Offset(0.07, 0.6)]) {
      _circ(c, t.dx, -fh * t.dy, 0.045, const Color(0xFFEBD9A8));
    }
  }
  c.save();
  c.translate(0, -fh);
  drawFlowerHead(c, type);
  c.restore();
  c.restore();
}

// -------------------------------- TREES etc. ---------------------------------
void _drawTree(Canvas c, Tree tr) {
  c.save();
  c.scale(tr.sc);
  final trunk = Path()
    ..moveTo(-0.24, 0)
    ..lineTo(-0.2, -1.7)
    ..lineTo(0.2, -1.7)
    ..lineTo(0.24, 0)
    ..close();
  _path(c, trunk, const Color(0xFFCDA67F), lw: 0.05);
  const blobs = [
    [-0.75, -2.4, 0.85],
    [0.75, -2.4, 0.85],
    [0.0, -3.25, 1.0],
    [0.0, -2.5, 1.1],
  ];
  _pf.color = kOut;
  for (final b in blobs) {
    c.drawCircle(Offset(b[0], b[1]), b[2] + 0.05, _pf);
  }
  _pf.color = tr.col;
  for (final b in blobs) {
    c.drawCircle(Offset(b[0], b[1]), b[2], _pf);
  }
  _pf.color = tr.col2;
  c.drawCircle(const Offset(-0.45, -3.1), 0.32, _pf);
  c.drawCircle(const Offset(0.5, -2.25), 0.22, _pf);
  c.restore();
}

void _drawTuft(Canvas c) {
  for (var i = -1; i <= 1; i++) {
    final p = Path()
      ..moveTo(i * 0.07, 0)
      ..quadraticBezierTo(i * 0.12, -0.18, i * 0.22, -0.3 + i.abs() * 0.08);
    _strokeP(c, p, const Color(0xFF8DC17E), 0.045);
  }
}

void _drawButterfly(Canvas c, Butterfly b, double flap) {
  c.scale(1.4);
  for (final sg in const [-1.0, 1.0]) {
    c.save();
    c.scale(sg * flap, 1);
    _oval(c, 0.1, -0.06, 0.13, 0.1, b.col, lw: 0.02, rot: -0.5);
    _oval(c, 0.08, 0.07, 0.09, 0.07, b.col2, lw: 0.02, rot: 0.5);
    c.restore();
  }
  _oval(c, 0, 0, 0.025, 0.1, kOut, lw: 0);
  final an = Path()
    ..moveTo(0, -0.09)
    ..quadraticBezierTo(-0.04, -0.17, -0.07, -0.18)
    ..moveTo(0, -0.09)
    ..quadraticBezierTo(0.04, -0.17, 0.07, -0.18);
  _strokeP(c, an, kOut, 0.015);
}

// ------------------------------ CHARACTERS -----------------------------------
enum CharView { front, back, side }

class CharPose {
  final bool girl, flip, blink;
  final CharView view;
  final double phase, move, t;
  final List<int> basket;
  const CharPose({
    required this.girl,
    this.view = CharView.front,
    this.flip = false,
    this.blink = false,
    this.phase = 0,
    this.move = 0,
    this.t = 0,
    this.basket = const [],
  });
}

Offset _limb(Canvas c, double x, double y, double ang, double len, double w, Color fill) {
  final s = Offset(x, y), e = Offset(x + math.sin(ang) * len, y + math.cos(ang) * len);
  _lineW(c, s, e, w + 0.07, kOut);
  _lineW(c, s, e, w, fill);
  return e;
}

void _seg(Canvas c, Offset a, Offset b, double w, Color fill) {
  _lineW(c, a, b, w + 0.06, kOut);
  _lineW(c, a, b, w, fill);
}

void _drawBasket(Canvas c, double hx, double hy, List<int> list, double sway) {
  c.save();
  c.translate(hx, hy);
  c.rotate(sway);
  const top = 0.12;
  final handle = Path()
    ..moveTo(-0.2, top)
    ..quadraticBezierTo(0, -0.26, 0.2, top);
  _strokeP(c, handle, kOut, 0.1);
  _strokeP(c, handle, const Color(0xFFD9AE6E), 0.05);
  final n = math.min(list.length, 15);
  for (var i = 0; i < n; i++) {
    final a = (((i * 0.618034) % 1.0) - 0.5) * 1.5;
    final len = 0.34 + ((i * 7) % 5) * 0.06;
    final ex = math.sin(a) * len * 1.1, ey = top - math.cos(a) * len;
    final sp = Path()
      ..moveTo(math.sin(a) * 0.06, top + 0.02)
      ..lineTo(ex, ey);
    _strokeP(c, sp, kOut, 0.07);
    _strokeP(c, sp, const Color(0xFF9BCB93), 0.035);
    c.save();
    c.translate(ex, ey);
    c.rotate(a * 0.5);
    c.scale(0.4);
    drawFlowerHead(c, list[i], 0.1);
    c.restore();
  }
  final body = Path()
    ..moveTo(-0.26, top)
    ..lineTo(0.26, top)
    ..lineTo(0.2, top + 0.3)
    ..quadraticBezierTo(0, top + 0.37, -0.2, top + 0.3)
    ..close();
  _path(c, body, const Color(0xFFE8C690));
  for (final f in const [0.33, 0.66]) {
    _lineW(c, Offset(-0.25 + f * 0.05, top + 0.3 * f), Offset(0.25 - f * 0.05, top + 0.3 * f), 0.025,
        const Color(0xFFB88B4F));
  }
  for (var k = -2; k <= 2; k++) {
    _lineW(c, Offset(k * 0.09, top + 0.02), Offset(k * 0.075, top + 0.31), 0.025, const Color(0xFFB88B4F));
  }
  final rim = Path()..addRect(const Rect.fromLTRB(-0.29, top - 0.03, 0.29, top + 0.05));
  _path(c, rim, const Color(0xFFD9AE6E));
  c.restore();
}

void _hairFlower(Canvas c, double x, double y) {
  for (var i = 0; i < 5; i++) {
    final a = i / 5 * _twoPi;
    _circ(c, x + math.cos(a) * 0.065, y + math.sin(a) * 0.065, 0.055, const Color(0xFFFFFFFF), lw: 0.03);
  }
  _circ(c, x, y, 0.04, const Color(0xFFF8DF7B), lw: 0.03);
}

void _blush(Canvas c, double x, double y) {
  _pf.color = const Color.fromRGBO(246, 150, 170, 0.45);
  c.drawCircle(Offset(x, y), 0.05, _pf);
}

void _eye(Canvas c, double x, double y, bool blink) {
  if (blink) {
    final p = Path()
      ..moveTo(x - 0.045, y)
      ..quadraticBezierTo(x, y + 0.03, x + 0.045, y);
    _strokeP(c, p, kEye, 0.03);
  } else {
    _oval(c, x, y, 0.035, 0.047, kEye, lw: 0);
    _pf.color = const Color(0xFFFFFFFF);
    c.drawCircle(Offset(x + 0.01, y - 0.015), 0.011, _pf);
  }
}

void _smile(Canvas c, double x, double y, double r, double start, double sweep) {
  _ps.color = kEye;
  _ps.strokeWidth = 0.03;
  c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r), start, sweep, false, _ps);
}

void drawCharacter(Canvas c, CharPose p) {
  final sw = math.sin(p.phase) * p.move * 0.8;
  final bob = math.sin(p.phase).abs() * 0.025 * p.move + math.sin(p.t * 1.6) * 0.006;
  c.save();
  if (p.flip) c.scale(-1, 1);
  c.translate(0, -bob);
  if (p.view == CharView.side) {
    _charSide(c, p, sw);
  } else {
    _charFB(c, p, sw, p.view == CharView.back);
  }
  c.restore();
}

void _charFB(Canvas c, CharPose p, double sw, bool back) {
  final girl = p.girl;
  final sgn = back ? -1.0 : 1.0;
  final hair = girl ? const Color(0xFFB9805A) : const Color(0xFF8E6A4A);
  final lL = math.max(0.0, math.sin(p.phase)) * 0.07 * p.move;
  final lR = math.max(0.0, -math.sin(p.phase)) * 0.07 * p.move;
  final legCol = girl ? kSkin : kBlue;
  _limb(c, -0.1, -0.5, 0, 0.5 - lL, 0.09, legCol);
  _limb(c, 0.1, -0.5, 0, 0.5 - lR, 0.09, legCol);
  _oval(c, -0.1, -lL - 0.02, 0.1, 0.055, kShoe);
  _oval(c, 0.1, -lR - 0.02, 0.1, 0.055, kShoe);
  // free arm
  final fh = _limb(c, 0.19 * sgn, -1.04, sgn * (0.22 + sw * 0.4), 0.5, 0.08, girl ? kSkin : kShirt);
  _circ(c, fh.dx, fh.dy, 0.055, kSkin);
  if (girl) {
    final dress = Path()
      ..moveTo(-0.17, -1.1)
      ..lineTo(0.17, -1.1)
      ..lineTo(0.2, -0.93)
      ..quadraticBezierTo(0.33, -0.7, 0.4, -0.42)
      ..lineTo(-0.4, -0.42)
      ..quadraticBezierTo(-0.33, -0.7, -0.2, -0.93)
      ..close();
    _path(c, dress, const Color(0xFFF7B8CF));
    _lineW(c, const Offset(-0.39, -0.47), const Offset(0.39, -0.47), 0.03, const Color(0xFFF29CBD));
    _pf.color = const Color(0xFFFFF4F8);
    for (final d in const [Offset(-0.15, -0.7), Offset(0.1, -0.78), Offset(0.2, -0.62), Offset(-0.05, -0.58), Offset(-0.26, -0.55)]) {
      c.drawCircle(d, 0.028, _pf);
    }
    for (final s in const [-1.0, 1.0]) {
      final bow = Path()
        ..moveTo(0, -0.95)
        ..lineTo(s * 0.11, -1.0)
        ..lineTo(s * 0.11, -0.9)
        ..close();
      _path(c, bow, const Color(0xFFF29CBD));
    }
    _circ(c, 0, -0.95, 0.03, const Color(0xFFF29CBD));
  } else {
    final shirt = Path()
      ..moveTo(-0.17, -1.1)
      ..lineTo(0.17, -1.1)
      ..lineTo(0.2, -0.6)
      ..lineTo(-0.2, -0.6)
      ..close();
    _path(c, shirt, kShirt);
    final pants = Path()
      ..moveTo(-0.2, -0.78)
      ..lineTo(0.2, -0.78)
      ..lineTo(0.22, -0.45)
      ..lineTo(-0.22, -0.45)
      ..close();
    _path(c, pants, kBlue);
    if (!back) {
      final bib = Path()..addRRect(RRect.fromLTRBR(-0.11, -1.0, 0.11, -0.76, const Radius.circular(0.04)));
      _path(c, bib, kBlue);
      _circ(c, 0, -0.88, 0.025, const Color(0xFFF8DF7B), lw: 0.02);
    }
    _seg(c, const Offset(-0.1, -1.0), const Offset(-0.12, -1.1), 0.04, kBlue);
    _seg(c, const Offset(0.1, -1.0), const Offset(0.12, -1.1), 0.04, kBlue);
  }
  if (girl) {
    // pigtails
    final ps = math.sin(p.phase + 1) * 0.15 * p.move + math.sin(p.t * 1.2) * 0.03;
    for (final s in const [-1.0, 1.0]) {
      c.save();
      c.translate(0.31 * s, -1.38);
      c.rotate(-s * 0.3 + ps);
      _oval(c, 0, 0.2, 0.1, 0.21, hair);
      c.restore();
    }
  }
  // head
  if (!back) {
    _circ(c, 0, -1.32, 0.3, kSkin);
    final hp = Path()
      ..moveTo(-0.31, -1.32)
      ..arcTo(Rect.fromCircle(center: const Offset(0, -1.32), radius: 0.31), math.pi, math.pi, false)
      ..quadraticBezierTo(0.22, -1.52, 0.08, -1.44)
      ..quadraticBezierTo(-0.08, -1.58, -0.31, -1.32)
      ..close();
    _path(c, hp, hair);
    if (!girl) {
      final tuft = Path()
        ..moveTo(-0.06, -1.6)
        ..quadraticBezierTo(0.02, -1.78, 0.12, -1.6)
        ..close();
      _path(c, tuft, hair);
    }
    _blush(c, -0.19, -1.2);
    _blush(c, 0.19, -1.2);
    _eye(c, -0.11, -1.3, p.blink);
    _eye(c, 0.11, -1.3, p.blink);
    _smile(c, 0, -1.25, 0.075, 0.15 * math.pi, 0.7 * math.pi);
  } else {
    _circ(c, 0, -1.32, 0.31, hair);
    final part = Path()
      ..moveTo(0, -1.62)
      ..quadraticBezierTo(0.03, -1.45, 0, -1.28);
    _strokeP(c, part, const Color(0xFFA06D48), 0.03);
    if (!girl) {
      final tuft = Path()
        ..moveTo(-0.06, -1.6)
        ..quadraticBezierTo(0.02, -1.78, 0.12, -1.6)
        ..close();
      _path(c, tuft, hair);
    }
  }
  if (girl) {
    for (final s in const [-1.0, 1.0]) {
      _circ(c, 0.31 * s, -1.4, 0.06, const Color(0xFFF28DB2));
    }
    _hairFlower(c, -0.2 * sgn, -1.54);
  }
  // basket arm + woven basket
  final bh = _limb(c, -0.19 * sgn, -1.04, -0.34 * sgn + sw * 0.04 * sgn, 0.5, 0.08, girl ? kSkin : kShirt);
  _drawBasket(c, bh.dx, bh.dy + 0.03, p.basket, -sw * 0.03);
}

void _charSide(Canvas c, CharPose p, double sw) {
  final girl = p.girl;
  final hair = girl ? const Color(0xFFB9805A) : const Color(0xFF8E6A4A);
  const skin2 = Color(0xFFF1C9AD);
  final farLeg = girl ? skin2 : const Color(0xFF8DB6DB);
  final nearLeg = girl ? kSkin : kBlue;
  var e = _limb(c, 0, -0.5, -sw * 0.7, 0.5, 0.09, farLeg);
  _oval(c, e.dx + 0.04, e.dy - 0.02, 0.11, 0.055, kShoe);
  e = _limb(c, 0, -0.5, sw * 0.7, 0.5, 0.09, nearLeg);
  _oval(c, e.dx + 0.04, e.dy - 0.02, 0.11, 0.055, kShoe);
  _limb(c, 0, -1.04, -sw * 0.5 - 0.05, 0.5, 0.08, girl ? skin2 : const Color(0xFFE9D79A));
  if (girl) {
    final dress = Path()
      ..moveTo(-0.15, -1.1)
      ..lineTo(0.15, -1.1)
      ..lineTo(0.17, -0.93)
      ..quadraticBezierTo(0.27, -0.7, 0.31, -0.42)
      ..lineTo(-0.31, -0.42)
      ..quadraticBezierTo(-0.27, -0.7, -0.17, -0.93)
      ..close();
    _path(c, dress, const Color(0xFFF7B8CF));
    _lineW(c, const Offset(-0.3, -0.47), const Offset(0.3, -0.47), 0.03, const Color(0xFFF29CBD));
    _pf.color = const Color(0xFFFFF4F8);
    for (final d in const [Offset(-0.1, -0.7), Offset(0.08, -0.76), Offset(0.15, -0.6), Offset(-0.12, -0.56)]) {
      c.drawCircle(d, 0.026, _pf);
    }
    final bow = Path()
      ..moveTo(-0.15, -0.95)
      ..lineTo(-0.3, -1.02)
      ..lineTo(-0.3, -0.88)
      ..close();
    _path(c, bow, const Color(0xFFF29CBD));
  } else {
    final shirt = Path()
      ..moveTo(-0.15, -1.1)
      ..lineTo(0.15, -1.1)
      ..lineTo(0.16, -0.6)
      ..lineTo(-0.16, -0.6)
      ..close();
    _path(c, shirt, kShirt);
    final pants = Path()
      ..moveTo(-0.16, -0.78)
      ..lineTo(0.16, -0.78)
      ..lineTo(0.17, -0.45)
      ..lineTo(-0.17, -0.45)
      ..close();
    _path(c, pants, kBlue);
    final bib = Path()..addRRect(RRect.fromLTRBR(0.0, -1.0, 0.16, -0.76, const Radius.circular(0.04)));
    _path(c, bib, kBlue);
    _seg(c, const Offset(0.05, -1.0), const Offset(0.0, -1.1), 0.04, kBlue);
  }
  if (girl) {
    final ps = math.sin(p.phase + 1) * 0.15 * p.move + math.sin(p.t * 1.2) * 0.03;
    c.save();
    c.translate(-0.27, -1.38);
    c.rotate(0.35 + ps);
    _oval(c, 0, 0.2, 0.1, 0.21, hair);
    c.restore();
  }
  _circ(c, -0.03, -1.34, 0.32, hair);
  _oval(c, 0.08, -1.3, 0.23, 0.27, kSkin);
  final fringe = Path()
    ..moveTo(-0.03 + 0.33 * math.cos(math.pi * 0.95), -1.34 + 0.33 * math.sin(math.pi * 0.95))
    ..arcTo(Rect.fromCircle(center: const Offset(-0.03, -1.34), radius: 0.33), math.pi * 0.95, math.pi, false)
    ..quadraticBezierTo(0.12, -1.5, -0.33, -1.3)
    ..close();
  _path(c, fringe, hair);
  if (!girl) {
    final tuft = Path()
      ..moveTo(-0.1, -1.64)
      ..quadraticBezierTo(0.0, -1.8, 0.1, -1.62)
      ..close();
    _path(c, tuft, hair);
  }
  _blush(c, 0.2, -1.2);
  _eye(c, 0.17, -1.3, p.blink);
  _smile(c, 0.17, -1.26, 0.065, 0.1 * math.pi, 0.7 * math.pi);
  if (girl) {
    _circ(c, -0.2, -1.4, 0.06, const Color(0xFFF28DB2));
    _hairFlower(c, -0.04, -1.6);
  }
  final bh = _limb(c, 0, -1.04, 0.5 + sw * 0.03, 0.5, 0.08, girl ? kSkin : kShirt);
  _drawBasket(c, bh.dx + 0.02, bh.dy + 0.03, p.basket, -sw * 0.03);
}

// >>> ANIMALS: cat, dinosaur and fish drawings (all face to the RIGHT, +x) ----
void drawCat(Canvas c, double phase, double move, double t) {
  const orange = Color(0xFFF5B27A), dark = Color(0xFFE09A5E), cream = Color(0xFFFFF1D6);
  final sw = math.sin(phase) * move * 0.7;
  final bob = math.sin(phase * 2).abs() * 0.015 * move;
  final blink = ((t * 0.6) % 4.0) < 0.12;
  c.save();
  c.translate(0, -bob);
  // tail
  final ts = math.sin(t * 2.2) * 0.1 + math.sin(phase) * 0.05 * move;
  final tail = Path()
    ..moveTo(-0.24, -0.26)
    ..quadraticBezierTo(-0.46, -0.3, -0.4 + ts, -0.56);
  _strokeP(c, tail, kOut, 0.11);
  _strokeP(c, tail, orange, 0.065);
  // far legs
  _limb(c, -0.17, -0.18, -sw, 0.18, 0.065, dark);
  _limb(c, 0.15, -0.18, sw, 0.18, 0.065, dark);
  // body
  _oval(c, -0.02, -0.28, 0.28, 0.15, orange);
  _oval(c, 0.0, -0.22, 0.18, 0.07, cream, lw: 0);
  for (final x in const [-0.14, -0.04, 0.06]) {
    _lineW(c, Offset(x, -0.41), Offset(x + 0.02, -0.33), 0.03, dark);
  }
  // near legs
  _limb(c, -0.13, -0.18, sw, 0.18, 0.065, orange);
  _limb(c, 0.19, -0.18, -sw, 0.18, 0.065, orange);
  // ears
  for (final ex in const [0.19, 0.35]) {
    final ear = Path()
      ..moveTo(ex - 0.06, -0.55)
      ..lineTo(ex + 0.01, -0.69)
      ..lineTo(ex + 0.07, -0.55)
      ..close();
    _path(c, ear, orange, lw: 0.04);
  }
  // head
  _circ(c, 0.28, -0.46, 0.16, orange);
  _blush(c, 0.19, -0.41);
  _blush(c, 0.37, -0.41);
  _eye(c, 0.23, -0.49, blink);
  _eye(c, 0.34, -0.49, blink);
  _circ(c, 0.285, -0.44, 0.02, const Color(0xFFF28DB2), lw: 0);
  _ps.color = kEye;
  _ps.strokeWidth = 0.02;
  c.drawArc(Rect.fromCircle(center: const Offset(0.285, -0.425), radius: 0.03), 0.1 * math.pi, 0.8 * math.pi, false, _ps);
  for (final s in const [-1.0, 1.0]) {
    _lineW(c, Offset(0.285 + s * 0.08, -0.43), Offset(0.285 + s * 0.2, -0.45), 0.015, kOut);
    _lineW(c, Offset(0.285 + s * 0.08, -0.41), Offset(0.285 + s * 0.2, -0.40), 0.015, kOut);
  }
  c.restore();
}

void drawDino(Canvas c, double phase, double move, double t) {
  const green = Color(0xFF8CC08A), dark = Color(0xFF79AE79), belly = Color(0xFFEAF6CF), plate = Color(0xFFF5B27A);
  final sw = math.sin(phase) * move * 0.5;
  final bob = math.sin(phase * 2).abs() * 0.02 * move;
  final blink = ((t * 0.5) % 5.0) < 0.12;
  c.save();
  c.translate(0, -bob);
  // tail
  final ts = math.sin(t * 1.8) * 0.06 + math.sin(phase) * 0.06 * move;
  final tail = Path()
    ..moveTo(-0.28, -0.8)
    ..quadraticBezierTo(-0.75, -0.7 + ts, -1.0, -0.42 + ts * 2)
    ..quadraticBezierTo(-0.65, -0.5, -0.3, -0.42)
    ..close();
  _path(c, tail, green);
  // far leg
  var e = _limb(c, -0.14, -0.42, -sw, 0.38, 0.17, dark);
  _oval(c, e.dx + 0.05, e.dy - 0.02, 0.12, 0.06, dark);
  // body + belly
  _oval(c, 0, -0.62, 0.42, 0.3, green);
  _oval(c, 0.08, -0.55, 0.28, 0.19, belly, lw: 0);
  // back plates
  for (var k = -2; k <= 2; k++) {
    final x = k * 0.14;
    final y = -0.62 - 0.3 * math.sqrt(1 - (x / 0.42) * (x / 0.42));
    final pl = Path()
      ..moveTo(x - 0.07, y + 0.03)
      ..lineTo(x, y - 0.13)
      ..lineTo(x + 0.07, y + 0.03)
      ..close();
    _path(c, pl, plate, lw: 0.035);
  }
  // near leg
  e = _limb(c, 0.16, -0.42, sw, 0.38, 0.17, green);
  _oval(c, e.dx + 0.05, e.dy - 0.02, 0.12, 0.06, green);
  // neck + head
  _seg(c, const Offset(0.28, -0.74), const Offset(0.4, -1.0), 0.22, green);
  _oval(c, 0.5, -1.08, 0.25, 0.19, green);
  // tiny arm
  _limb(c, 0.3, -0.72, 1.1, 0.16, 0.06, green);
  // face
  if (blink) {
    _lineW(c, const Offset(0.5, -1.13), const Offset(0.58, -1.13), 0.03, kEye);
  } else {
    _circ(c, 0.55, -1.13, 0.045, const Color(0xFFFFFFFF), lw: 0.02);
    _circ(c, 0.56, -1.13, 0.026, kEye, lw: 0);
  }
  _blush(c, 0.46, -1.03);
  _smile(c, 0.6, -1.06, 0.07, 0.12 * math.pi, 0.7 * math.pi);
  _circ(c, 0.7, -1.12, 0.012, kOut, lw: 0);
  c.restore();
}

void drawFish(Canvas c, Color col, Color col2, double tail, bool jump) {
  final tp = Path()
    ..moveTo(-0.12, 0)
    ..lineTo(-0.27, -0.09 + tail)
    ..lineTo(-0.27, 0.09 + tail)
    ..close();
  _path(c, tp, col2, lw: 0.025);
  _oval(c, 0, 0, 0.17, 0.095, col, lw: 0.025);
  final fin = Path()
    ..moveTo(-0.02, -0.08)
    ..lineTo(-0.08, -0.17)
    ..lineTo(0.05, -0.08)
    ..close();
  _path(c, fin, col2, lw: 0.02);
  _circ(c, 0.1, -0.02, 0.022, kEye, lw: 0);
  if (jump) {
    _pf.color = const Color(0xCCFFFFFF);
    c.drawCircle(const Offset(-0.05, 0.2), 0.02, _pf);
    c.drawCircle(const Offset(0.1, 0.26), 0.025, _pf);
    c.drawCircle(const Offset(-0.15, 0.28), 0.018, _pf);
  }
}

List<V3> _ellipse(double cx, double cz, double rx, double rz, [int n = 28]) =>
    [for (var k = 0; k < n; k++) V3(cx + math.cos(k / n * _twoPi) * rx, 0, cz + math.sin(k / n * _twoPi) * rz)];
// <<< ANIMALS ----------------------------------------------------------------

// ============================ HOUSES (3D BOXES) ==============================
class _Face {
  final List<V3> pts;
  final V3 n;
  final String side;
  final double k;
  const _Face(this.pts, this.n, this.side, this.k);
}

Color _shade(int hex, double k) {
  final r = (((hex >> 16) & 255) * k).round().clamp(0, 255).toInt();
  final g = (((hex >> 8) & 255) * k).round().clamp(0, 255).toInt();
  final b = ((hex & 255) * k).round().clamp(0, 255).toInt();
  return Color.fromARGB(255, r, g, b);
}

void _polyFill(Canvas c, List<Offset> pts, Color fill, double lw) {
  if (pts.length < 3) return;
  final p = Path()..addPolygon(pts, true);
  _pf.color = fill;
  c.drawPath(p, _pf);
  _ps.color = kOut;
  _ps.strokeWidth = lw;
  c.drawPath(p, _ps);
}

V3 _centerOf(List<V3> ps) {
  double a = 0, b = 0, c = 0;
  for (final p in ps) {
    a += p.x;
    b += p.y;
    c += p.z;
  }
  return V3(a / ps.length, b / ps.length, c / ps.length);
}

void _drawHouse(Canvas c, Proj pr, House h, double lw) {
  final cam = pr.cam;
  final hx = h.hx, hz = h.hz, hh = h.h;
  final b = [V3(-hx, 0, -hz), V3(hx, 0, -hz), V3(hx, 0, hz), V3(-hx, 0, hz)];
  final t = b.map((p) => V3(p.x, hh, p.z)).toList();
  final faces = [
    _Face([b[3], b[2], t[2], t[3]], const V3(0, 0, 1), 'z+', 1.0),
    _Face([b[1], b[0], t[0], t[1]], const V3(0, 0, -1), 'z-', 0.9),
    _Face([b[2], b[1], t[1], t[2]], const V3(1, 0, 0), 'x+', 0.96),
    _Face([b[0], b[3], t[3], t[0]], const V3(-1, 0, 0), 'x-', 0.92),
    _Face([t[3], t[2], t[1], t[0]], const V3(0, 1, 0), 'top', 1.0),
    _Face([b[0], b[1], b[2], b[3]], const V3(0, -1, 0), 'bot', 0.9),
  ];
  bool vis(V3 n, V3 ce) =>
      n.x * (cam.px - (h.x + ce.x)) + n.y * (cam.py - ce.y) + n.z * (cam.pz - (h.z + ce.z)) > 0;
  List<V3> abs(List<V3> ps) => ps.map((p) => V3(h.x + p.x, p.y, h.z + p.z)).toList();
  V3 uv(_Face f, double u, double v) {
    final a = f.pts[0], bb = f.pts[1], d = f.pts[3];
    return V3(h.x + a.x + (bb.x - a.x) * u + (d.x - a.x) * v, a.y + (bb.y - a.y) * u + (d.y - a.y) * v,
        h.z + a.z + (bb.z - a.z) * u + (d.z - a.z) * v);
  }

  List<V3> quad(_Face f, double u0, double v0, double u1, double v1) =>
      [uv(f, u0, v0), uv(f, u1, v0), uv(f, u1, v1), uv(f, u0, v1)];

  for (final f in faces) {
    if (!vis(f.n, _centerOf(f.pts))) continue;
    final poly = pr.poly(abs(f.pts));
    if (poly.length < 3) continue;
    _polyFill(c, poly, _shade(h.wall, f.k), lw);
    if (f.side == 'top' || f.side == 'bot') continue;
    final isDoor = h.door == f.side;
    final wins = isDoor
        ? const [[0.1, 0.46, 0.3, 0.76], [0.7, 0.46, 0.9, 0.76]]
        : const [[0.34, 0.42, 0.66, 0.76]];
    for (final w in wins) {
      final wp = pr.poly(quad(f, w[0], w[1], w[2], w[3]));
      if (wp.length < 3) continue;
      _polyFill(c, wp, const Color(0xFFDDF1FB), lw);
      final um = (w[0] + w[2]) / 2, vm = (w[1] + w[3]) / 2;
      final m1 = pr.pt(uv(f, um, w[1])), m2 = pr.pt(uv(f, um, w[3]));
      final m3 = pr.pt(uv(f, w[0], vm)), m4 = pr.pt(uv(f, w[2], vm));
      if (m1 != null && m2 != null && m3 != null && m4 != null) {
        _lineW(c, m1, m2, lw * 0.7, kOut);
        _lineW(c, m3, m4, lw * 0.7, kOut);
      }
    }
    if (isDoor) {
      final dq = pr.poly(quad(f, 0.38, 0, 0.62, 0.66));
      _polyFill(c, dq, const Color(0xFFD2A97F), lw);
      final kn = pr.pt(uv(f, 0.57, 0.3));
      if (kn != null) {
        _pf.color = const Color(0xFFF8DF7B);
        c.drawCircle(kn, math.max(1.5, lw * 0.9), _pf);
      }
    }
  }
  const o = 0.28;
  final hxo = hx + o, hzo = hz + o, rh = h.rh;
  final e = [V3(-hxo, hh, -hzo), V3(hxo, hh, -hzo), V3(hxo, hh, hzo), V3(-hxo, hh, hzo)];
  final ap = V3(0, hh + rh, 0);
  final tris = [
    _Face([e[3], e[2], ap], V3(0, hzo, rh), '', 1.0),
    _Face([e[2], e[1], ap], V3(rh, hxo, 0), '', 0.95),
    _Face([e[1], e[0], ap], V3(0, hzo, -rh), '', 0.88),
    _Face([e[0], e[3], ap], V3(-rh, hxo, 0), '', 0.91),
  ];
  final vt = <MapEntry<double, _Face>>[];
  for (final tr in tris) {
    final ce = _centerOf(tr.pts);
    if (vis(tr.n, ce)) {
      final dx = h.x + ce.x - cam.px, dy = ce.y - cam.py, dz = h.z + ce.z - cam.pz;
      vt.add(MapEntry(dx * dx + dy * dy + dz * dz, tr));
    }
  }
  vt.sort((a, b2) => b2.key.compareTo(a.key));
  for (final en in vt) {
    _polyFill(c, pr.poly(abs(en.value.pts)), _shade(h.roof, en.value.k), lw);
  }
}

// ================================ PAINTER ====================================
const int _kTree = 0, _kTuft = 1, _kFlower = 2, _kGirl = 3, _kButterfly = 4, _kHouse = 5;
const int _kAnimal = 6, _kFish = 7; // >>> ANIMALS

class _Item {
  final double z, sx, sy, s;
  final int kind;
  final Object o;
  const _Item(this.z, this.sx, this.sy, this.s, this.kind, this.o);
}

class _BfData {
  final Butterfly b;
  final double flap;
  const _BfData(this.b, this.flap);
}

// >>> ANIMALS
class _FishData {
  final Fish f;
  final List<double> st;
  const _FishData(this.f, this.st);
}

class GardenPainter extends CustomPainter {
  final GardenEngine e;
  GardenPainter(this.e) : super(repaint: e);

  @override
  bool shouldRepaint(covariant GardenPainter old) => old.e != e;

  @override
  void paint(Canvas canvas, Size size) {
    e.size = size;
    final cam = e.cam..compute();
    final W = size.width, H = size.height;
    final pr = Proj(cam, e.focal, W / 2, H * 0.52);
    final hy = _cl(pr.cy - pr.f * math.tan(cam.pitch), -60.0, H);
    final mb = e.mapBlend;

    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFBFE3A8));
    _drawSky(canvas, size, hy, cam.yaw);
    canvas.drawRect(Rect.fromLTRB(0, math.max(0.0, hy), W, H), Paint()..color = const Color(0xFFBFE3A8));

    for (final pt in e.patches) {
      final poly = pr.poly(pt.pts);
      if (poly.length > 2) {
        canvas.drawPath(Path()..addPolygon(poly, true), Paint()..color = pt.col);
      }
    }
    final pp = pr.poly(e.pathPoly);
    if (pp.length > 2) {
      final path = Path()..addPolygon(pp, true);
      canvas.drawPath(path, Paint()..color = const Color(0xFFF2E4BE));
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = _cl(pr.f / cam.dist * 0.05, 1.5, 6)
            ..color = const Color(0xFFC9A982));
    }

    // >>> ANIMALS: draw the pond on the ground (bank, water, shine, ripples, lily pads)
    final lineW = _cl(pr.f / cam.dist * 0.05, 1.5, 6);
    for (final pd in e.ponds) {
      final bank = pr.poly(_ellipse(pd.x, pd.z, pd.rx + 0.4, pd.rz + 0.4));
      if (bank.length > 2) {
        final bp = Path()..addPolygon(bank, true);
        canvas.drawPath(bp, Paint()..color = const Color(0xFFEBDDB4));
        canvas.drawPath(
            bp,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = lineW
              ..color = const Color(0xFFC9A982));
      }
      final water = pr.poly(_ellipse(pd.x, pd.z, pd.rx, pd.rz));
      if (water.length > 2) {
        final wp = Path()..addPolygon(water, true);
        canvas.drawPath(wp, Paint()..color = const Color(0xFF9ED3F0));
        canvas.drawPath(
            wp,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = lineW
              ..color = const Color(0xFF7FB5D6));
      }
      final shine = pr.poly(_ellipse(pd.x - 0.2, pd.z + 0.1, pd.rx * 0.72, pd.rz * 0.68));
      if (shine.length > 2) {
        canvas.drawPath(Path()..addPolygon(shine, true), Paint()..color = const Color(0x55FFFFFF));
      }
      for (var i = 0; i < 2; i++) {
        final ph = (e.t * 0.25 + i * 0.5) % 1.0;
        final s = 0.15 + 0.55 * ph;
        final rp = pr.poly(_ellipse(pd.x + 0.4, pd.z - 0.3, pd.rx * s, pd.rz * s));
        if (rp.length > 2) {
          canvas.drawPath(
              Path()..addPolygon(rp, true),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..color = _alpha(Colors.white, (1 - ph) * 0.8));
        }
      }
      for (final lp in const [
        [-1.2, 0.5, 0.28],
        [1.0, -0.7, 0.24],
        [0.6, 0.8, 0.2]
      ]) {
        final pad = pr.poly(_ellipse(pd.x + lp[0], pd.z + lp[1], lp[2], lp[2] * 0.8, 12));
        if (pad.length > 2) {
          canvas.drawPath(Path()..addPolygon(pad, true), Paint()..color = const Color(0xFF8CC58A));
        }
      }
    }
    // <<< ANIMALS

    final items = <_Item>[];
    void add(double x, double y, double z, int kind, Object o, double m) {
      final v = pr.view(x, y, z);
      if (v.z < kNear) return;
      final s = pr.f / v.z;
      final sx = pr.cx + v.x * s, sy = pr.cy - v.y * s;
      if (sx < -m * s || sx > W + m * s || sy < -0.5 * m * s || sy - m * s > H) return;
      items.add(_Item(v.z, sx, sy, s, kind, o));
    }

    for (final t in e.trees) {
      add(t.x, 0, t.z, _kTree, t, 3.4 * t.sc);
    }
    for (final t in e.tufts) {
      add(t.x, 0, t.z, _kTuft, t, 0.6);
    }
    for (final f in e.flowers) {
      if (!f.picked) add(f.x, 0, f.z, _kFlower, f, 2.2);
    }
    add(e.player.x, 0, e.player.z, _kGirl, e.player, 2.2);
    for (final h in e.houses) {
      final v = pr.view(h.x, 0, h.z);
      if (v.z > -3) items.add(_Item(v.z, 0, 0, pr.f / math.max(v.z, kNear), _kHouse, h));
    }
    for (final b in e.butterflies) {
      final x = b.bx + math.sin(e.t * 0.23 * b.sp + b.ph) * 3.2;
      final z = b.bz + math.cos(e.t * 0.19 * b.sp + b.ph * 1.3) * 3.2;
      final y = 1.1 + math.sin(e.t * 0.4 + b.ph) * 0.35;
      final flap = 0.45 + 0.55 * math.sin(e.t * 2.6 * b.sp + b.ph).abs();
      add(x, y, z, _kButterfly, _BfData(b, flap), 0.6);
    }
    // >>> ANIMALS: cat, dinosaur and fish join the depth-sorted items
    for (final an0 in e.animals) {
      add(an0.x, 0, an0.z, _kAnimal, an0, 1.6);
    }
    for (final fs in e.fish) {
      final st = fs.at(e.t);
      add(st[0], st[1], st[2], _kFish, _FishData(fs, st), 0.8);
    }
    // <<< ANIMALS
    items.sort((a, b) => b.z.compareTo(a.z));

    final sinP = math.sin(cam.pitch);
    final fal = 1 - _cl(mb * 1.6, 0, 1);
    final shadow = Paint()..color = const Color(0x29507846);

    void fade(double a, void Function() draw) {
      if (a <= 0.02) return;
      if (a >= 0.98) {
        draw();
        return;
      }
      canvas.saveLayer(const Rect.fromLTWH(-3, -4, 6, 5), Paint()..color = Color.fromRGBO(0, 0, 0, a));
      draw();
      canvas.restore();
    }

    for (final it in items) {
      if (it.kind == _kHouse) {
        _drawHouse(canvas, pr, it.o as House, _cl(0.06 * it.s, 1.5, 8));
        continue;
      }
      canvas.save();
      canvas.translate(it.sx, it.sy);
      canvas.scale(it.s);
      switch (it.kind) {
        case _kTree:
          final tr = it.o as Tree;
          canvas.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 2 * tr.sc, height: math.max(0.1, 2 * tr.sc * sinP)), shadow);
          _drawTree(canvas, tr);
          break;
        case _kTuft:
          final tf = it.o as Tuft;
          canvas.scale(tf.sc);
          _drawTuft(canvas);
          break;
        case _kButterfly:
          final bd = it.o as _BfData;
          _drawButterfly(canvas, bd.b, bd.flap);
          break;
      // >>> ANIMALS
        case _kAnimal:
          final an = it.o as Animal;
          fade(fal, () {
            final sw0 = an.kind == 0 ? 0.6 : 0.95;
            canvas.drawOval(
                Rect.fromCenter(center: Offset.zero, width: sw0, height: math.max(0.08, sw0 * sinP)), shadow);
            if ((an.dx * cam.rx + an.dz * cam.rz) < 0) canvas.scale(-1.0, 1.0);
            if (an.kind == 0) {
              canvas.scale(1.3);
              drawCat(canvas, an.ph, an.move, e.t);
            } else {
              drawDino(canvas, an.ph, an.move, e.t);
            }
          });
          break;
        case _kFish:
          final fd = it.o as _FishData;
          fade(fal, () {
            canvas.scale(1.4);
            if ((fd.st[3] * cam.rx + fd.st[4] * cam.rz) < 0) canvas.scale(-1.0, 1.0);
            drawFish(canvas, fd.f.col, fd.f.col2, math.sin(e.t * 8 + fd.f.ph * 5) * 0.06, fd.st[1] > 0.02);
          });
          break;
      // <<< ANIMALS
        case _kFlower:
          final f = it.o as Flower;
          fade(fal, () {
            canvas.drawOval(
                Rect.fromCenter(center: Offset.zero, width: 0.56, height: math.max(0.08, 0.56 * sinP)), shadow);
            if (identical(f, e.nearest)) _drawAura(canvas, f, e.t, sinP);
            drawFlowerPlant(canvas, f.type, math.sin(e.t * 0.85 + f.ph) * 0.06);
          });
          break;
        case _kGirl:
          final p = it.o as Player;
          fade(fal, () {
            canvas.drawOval(
                Rect.fromCenter(center: Offset.zero, width: 0.84, height: math.max(0.1, 0.84 * sinP)), shadow);
            drawCharacter(
                canvas,
                CharPose(
                    girl: e.isGirl,
                    view: p.view,
                    flip: p.flip,
                    blink: p.blinkOn > 0,
                    phase: p.phase,
                    move: p.move,
                    t: e.t,
                    basket: e.basket));
          });
          break;
      }
      canvas.restore();
    }

    for (final f in e.flyers) {
      final e0 = _cl((e.t - f.t0) / 0.9, 0, 1), k = e0 * e0 * (3 - 2 * e0);
      final a = pr.view(f.x, kTypes[f.type].h, f.z), b = pr.view(e.player.x, 0.85, e.player.z);
      if (a.z < kNear || b.z < kNear) continue;
      final ax = pr.cx + a.x / a.z * pr.f, ay = pr.cy - a.y / a.z * pr.f;
      final bx = pr.cx + b.x / b.z * pr.f, by = pr.cy - b.y / b.z * pr.f;
      final x = ax + (bx - ax) * k, y = ay + (by - ay) * k - math.sin(k * math.pi) * 40;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale((pr.f / a.z) * (1 - 0.55 * k));
      drawFlowerHead(canvas, f.type);
      canvas.restore();
    }

    if (mb > 0.05) {
      final al = _cl((mb - 0.3) * 1.6, 0, 1);
      if (al > 0.02) {
        for (final f in e.flowers) {
          if (f.picked) continue;
          final q = pr.pt(V3(f.x, 0, f.z));
          if (q == null) continue;
          canvas.drawCircle(q, 11, Paint()..color = _alpha(kTypes[f.type].dot, al));
          canvas.drawCircle(
              q,
              11,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..color = _alpha(kOut, al));
        }
        final q = pr.pt(V3(e.player.x, 0, e.player.z));
        if (q != null) {
          final px = q.dx, py = q.dy;
          final pin = Path()
            ..moveTo(px, py)
            ..cubicTo(px - 5, py - 14, px - 16, py - 22, px - 16, py - 34)
            ..arcTo(Rect.fromCircle(center: Offset(px, py - 34), radius: 16), math.pi, math.pi, false)
            ..cubicTo(px + 16, py - 22, px + 5, py - 14, px, py)
            ..close();
          canvas.drawPath(pin, Paint()..color = _alpha(const Color(0xFFF28DB2), al));
          canvas.drawPath(
              pin,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3.5
                ..strokeJoin = StrokeJoin.round
                ..color = _alpha(kOut, al));
          canvas.drawCircle(Offset(px, py - 34), 6, Paint()..color = _alpha(Colors.white, al));
        }
        for (final pd in e.ponds) {
          final q = pr.pt(V3(pd.x, 0, pd.z));
          if (q != null) {
            canvas.drawCircle(q, 16, Paint()..color = _alpha(const Color(0xFF9ED3F0), al));
            canvas.drawCircle(q, 16, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _alpha(kOut, al));
          }
        }
        for (final an in e.animals) {
          final q = pr.pt(V3(an.x, 0, an.z));
          if (q != null) {
            canvas.drawCircle(q, 12, Paint()..color = _alpha(an.kind == 0 ? const Color(0xFFF5B27A) : const Color(0xFF8CC08A), al));
            canvas.drawCircle(q, 12, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _alpha(kOut, al));
          }
        }
      }
    }
  }

  Color _alpha(Color c, double a) => c.withOpacity(a);

  void _drawAura(Canvas c, Flower f, double t, double sinP) {
    final pu = 0.5 + 0.5 * math.sin(t * 1.8);
    final fh = kTypes[f.type].h, r = 0.62 + 0.1 * pu;
    final rect = Rect.fromCircle(center: Offset(0, -fh), radius: r);
    c.drawCircle(
        Offset(0, -fh),
        r,
        Paint()
          ..shader = RadialGradient(colors: [
            Color.fromRGBO(255, 233, 120, 0.55 + 0.2 * pu),
            const Color.fromRGBO(255, 233, 120, 0.0),
          ]).createShader(rect));
    final rx = 0.5 + 0.05 * pu;
    c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: math.max(0.1, rx * 2 * sinP)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.06
          ..color = Color.fromRGBO(255, 224, 110, 0.5 + 0.3 * pu));
  }

  void _drawSky(Canvas c, Size s, double hy, double yaw) {
    if (hy <= 0) return;
    final rect = Rect.fromLTWH(0, 0, s.width, hy + 1);
    c.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFCBE7F6), Color(0xFFEAF7F0)])
              .createShader(rect));
    if (hy > 60) {
      final sc = _cl(s.width / 900, 0.5, 1.4);
      final cp = Paint()..color = const Color(0xD9FFFFFF);
      for (var k = 0; k < 5; k++) {
        final cx = ((((k * 330 - yaw * 420) % 1650) + 1650) % 1650) - 200;
        final cy = math.max(30.0, hy * (0.25 + 0.12 * (k % 3)));
        for (final q in const [
          [0.0, 0.0, 26.0],
          [30.0, -10.0, 32.0],
          [64.0, 0.0, 26.0]
        ]) {
          c.drawCircle(Offset(cx + q[0] * sc, cy + q[1] * sc), q[2] * sc, cp);
        }
      }
    }
    final hp = Paint()..color = const Color(0xFFB5DDA8);
    for (var k = 0; k < 8; k++) {
      final x = ((((k * 260 - yaw * 500) % 2080) + 2080) % 2080) - 300;
      final rx = 180.0 + (k % 3) * 60.0;
      final ry = math.min(hy, 40.0 + (k % 2) * 20.0);
      c.drawArc(Rect.fromCenter(center: Offset(x, hy + 2), width: rx * 2, height: ry * 2), math.pi, math.pi, true, hp);
    }
  }
}

// ================== SMALL PREVIEW PAINTERS ====================================
class _CharPreview extends CustomPainter {
  final bool girl;
  final List<int> basket;
  const _CharPreview(this.girl, [this.basket = const []]);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height - 8);
    canvas.scale(size.height / 2.05);
    drawCharacter(canvas, CharPose(girl: girl, basket: basket));
  }
  @override
  bool shouldRepaint(covariant _CharPreview old) => old.girl != girl || old.basket.length != basket.length;
}

class _FlowerIcon extends CustomPainter {
  final int type;
  const _FlowerIcon(this.type);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height - 10);
    canvas.scale(size.height * 0.8 / (kTypes[type].h + 0.5));
    drawFlowerPlant(canvas, type, 0);
  }
  @override
  bool shouldRepaint(covariant _FlowerIcon old) => old.type != type;
}

// ================================== UI =======================================
TextStyle _ts(double size, {FontWeight w = FontWeight.w800, Color color = kInk}) =>
    TextStyle(fontSize: size, fontWeight: w, color: color, height: 1.25);

class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
    this.leading,
    this.fontSize = 22,
    this.minH = 56,
    this.padH = 22,
    this.radius = 28,
    this.expand = false,
  });
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Widget? leading;
  final double fontSize, minH, padH, radius;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [BoxShadow(color: Color(0x598C5E3F), offset: Offset(0, 4))],
      ),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: kOut, width: 4), borderRadius: BorderRadius.circular(radius)),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: minH),
            padding: EdgeInsets.symmetric(horizontal: padH, vertical: 6),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Flexible(child: Text(label, textAlign: TextAlign.center, style: _ts(fontSize))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BigSwitch extends StatelessWidget {
  const BigSwitch({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: kOut, width: 4),
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Color(0x598C5E3F), offset: Offset(0, 4))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: _ts(20)),
          const SizedBox(width: 8),
          Transform.scale(
            scale: 1.3,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: kInk,
              activeTrackColor: kGood,
              inactiveThumbColor: kOut,
              inactiveTrackColor: const Color(0xFFE4DDD6),
            ),
          ),
          SizedBox(width: 34, child: Text(value ? 'ON' : 'OFF', style: _ts(14))),
        ]),
      ),
    );
  }
}

class _PadButton extends StatefulWidget {
  const _PadButton({required this.icon, required this.onChange, required this.size});
  final IconData icon;
  final ValueChanged<bool> onChange;
  final double size;
  @override
  State<_PadButton> createState() => _PadButtonState();
}

class _PadButtonState extends State<_PadButton> {
  bool _down = false;
  void _set(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
    widget.onChange(v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: Container(
        width: widget.size,
        height: widget.size,
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        decoration: BoxDecoration(
          color: _down ? const Color(0xFFCBBDEB) : kLav,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: kOut, width: 4),
          boxShadow: _down ? [] : const [BoxShadow(color: Color(0x598C5E3F), offset: Offset(0, 5))],
        ),
        child: Icon(widget.icon, size: widget.size * 0.7, color: kInk),
      ),
    );
  }
}

class _QState {
  final Flower flower;
  final Quiz quiz;
  final List<MapEntry<String, bool>> options;
  final Set<int> dimmed = {};
  int wrong = 0;
  int? good;
  _QState(this.flower, this.quiz, this.options);
}

enum _Phase { start, play, end }

class FlowerGameScreen extends StatefulWidget {
  const FlowerGameScreen({super.key});
  @override
  State<FlowerGameScreen> createState() => _FlowerGameScreenState();
}

class _FlowerGameScreenState extends State<FlowerGameScreen> with SingleTickerProviderStateMixin {
  _Phase _phase = _Phase.start;
  final TextEditingController _nameCtl = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _name = 'Friend';
  bool _girl = true, _sound = true, _questions = true, _auto = false, _muted = false;
  late GardenEngine _eng = GardenEngine(isGirl: true);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  String _toast = '';
  bool _toastShow = false;
  Timer? _toastTimer, _endTimer;
  _QState? _q;
  bool _factOpen = false, _confirmOpen = false;
  String _factText = '';
  double _baseDist = 10;

  // TTS Engine
  late FlutterTts _tts;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    _initTts();
  }

  void _initTts() {
    _tts = FlutterTts();
    _tts.setLanguage("en-US");
    _tts.setSpeechRate(0.45);
    _tts.setPitch(1.0);
  }

  Future<void> _speak(String text) async {
    if (!_sound || _muted) return;
    await _tts.speak(text);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _toastTimer?.cancel();
    _endTimer?.cancel();
    _nameCtl.dispose();
    _focus.dispose();
    _tts.stop();
    super.dispose();
  }

  void _onTick(Duration d) {
    final dt = _cl((d - _last).inMicroseconds / 1e6, 0, 0.05);
    _last = d;
    if (_phase == _Phase.play) _eng.update(dt);
  }

  void _startGame() {
    _endTimer?.cancel();
    _endTimer = null;
    final txt = _nameCtl.text.trim();
    _name = txt.isEmpty ? 'Friend' : txt;
    final e = GardenEngine(isGirl: _girl);
    e.autoPick = _auto;
    e.questionsOn = _questions;
    e.onToast = _showToast;
    e.onSound = _sfx;
    e.onAsk = _openQuestion;
    // >>> ANIMALS: cat / dinosaur say hello (text + voice)
    e.onAnimal = (String s) {
      if (!mounted || _phase != _Phase.play) return;
      _showToast(s, 2500);
      _speak(s);
    };
    e.onCollected = (Flower f) {
      if (!mounted) return;
      if (_phase == _Phase.play) {
        _speak("You picked a ${kTypes[f.type].name}.");
      }
      setState(() {});
      _checkEnd();
    };
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _eng = e;
      _phase = _Phase.play;
      _q = null;
      _factOpen = false;
      _confirmOpen = false;
    });
    _focus.requestFocus();
    _showToast('Use the arrows to walk. Press PICK to pick a flower.', 6000);
    _speak("Walk in the garden. Pick flowers. Learn about them.");
  }

  void _checkEnd() {
    if (_eng.picked >= 15 && !_eng.modal && _endTimer == null) {
      _endTimer = Timer(const Duration(seconds: 2), _goEnd);
    }
  }

  void _goEnd() {
    _endTimer = null;
    if (!mounted) return;
    _eng.pad.clear();
    _eng.keys.clear();
    setState(() {
      _phase = _Phase.end;
      _q = null;
      _factOpen = false;
      _confirmOpen = false;
    });
    _speak("Well done $_name! You collected ${_eng.picked} flowers.");
  }

  void _showToast(String msg, [int ms = 3500]) {
    if (!mounted) return;
    setState(() {
      _toast = msg;
      _toastShow = true;
    });
    _toastTimer?.cancel();
    _toastTimer = Timer(Duration(milliseconds: ms), () {
      if (mounted) setState(() => _toastShow = false);
    });
  }

  void _sfx(String kind) {
    if (!_sound || _muted) return;
    switch (kind) {
      case 'boop':
        HapticFeedback.lightImpact();
        break;
      case 'chime':
      case 'pop':
        SystemSound.play(SystemSoundType.click);
        break;
    }
  }

  void _openQuestion(Flower f) {
    final quiz = kQuizzes[f.type][_eng.rnd.nextInt(kQuizzes[f.type].length)];
    final opts = quiz.options.asMap().entries.map((en) => MapEntry(en.value, en.key == 0)).toList()
      ..shuffle(_eng.rnd);
    setState(() => _q = _QState(f, quiz, opts));
    _speak("${kTypes[f.type].name}. ${quiz.q}");
  }

  void _answer(int i) {
    final q = _q;
    if (q == null || q.good != null) return;
    if (q.options[i].value) {
      _sfx('chime');
      setState(() => q.good = i);
      Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        _eng.collect(q.flower);
        setState(() {
          _factText = q.quiz.fact;
          _factOpen = true;
          _q = null;
        });
        _speak("Great job! Did you know? ${q.quiz.fact}");
      });
    } else {
      _sfx('boop');
      setState(() {
        q.wrong++;
        q.dimmed.add(i);
      });
    }
  }

  void _closeFact() {
    setState(() => _factOpen = false);
    _eng.modal = false;
    _checkEnd();
  }

  KeyEventResult _onKey(FocusNode n, KeyEvent e) {
    if (_phase != _Phase.play) return KeyEventResult.ignored;
    final k = e.logicalKey;
    String? dir;
    if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.keyW) dir = 'up';
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.keyS) dir = 'down';
    if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) dir = 'left';
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) dir = 'right';
    if (dir != null) {
      if (e is KeyUpEvent) {
        _eng.keys.remove(dir);
      } else {
        _eng.keys.add(dir);
      }
      return KeyEventResult.handled;
    }
    if (e is KeyDownEvent &&
        (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.keyE)) {
      _eng.pickAction();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDFF1D8),
      resizeToAvoidBottomInset: true,
      body: _phase == _Phase.start ? _buildStart() : (_phase == _Phase.play ? _buildPlay() : _buildEnd()),
    );
  }

  Widget _card(Widget child, {double maxW = 720}) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCream,
          border: Border.all(color: kOut, width: 5),
          borderRadius: BorderRadius.circular(36),
          boxShadow: const [BoxShadow(color: Color(0x408C5E3F), offset: Offset(0, 8))],
        ),
        child: child,
      ),
    );
  }

  Widget _gradientPage(Widget child) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD7ECF8), Color(0xFFDDF1D3)]),
      ),
      child: SafeArea(
        child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)),
      ),
    );
  }

  Widget _charChoice(bool girl) {
    final sel = _girl == girl;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _girl = girl),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: sel ? kGood : Colors.white,
            border: Border.all(color: kOut, width: sel ? 7 : 3),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(children: [
            SizedBox(height: 150, width: 120, child: CustomPaint(painter: _CharPreview(girl))),
            Text(girl ? 'Girl' : 'Boy', style: _ts(26)),
          ]),
        ),
      ),
    );
  }

  Widget _buildStart() {
    return _gradientPage(_card(Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Flower Garden', style: _ts(46)),
      const SizedBox(height: 4),
      Text('Walk in the garden. Pick flowers. Learn about them.', textAlign: TextAlign.center, style: _ts(20, w: FontWeight.w600)),
      const SizedBox(height: 14),
      TextField(
        controller: _nameCtl,
        maxLength: 20,
        textAlign: TextAlign.center,
        style: _ts(26, w: FontWeight.w700),
        decoration: InputDecoration(
          counterText: '',
          hintText: 'Type your name',
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: kOut, width: 4)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: kOut, width: 4)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFF6FA3DC), width: 5)),
        ),
      ),
      const SizedBox(height: 14),
      Text('Choose your friend', style: _ts(22)),
      const SizedBox(height: 8),
      Row(children: [_charChoice(true), _charChoice(false)]),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F9EE),
          border: Border.all(color: kOut, width: 3),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(children: [
          Text('Parents Panel', style: _ts(20)),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
            BigSwitch(label: 'Sound & Voice', value: _sound, onChanged: (v) => setState(() => _sound = v)),
            BigSwitch(label: 'Questions', value: _questions, onChanged: (v) => setState(() => _questions = v)),
            BigSwitch(label: 'Auto-Pick', value: _auto, onChanged: (v) => setState(() => _auto = v)),
          ]),
        ]),
      ),
      const SizedBox(height: 18),
      BigButton(label: 'Start', onTap: _startGame, color: kSun, fontSize: 34, minH: 76, padH: 60, radius: 40),
    ])));
  }

  Widget _buildPlay() {
    final mq = MediaQuery.of(context);
    final u = math.min(mq.size.width, mq.size.height);
    final cell = _cl(u * 0.15, 62, 116);
    final pick = _cl(u * 0.25, 110, 190);
    final blocked = _eng.modal || _q != null || _factOpen || _confirmOpen;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Stack(children: [
        Positioned.fill(
          child: Listener(
            onPointerSignal: (s) {
              if (s is PointerScrollEvent && !_eng.mapMode) {
                _eng.cam.uDist = _cl(_eng.cam.uDist * math.exp(s.scrollDelta.dy * 0.0012), 5, 18);
              }
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _eng.pickAction(),
              onScaleStart: (d) {
                _baseDist = _eng.cam.uDist;
                if (_eng.mapMode) _eng.mapRotate = false;
              },
              onScaleUpdate: (d) {
                _eng.cam.gYaw -= d.focalPointDelta.dx * 0.006;
                if (!_eng.mapMode) {
                  _eng.cam.uPitch = _cl(_eng.cam.uPitch + d.focalPointDelta.dy * 0.004, 0.25, 1.25);
                  if (d.pointerCount >= 2) _eng.cam.uDist = _cl(_baseDist / d.scale, 5, 18);
                }
              },
              child: CustomPaint(painter: GardenPainter(_eng), size: Size.infinite),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Align(
              alignment: Alignment.topLeft,
              child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                BigButton(
                  label: _muted ? 'UNMUTE' : 'MUTE ALL',
                  color: kMint,
                  fontSize: 18,
                  minH: 52,
                  leading: Icon(_muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: kInk, size: 28),
                  onTap: () => setState(() {
                    _muted = !_muted;
                    if(_muted) _tts.stop();
                  }),
                ),
                _speedToggle(),
                BigSwitch(
                  label: 'Auto-Pick',
                  value: _eng.autoPick,
                  onChanged: (v) {
                    setState(() {
                      _eng.autoPick = v;
                      _auto = v;
                    });
                    _showToast(v ? 'Auto-Pick is on.' : 'Auto-Pick is off.', 2000);
                  },
                ),
                BigButton(
                  label: _eng.mapMode ? 'BACK' : 'MAP',
                  color: kSkyBlue,
                  fontSize: 18,
                  minH: 52,
                  leading: Icon(_eng.mapMode ? Icons.arrow_back_rounded : Icons.map_rounded, color: kInk, size: 26),
                  onTap: () {
                    if (blocked) return;
                    setState(() => _eng.toggleMap());
                  },
                ),
                Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: kCream,
                    border: Border.all(color: kOut, width: 4),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Text('Flowers ${_eng.picked}/15', style: _ts(20)),
                ),
                BigButton(
                  label: 'Finish',
                  color: kPeach,
                  fontSize: 18,
                  minH: 52,
                  onTap: () {
                    if (blocked) return;
                    _eng.modal = true;
                    setState(() => _confirmOpen = true);
                  },
                ),
              ]),
            ),
          ),
        ),
        if (_eng.mapMode)
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(child: _legend()),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: cell * 3 + 40,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _toastShow ? 1 : 0,
              duration: const Duration(milliseconds: 500),
              child: Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: math.min(560, mq.size.width * 0.9)),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: kCream,
                    border: Border.all(color: kOut, width: 4),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(_toast, textAlign: TextAlign.center, style: _ts(20)),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 14,
          bottom: 14 + mq.padding.bottom,
          child: Opacity(
            opacity: _eng.mapMode ? 0.3 : 1,
            child: IgnorePointer(
              ignoring: _eng.mapMode,
              child: SizedBox(
                width: cell * 3 + 12,
                height: cell * 3 + 12,
                child: Stack(children: [
                  Positioned(left: cell + 6, top: 0, child: _PadButton(icon: Icons.keyboard_arrow_up_rounded, size: cell, onChange: (v) => _pad('up', v))),
                  Positioned(left: 0, top: cell + 6, child: _PadButton(icon: Icons.keyboard_arrow_left_rounded, size: cell, onChange: (v) => _pad('left', v))),
                  Positioned(left: 2 * cell + 12, top: cell + 6, child: _PadButton(icon: Icons.keyboard_arrow_right_rounded, size: cell, onChange: (v) => _pad('right', v))),
                  Positioned(left: cell + 6, top: 2 * cell + 12, child: _PadButton(icon: Icons.keyboard_arrow_down_rounded, size: cell, onChange: (v) => _pad('down', v))),
                ]),
              ),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 18 + mq.padding.bottom,
          child: Opacity(
            opacity: _eng.mapMode ? 0.3 : 1,
            child: IgnorePointer(
              ignoring: _eng.mapMode,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x598C5E3F), offset: Offset(0, 5))],
                ),
                child: Material(
                  color: kSun,
                  shape: const CircleBorder(side: BorderSide(color: kOut, width: 5)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _eng.pickAction(),
                    child: SizedBox(width: pick, height: pick, child: Center(child: Text('PICK', style: _ts(pick * 0.26, w: FontWeight.w900)))),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_q != null) _questionOverlay(_q!),
        if (_factOpen) _factOverlay(),
        if (_confirmOpen) _confirmOverlay(),
      ]),
    );
  }

  void _pad(String dir, bool down) {
    if (down) {
      _eng.pad.add(dir);
    } else {
      _eng.pad.remove(dir);
    }
  }

  Widget _speedToggle() {
    Widget seg(String label, bool on, VoidCallback tap, BorderRadius br) => GestureDetector(
      onTap: tap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52, minWidth: 84),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: on ? kGood : Colors.white,
          border: Border.all(color: kOut, width: 4),
          borderRadius: br,
        ),
        child: Text(label, style: _ts(18)),
      ),
    );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      seg('Calm', _eng.calm, () {
        setState(() => _eng.calm = true);
        _showToast('Calm speed', 1800);
      }, const BorderRadius.horizontal(left: Radius.circular(26))),
      seg('Fast', !_eng.calm, () {
        setState(() => _eng.calm = false);
        _showToast('Fast speed', 1800);
      }, const BorderRadius.horizontal(right: Radius.circular(26))),
    ]);
  }

  Widget _legend() {
    final left = [0, 0, 0, 0, 0];
    for (final f in _eng.flowers) {
      if (!f.picked) left[f.type]++;
    }
    Widget row(Color c, String t) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 20, height: 20, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: kOut, width: 3))),
        const SizedBox(width: 8),
        Text(t, style: _ts(15, w: FontWeight.w700)),
      ]),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: kCream, border: Border.all(color: kOut, width: 4), borderRadius: BorderRadius.circular(24)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < 5; i++) row(kTypes[i].dot, '${kTypes[i].name}: ${left[i]} left'),
        row(const Color(0xFFF28DB2), 'Pin: you'),
        row(const Color(0xFFF5B27A), 'Cat'),
        row(const Color(0xFF8CC08A), 'Dinosaur'),
        row(const Color(0xFF9ED3F0), 'Fish Pond'),
      ]),
    );
  }

  Widget _overlay(Widget child) {
    return Positioned.fill(
      child: Container(
        color: const Color(0xEBDFF1D8),
        child: SafeArea(
          child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: _card(child, maxW: 640))),
        ),
      ),
    );
  }

  Widget _questionOverlay(_QState q) {
    final isColor = q.quiz.cat == 'Color';
    return _overlay(Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(height: 150, width: 150, child: CustomPaint(painter: _FlowerIcon(q.flower.type))),
      Text(kTypes[q.flower.type].name, style: _ts(26, w: FontWeight.w900)),
      const SizedBox(height: 6),
      Text(q.quiz.q, textAlign: TextAlign.center, style: _ts(28, w: FontWeight.w700)),
      const SizedBox(height: 14),
      for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AnimatedOpacity(
            opacity: q.dimmed.contains(i) ? 0.35 : 1,
            duration: const Duration(milliseconds: 400),
            child: BigButton(
              label: q.options[i].key,
              expand: true,
              minH: 72,
              fontSize: 28,
              radius: 36,
              color: q.good == i ? kGood : Colors.white,
              leading: isColor
                  ? Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: kNamedColors[q.options[i].key] ?? Colors.grey,
                  shape: BoxShape.circle,
                  border: Border.all(color: kOut, width: 4),
                ),
              )
                  : null,
              onTap: q.dimmed.contains(i) ? null : () => _answer(i),
            ),
          ),
        ),
    ]));
  }

  Widget _factOverlay() {
    return _overlay(Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Did you know?', style: _ts(34)),
      const SizedBox(height: 10),
      Text(_factText, textAlign: TextAlign.center, style: _ts(26, w: FontWeight.w600)),
      const SizedBox(height: 18),
      BigButton(label: 'OK', color: kSun, fontSize: 32, minH: 72, padH: 60, radius: 40, onTap: _closeFact),
    ]));
  }

  Widget _confirmOverlay() {
    return _overlay(Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Do you want to finish?', textAlign: TextAlign.center, style: _ts(32)),
      const SizedBox(height: 18),
      Wrap(spacing: 14, runSpacing: 14, alignment: WrapAlignment.center, children: [
        BigButton(
            label: 'Keep playing',
            color: kMint,
            fontSize: 26,
            minH: 70,
            radius: 36,
            onTap: () {
              _eng.modal = false;
              setState(() => _confirmOpen = false);
            }),
        BigButton(
            label: 'Finish',
            color: kPeach,
            fontSize: 26,
            minH: 70,
            radius: 36,
            onTap: () {
              _eng.modal = false;
              setState(() => _confirmOpen = false);
              _goEnd();
            }),
      ]),
    ]));
  }

  void _showCertificate() {
    _speak("Here is your certificate, $_name. Great gardening!");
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
                  Text(_name, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Color(0xFF5A3B28))),
                  Text("Flowers: ${_eng.picked}/15. Types: ${_eng.typesCollected}/5. Great gardening!", style: const TextStyle(fontSize: 22, color: Color(0xFF5A3B28))),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(5, (i) => SizedBox(width: 70, height: 120, child: CustomPaint(painter: _FlowerIcon(i)))),
                  ),
                  Text("${DateTime.now().month}/${DateTime.now().day}/${DateTime.now().year}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF5A3B28))),
                ],
              ),
            ),
          ),
        )
    );
  }

  Widget _buildEnd() {
    final all = _eng.basket.toList()..addAll(_eng.flyers.map((f) => f.type));
    return _gradientPage(_card(Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Well done, $_name!', textAlign: TextAlign.center, style: _ts(38)),
      const SizedBox(height: 8),
      SizedBox(height: 240, width: 200, child: CustomPaint(painter: _CharPreview(_eng.isGirl, all))),
      Text('Flowers: ${_eng.picked}/15', style: _ts(40, w: FontWeight.w900)),
      Text('Types: ${_eng.typesCollected}/5', style: _ts(40, w: FontWeight.w900)),
      const SizedBox(height: 18),
      Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BigButton(
              label: 'Certificate',
              color: kMint,
              fontSize: 26,
              minH: 70,
              padH: 30,
              radius: 36,
              onTap: _showCertificate,
            ),
            const SizedBox(width: 16),
            BigButton(
              label: 'Play Again',
              color: kSun,
              fontSize: 26,
              minH: 70,
              padH: 30,
              radius: 36,
              onTap: _startGame,
            ),
          ]
      ),
      const SizedBox(height: 12),
      BigButton(
        label: 'Change player',
        color: kLav,
        fontSize: 22,
        minH: 60,
        radius: 32,
        onTap: () => setState(() => _phase = _Phase.start),
      ),
      const SizedBox(height: 12),
      BigButton(
        label: 'Exit',
        color: Colors.red.shade100,
        fontSize: 22,
        minH: 60,
        radius: 32,
        onTap: () => Navigator.of(context).pop(),
      ),
    ])));
  }
}
