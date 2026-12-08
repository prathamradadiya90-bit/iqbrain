import 'dart:math' as math;

/// Immutable recipe for the Emoji Avatars Bezier Pack (12 starters + full customization).
class EmojiAvatarRecipe {
  final String gender; // 'm' | 'f'
  final String age; // 'k' | 't' | 'a'
  final String skin; // hex
  final String hairStyle;
  final String hairColor; // hex
  final String eyeColor; // hex
  final String eyeStyle; // 'glossy' | 'classic'
  final String brow; // 'thin' | 'normal' | 'thick'
  final bool blush;
  final bool freckles;
  final bool? lashes; // null => auto (true for 'f', false for 'm')
  final String facialHair; // 'none' | 'stubble' | 'beard' | 'mustache'
  final String expression; // 12 expressions
  final String outfitType; // 7 outfits
  final String outfitColor;
  final String outfitColor2;
  final String? outfitStripes;
  final String glasses; // 'none' | 'round' | 'square' | 'sunglasses'
  final String glassesColor;
  final String hat; // 'none' | 'cap' | 'beanie' | 'grad'
  final String hatColor;
  final bool headphones;
  final bool earrings;
  final bool flower;
  final bool necklace;
  final String? scarf;
  final String bgType; // 'gradient' | 'sparkle' | 'rays' | 'bokeh' | 'transparent'
  final String bgC1;
  final String bgC2;

  const EmojiAvatarRecipe({
    this.gender = 'm',
    this.age = 't',
    this.skin = '#D4916A',
    this.hairStyle = 'quiff',
    this.hairColor = '#1d1b22',
    this.eyeColor = '#2f2420',
    this.eyeStyle = 'glossy',
    this.brow = 'thick',
    this.blush = true,
    this.freckles = false,
    this.lashes,
    this.facialHair = 'none',
    this.expression = 'happy',
    this.outfitType = 'jacket',
    this.outfitColor = '#e53935',
    this.outfitColor2 = '#1d1b22',
    this.outfitStripes,
    this.glasses = 'none',
    this.glassesColor = '#2b2b33',
    this.hat = 'none',
    this.hatColor = '#d9453d',
    this.headphones = false,
    this.earrings = false,
    this.flower = false,
    this.necklace = false,
    this.scarf,
    this.bgType = 'gradient',
    this.bgC1 = '#ffffff',
    this.bgC2 = '#e4e9f0',
  });

  EmojiAvatarRecipe copyWith({
    String? gender,
    String? age,
    String? skin,
    String? hairStyle,
    String? hairColor,
    String? eyeColor,
    String? eyeStyle,
    String? brow,
    bool? blush,
    bool? freckles,
    bool? lashes,
    bool clearLashes = false,
    String? facialHair,
    String? expression,
    String? outfitType,
    String? outfitColor,
    String? outfitColor2,
    String? outfitStripes,
    bool clearStripes = false,
    String? glasses,
    String? glassesColor,
    String? hat,
    String? hatColor,
    bool? headphones,
    bool? earrings,
    bool? flower,
    bool? necklace,
    String? scarf,
    bool clearScarf = false,
    String? bgType,
    String? bgC1,
    String? bgC2,
  }) =>
      EmojiAvatarRecipe(
        gender: gender ?? this.gender,
        age: age ?? this.age,
        skin: skin ?? this.skin,
        hairStyle: hairStyle ?? this.hairStyle,
        hairColor: hairColor ?? this.hairColor,
        eyeColor: eyeColor ?? this.eyeColor,
        eyeStyle: eyeStyle ?? this.eyeStyle,
        brow: brow ?? this.brow,
        blush: blush ?? this.blush,
        freckles: freckles ?? this.freckles,
        lashes: clearLashes ? null : (lashes ?? this.lashes),
        facialHair: facialHair ?? this.facialHair,
        expression: expression ?? this.expression,
        outfitType: outfitType ?? this.outfitType,
        outfitColor: outfitColor ?? this.outfitColor,
        outfitColor2: outfitColor2 ?? this.outfitColor2,
        outfitStripes:
            clearStripes ? null : (outfitStripes ?? this.outfitStripes),
        glasses: glasses ?? this.glasses,
        glassesColor: glassesColor ?? this.glassesColor,
        hat: hat ?? this.hat,
        hatColor: hatColor ?? this.hatColor,
        headphones: headphones ?? this.headphones,
        earrings: earrings ?? this.earrings,
        flower: flower ?? this.flower,
        necklace: necklace ?? this.necklace,
        scarf: clearScarf ? null : (scarf ?? this.scarf),
        bgType: bgType ?? this.bgType,
        bgC1: bgC1 ?? this.bgC1,
        bgC2: bgC2 ?? this.bgC2,
      );

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'age': age,
        'skin': skin,
        'hairStyle': hairStyle,
        'hairColor': hairColor,
        'eyeColor': eyeColor,
        'eyeStyle': eyeStyle,
        'brow': brow,
        'blush': blush,
        'freckles': freckles,
        if (lashes != null) 'lashes': lashes,
        'facialHair': facialHair,
        'expression': expression,
        'outfitType': outfitType,
        'outfitColor': outfitColor,
        'outfitColor2': outfitColor2,
        if (outfitStripes != null) 'outfitStripes': outfitStripes,
        'glasses': glasses,
        'glassesColor': glassesColor,
        'hat': hat,
        'hatColor': hatColor,
        'headphones': headphones,
        'earrings': earrings,
        'flower': flower,
        'necklace': necklace,
        if (scarf != null) 'scarf': scarf,
        'bgType': bgType,
        'bgC1': bgC1,
        'bgC2': bgC2,
      };

  factory EmojiAvatarRecipe.fromJson(Map<String, dynamic> json) =>
      EmojiAvatarRecipe(
        gender: json['gender'] as String? ?? 'm',
        age: json['age'] as String? ?? 't',
        skin: json['skin'] as String? ?? '#D4916A',
        hairStyle: json['hairStyle'] as String? ?? 'quiff',
        hairColor: json['hairColor'] as String? ?? '#1d1b22',
        eyeColor: json['eyeColor'] as String? ?? '#2f2420',
        eyeStyle: json['eyeStyle'] as String? ?? 'glossy',
        brow: json['brow'] as String? ?? 'thick',
        blush: json['blush'] as bool? ?? true,
        freckles: json['freckles'] as bool? ?? false,
        lashes: json['lashes'] as bool?,
        facialHair: json['facialHair'] as String? ?? 'none',
        expression: json['expression'] as String? ?? 'happy',
        outfitType: json['outfitType'] as String? ?? 'jacket',
        outfitColor: json['outfitColor'] as String? ?? '#e53935',
        outfitColor2: json['outfitColor2'] as String? ?? '#1d1b22',
        outfitStripes: json['outfitStripes'] as String?,
        glasses: json['glasses'] as String? ?? 'none',
        glassesColor: json['glassesColor'] as String? ?? '#2b2b33',
        hat: json['hat'] as String? ?? 'none',
        hatColor: json['hatColor'] as String? ?? '#d9453d',
        headphones: json['headphones'] as bool? ?? false,
        earrings: json['earrings'] as bool? ?? false,
        flower: json['flower'] as bool? ?? false,
        necklace: json['necklace'] as bool? ?? false,
        scarf: json['scarf'] as String?,
        bgType: json['bgType'] as String? ?? 'gradient',
        bgC1: json['bgC1'] as String? ?? '#ffffff',
        bgC2: json['bgC2'] as String? ?? '#e4e9f0',
      );
}

class _AgeGeom {
  final double hw, top, bot, ey, edx, erx, ery, my, browGap;
  final String torso;
  const _AgeGeom({
    required this.hw,
    required this.top,
    required this.bot,
    required this.ey,
    required this.edx,
    required this.erx,
    required this.ery,
    required this.my,
    required this.browGap,
    required this.torso,
  });
}

class _ExprSpec {
  final String label, eyes, mouth;
  final List<double> brow;
  final List<String> extras;
  final double blush;
  const _ExprSpec({
    required this.label,
    required this.eyes,
    required this.mouth,
    required this.brow,
    this.extras = const [],
    this.blush = 1.0,
  });
}

/// 1-to-1 Dart port of Emoji_Avatars_Bezier_Pack/avatar_engine.js.
abstract final class EmojiAvatarEngine {
  static const List<String> skinTones = [
    '#FDE7D6',
    '#F8D5BC',
    '#F0BF9E',
    '#E5A97F',
    '#D4916A',
    '#C27B55',
    '#AB6643',
    '#8F5232',
    '#744025',
    '#5E321C',
    '#4A2716',
    '#38200F',
  ];

  static const Map<String, String> hairColors = {
    'Black': '#1d1b22',
    'Dark brown': '#3b2417',
    'Brown': '#6a4126',
    'Auburn': '#9a4020',
    'Ginger': '#c8651e',
    'Blonde': '#e0b85e',
    'Silver': '#b9bec9',
    'Pink': '#ee6aa7',
    'Blue': '#3f7fe6',
    'Purple': '#8a5cd6',
  };

  static const Map<String, String> eyeColors = {
    'Brown': '#6b3f1f',
    'Dark': '#2f2420',
    'Hazel': '#8a6a2b',
    'Green': '#3f8a5a',
    'Blue': '#3c76c4',
    'Violet': '#7a55c0',
  };

  static const List<String> outfitColors = [
    '#e53935',
    '#f2a516',
    '#f2c94c',
    '#43a047',
    '#1e8f5a',
    '#17a2b8',
    '#2f6bd0',
    '#5b6ee1',
    '#7b5bd6',
    '#e86a92',
    '#ff7aa2',
    '#3a3a40',
    '#2f3e5c',
    '#ffffff',
    '#f6ecd9',
    '#8b5a2b',
  ];

  static const List<String> bgColors = [
    '#cfe8ff',
    '#d4f5e9',
    '#ffd9a8',
    '#ffe14d',
    '#ffd6f0',
    '#e6d9ff',
    '#efe8f5',
    '#dfeee6',
    '#fbe9c8',
    '#2a2540',
  ];

  static const Map<String, _AgeGeom> _ageMap = {
    'k': _AgeGeom(
        hw: 116,
        top: 74,
        bot: 290,
        ey: 199,
        edx: 54,
        erx: 22.5,
        ery: 29,
        my: 255,
        browGap: 17,
        torso: 'k'),
    't': _AgeGeom(
        hw: 112,
        top: 72,
        bot: 292,
        ey: 197,
        edx: 52,
        erx: 20.5,
        ery: 27,
        my: 257,
        browGap: 17,
        torso: 'a'),
    'a': _AgeGeom(
        hw: 107,
        top: 70,
        bot: 296,
        ey: 195,
        edx: 50,
        erx: 19,
        ery: 25,
        my: 259,
        browGap: 16,
        torso: 'a'),
  };

  static const Map<String, _ExprSpec> expressions = {
    'neutral': _ExprSpec(
        label: 'Neutral', eyes: 'open', mouth: 'smile_soft', brow: [0, 0, 0]),
    'smile':
        _ExprSpec(label: 'Smile', eyes: 'open', mouth: 'smile', brow: [-2, 0, 0]),
    'happy':
        _ExprSpec(label: 'Happy', eyes: 'open', mouth: 'grin', brow: [-4, 0, 0]),
    'laugh':
        _ExprSpec(label: 'Laugh', eyes: 'happy', mouth: 'laugh', brow: [-7, 0, 0]),
    'wink':
        _ExprSpec(label: 'Wink', eyes: 'wink', mouth: 'grin', brow: [-3, 0, -5]),
    'love': _ExprSpec(
        label: 'Love',
        eyes: 'heart',
        mouth: 'grin',
        brow: [-5, 0, 0],
        extras: ['hearts'],
        blush: 1.7),
    'excited': _ExprSpec(
        label: 'Excited',
        eyes: 'star',
        mouth: 'laugh',
        brow: [-9, 0, 0],
        extras: ['sparkles']),
    'surprised': _ExprSpec(
        label: 'Surprised', eyes: 'wide', mouth: 'o', brow: [-13, 0, 0]),
    'thinking': _ExprSpec(
        label: 'Thinking',
        eyes: 'lookup',
        mouth: 'smirk',
        brow: [-2, 0, -9],
        extras: ['dots']),
    'sad': _ExprSpec(
        label: 'Encourage', eyes: 'soft', mouth: 'frown', brow: [3, 9, 0]),
    'sleepy': _ExprSpec(
        label: 'Sleepy',
        eyes: 'half',
        mouth: 'tiny_o',
        brow: [3, 0, 0],
        extras: ['zzz']),
    'determined': _ExprSpec(
        label: 'Determined',
        eyes: 'open',
        mouth: 'grin_small',
        brow: [2, -8, 0]),
  };

  static const List<String> maleHairStyles = [
    'short',
    'side_part',
    'quiff',
    'buzz',
    'curly',
    'afro',
    'manbun',
    'turban',
    'bald',
  ];

  static const List<String> femaleHairStyles = [
    'bob',
    'long_straight',
    'long_wavy',
    'ponytail_side',
    'ponytail_high',
    'braids',
    'bun',
    'pixie',
    'curly_long',
    'hijab',
  ];

  static const List<String> allHairStyles = [
    ...maleHairStyles,
    ...femaleHairStyles,
  ];

  static const Map<String, String> hairLabels = {
    'short': 'Short crop',
    'side_part': 'Side part',
    'quiff': 'Quiff',
    'buzz': 'Buzz cut',
    'curly': 'Curly',
    'afro': 'Afro',
    'manbun': 'Man bun',
    'turban': 'Turban',
    'bald': 'Bald',
    'bob': 'Bob',
    'long_straight': 'Long straight',
    'long_wavy': 'Long wavy',
    'ponytail_side': 'Side ponytail',
    'ponytail_high': 'High ponytail',
    'braids': 'Twin braids',
    'bun': 'Top bun',
    'pixie': 'Pixie',
    'curly_long': 'Long curls',
    'hijab': 'Hijab',
  };

  static const List<String> outfits = [
    'tee',
    'hoodie',
    'jacket',
    'blazer',
    'sweater',
    'kurta',
    'denim',
  ];

  static const Map<String, String> outfitLabels = {
    'tee': 'T-shirt',
    'hoodie': 'Hoodie',
    'jacket': 'Jacket + tee',
    'blazer': 'Blazer',
    'sweater': 'Sweater',
    'kurta': 'Kurta',
    'denim': 'Denim jacket',
  };

  /// Exact 12 starter characters (6 men + 6 women) from starter_recipes.json.
  static const Map<String, EmojiAvatarRecipe> starterRecipes = {
    'Aarav': EmojiAvatarRecipe(
      gender: 'm',
      age: 't',
      skin: '#D4916A',
      hairStyle: 'quiff',
      hairColor: '#1d1b22',
      eyeColor: '#2f2420',
      brow: 'thick',
      expression: 'happy',
      outfitType: 'jacket',
      outfitColor: '#e53935',
      outfitColor2: '#1d1b22',
      outfitStripes: '#e53935',
      bgType: 'gradient',
      bgC1: '#ffffff',
      bgC2: '#e4e9f0',
    ),
    'Leo': EmojiAvatarRecipe(
      gender: 'm',
      age: 'k',
      skin: '#F0BF9E',
      hairStyle: 'curly',
      hairColor: '#3b2417',
      eyeColor: '#6b3f1f',
      freckles: true,
      brow: 'thick',
      expression: 'laugh',
      outfitType: 'sweater',
      outfitColor: '#f2c94c',
      bgType: 'sparkle',
      bgC1: '#ffd9a8',
      bgC2: '#ffb98a',
    ),
    'Marcus': EmojiAvatarRecipe(
      gender: 'm',
      age: 'a',
      skin: '#744025',
      hairStyle: 'short',
      hairColor: '#1d1b22',
      eyeColor: '#2f2420',
      facialHair: 'beard',
      brow: 'thick',
      expression: 'smile',
      hat: 'cap',
      hatColor: '#d9453d',
      outfitType: 'denim',
      outfitColor: '#4a78b0',
      outfitColor2: '#f3e9d6',
      bgType: 'gradient',
      bgC1: '#cfe8ff',
      bgC2: '#eaf6ff',
    ),
    'Ethan': EmojiAvatarRecipe(
      gender: 'm',
      age: 'a',
      skin: '#F8D5BC',
      hairStyle: 'side_part',
      hairColor: '#6a4126',
      eyeColor: '#8a6a2b',
      facialHair: 'stubble',
      brow: 'normal',
      glasses: 'square',
      glassesColor: '#2b2b33',
      expression: 'neutral',
      outfitType: 'blazer',
      outfitColor: '#2f3e5c',
      outfitColor2: '#ffffff',
      bgType: 'gradient',
      bgC1: '#dfeee6',
      bgC2: '#f4faf6',
    ),
    'Kabir': EmojiAvatarRecipe(
      gender: 'm',
      age: 't',
      skin: '#C27B55',
      hairStyle: 'buzz',
      hairColor: '#1d1b22',
      eyeColor: '#2f2420',
      brow: 'normal',
      headphones: true,
      expression: 'wink',
      outfitType: 'hoodie',
      outfitColor: '#5b6ee1',
      bgType: 'gradient',
      bgC1: '#ffd9a8',
      bgC2: '#ff9f7a',
    ),
    'Yuki': EmojiAvatarRecipe(
      gender: 'm',
      age: 't',
      skin: '#FDE7D6',
      hairStyle: 'side_part',
      hairColor: '#1d1b22',
      eyeColor: '#2f2420',
      brow: 'thin',
      expression: 'smile',
      outfitType: 'tee',
      outfitColor: '#17a2b8',
      bgType: 'rays',
      bgC1: '#bfe8ff',
      bgC2: '#8fd0ff',
    ),
    'Priya': EmojiAvatarRecipe(
      gender: 'f',
      age: 't',
      skin: '#D4916A',
      hairStyle: 'long_wavy',
      hairColor: '#1d1b22',
      eyeColor: '#2f2420',
      brow: 'thin',
      expression: 'happy',
      earrings: true,
      outfitType: 'kurta',
      outfitColor: '#e86a92',
      outfitColor2: '#f2c94c',
      bgType: 'sparkle',
      bgC1: '#ffd6f0',
      bgC2: '#e6d9ff',
    ),
    'Mia': EmojiAvatarRecipe(
      gender: 'f',
      age: 'k',
      skin: '#E5A97F',
      hairStyle: 'braids',
      hairColor: '#1d1b22',
      eyeColor: '#6b3f1f',
      freckles: true,
      brow: 'normal',
      glasses: 'round',
      glassesColor: '#7a3fd0',
      expression: 'excited',
      outfitType: 'hoodie',
      outfitColor: '#ff7aa2',
      bgType: 'sparkle',
      bgC1: '#ffd6f0',
      bgC2: '#d9d0ff',
    ),
    'Zara': EmojiAvatarRecipe(
      gender: 'f',
      age: 'a',
      skin: '#AB6643',
      hairStyle: 'bob',
      hairColor: '#3b2417',
      eyeColor: '#2f2420',
      brow: 'thin',
      necklace: true,
      earrings: true,
      expression: 'smile',
      outfitType: 'blazer',
      outfitColor: '#7a2e4d',
      outfitColor2: '#ffffff',
      bgType: 'gradient',
      bgC1: '#efe8f5',
      bgC2: '#dcd0ec',
    ),
    'Emma': EmojiAvatarRecipe(
      gender: 'f',
      age: 'a',
      skin: '#F8D5BC',
      hairStyle: 'ponytail_side',
      hairColor: '#e0b85e',
      eyeColor: '#3c76c4',
      brow: 'thin',
      glasses: 'round',
      glassesColor: '#17171f',
      expression: 'thinking',
      outfitType: 'hoodie',
      outfitColor: '#3a3a40',
      bgType: 'gradient',
      bgC1: '#ffe14d',
      bgC2: '#ffb347',
    ),
    'Amara': EmojiAvatarRecipe(
      gender: 'f',
      age: 't',
      skin: '#4A2716',
      hairStyle: 'ponytail_high',
      hairColor: '#1d1b22',
      eyeColor: '#2f2420',
      brow: 'normal',
      expression: 'determined',
      outfitType: 'jacket',
      outfitColor: '#1e8f5a',
      outfitColor2: '#f4fff8',
      bgType: 'gradient',
      bgC1: '#c9f2d9',
      bgC2: '#f1fff6',
    ),
    'Layla': EmojiAvatarRecipe(
      gender: 'f',
      age: 'a',
      skin: '#E5A97F',
      hairStyle: 'hijab',
      hairColor: '#2f6bd0',
      eyeColor: '#6b3f1f',
      brow: 'thin',
      expression: 'love',
      outfitType: 'sweater',
      outfitColor: '#f6ecd9',
      bgType: 'gradient',
      bgC1: '#d4f5e9',
      bgC2: '#f9fff7',
    ),
  };

  /* ---------- color math ---------- */
  static List<int> _hx(String c) {
    final clean = c.replaceAll('#', '');
    if (clean.length != 6) return const [128, 128, 128];
    return [
      int.tryParse(clean.substring(0, 2), radix: 16) ?? 128,
      int.tryParse(clean.substring(2, 4), radix: 16) ?? 128,
      int.tryParse(clean.substring(4, 6), radix: 16) ?? 128,
    ];
  }

  static String _toHex(List<double> a) {
    final buf = StringBuffer('#');
    for (final v in a) {
      final iv = v.round().clamp(0, 255);
      buf.write(iv.toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

  static String _mix(String c, String t, double k) {
    final a = _hx(c);
    final b = _hx(t);
    return _toHex([
      for (var i = 0; i < 3; i++) a[i] * (1 - k) + b[i] * k,
    ]);
  }

  static String _dark(String c, [double k = 0.2]) => _mix(c, '#000000', k);
  static String _light(String c, [double k = 0.2]) => _mix(c, '#ffffff', k);
  static String _n(double v) => ((v * 10).round() / 10).toString();

  static String _lg(
    String id,
    num x1,
    num y1,
    num x2,
    num y2,
    List<(double, String, [double?])> stops,
  ) {
    final sb = StringBuffer(
      '<linearGradient id="$id" gradientUnits="userSpaceOnUse" x1="$x1" y1="$y1" x2="$x2" y2="$y2">',
    );
    for (final s in stops) {
      sb.write('<stop offset="${s.$1}" stop-color="${s.$2}"');
      if (s.$3 != null) sb.write(' stop-opacity="${s.$3}"');
      sb.write('/>');
    }
    sb.write('</linearGradient>');
    return sb.toString();
  }

  static String _rg(
    String id,
    num cx,
    num cy,
    num r,
    List<(double, String, [double?])> stops,
  ) {
    final sb = StringBuffer(
      '<radialGradient id="$id" gradientUnits="userSpaceOnUse" cx="$cx" cy="$cy" r="$r">',
    );
    for (final s in stops) {
      sb.write('<stop offset="${s.$1}" stop-color="${s.$2}"');
      if (s.$3 != null) sb.write(' stop-opacity="${s.$3}"');
      sb.write('/>');
    }
    sb.write('</radialGradient>');
    return sb.toString();
  }

  static String _rgb(
    String id,
    List<(double, String, double)> stops,
  ) {
    final sb = StringBuffer('<radialGradient id="$id" cx=".5" cy=".5" r=".5">');
    for (final s in stops) {
      sb.write(
          '<stop offset="${s.$1}" stop-color="${s.$2}" stop-opacity="${s.$3}"/>');
    }
    sb.write('</radialGradient>');
    return sb.toString();
  }

  static String _facePath(_AgeGeom P, String g) {
    const cx = 200.0;
    final hw = P.hw;
    final t = P.top;
    final b = P.bot;
    final my = (t + b) / 2 + 4;
    final gj = g == 'm' ? 0.6 : 0.5;
    final r =
        'C${_n(cx + hw * .6)} $t ${cx + hw} ${_n(t + (my - t) * .4)} ${cx + hw} ${_n(my)}'
        ' C${cx + hw} ${_n(my + (b - my) * .62)} ${_n(cx + hw * gj)} $b $cx $b';
    final lf =
        ' C${_n(cx - hw * gj)} $b ${cx - hw} ${_n(my + (b - my) * .62)} ${cx - hw} ${_n(my)}'
        ' C${cx - hw} ${_n(t + (my - t) * .4)} ${_n(cx - hw * .6)} $t $cx $t'
        'Z';
    return 'M$cx $t $r$lf';
  }

  static String _torsoPath(String g, String a) {
    if (a == 'k') {
      return 'M96 400 C96 362 126 336 164 326 Q200 342 236 326 C274 336 304 362 304 400Z';
    }
    if (g == 'f') {
      return 'M72 400 C72 356 108 328 154 318 Q200 340 246 318 C292 328 328 356 328 400Z';
    }
    return 'M52 400 C52 352 94 324 148 316 Q200 340 252 316 C306 324 348 352 348 400Z';
  }

  static ({String back, String front, String over, String shadow}) _hairShapes(
    String style,
    String col,
    _AgeGeom P,
    String uid,
  ) {
    final hw = P.hw;
    final T = P.top;
    final my = (P.top + P.bot) / 2 + 4;
    final F = 'url(#hg$uid)';
    final dk = _dark(col, 0.3);
    final hl = _light(col, 0.62);
    final sideY = my + 6;
    final hairY = T + 46;

    String cap(double vol, [double? hl_, double wide = 8]) {
      final w = hw + wide;
      final tv = T - 34 - vol;
      final hly = hl_ ?? hairY;
      return 'M${200 - w} $sideY C${200 - w - 16} ${T + 34} ${_n(200 - hw * .56)} $tv 200 $tv'
          ' C${_n(200 + hw * .56)} $tv ${200 + w + 16} ${T + 34} ${200 + w} $sideY'
          ' C${200 + w - 6} ${sideY - 50} ${_n(200 + hw * .42)} ${hly - 6} 200 $hly'
          ' C${_n(200 - hw * .42)} ${hly - 6} ${200 - w + 6} ${sideY - 50} ${200 - w} ${sideY}Z';
    }

    String sweep() {
      final w = hw + 8;
      final tv = T - 38;
      return 'M${200 - w} $sideY C${200 - w - 16} ${T + 34} ${_n(200 - hw * .56)} $tv 206 $tv'
          ' C${_n(200 + hw * .6)} $tv ${200 + w + 16} ${T + 34} ${200 + w} $sideY'
          ' C${200 + w - 6} ${sideY - 54} ${200 + 62} ${hairY - 8} 176 ${hairY + 6}'
          ' C${200 - 56} ${hairY + 16} ${200 - w + 10} ${sideY - 54} ${200 - w} ${sideY}Z';
    }

    String shine([double k = 0]) =>
        '<path d="M${_n(200 - hw * .56)} ${T - 6} Q200 ${T - 50 - k} ${_n(200 + hw * .5)} ${T - 4}" stroke="$hl" stroke-width="11" fill="none" stroke-linecap="round" opacity=".34"/>'
        '<path d="M${_n(200 - hw * .42)} ${T - 16} Q200 ${T - 44 - k} ${_n(200 + hw * .3)} ${T - 16}" stroke="#fff" stroke-width="3.5" fill="none" stroke-linecap="round" opacity=".42"/>';

    String path_(String d) => '<path d="$d" fill="$F"/>';

    var back = '', front = '', over = '', shadow = '';
    final L = 200 - hw - 8;
    final Rr = 200 + hw + 8;

    switch (style) {
      case 'short':
        front = path_(cap(0)) + shine();
        shadow = cap(0);
      case 'side_part':
        front = path_(sweep()) + shine();
        shadow = sweep();
      case 'buzz':
        front = '<path d="${cap(-8, T + 30)}" fill="$F" opacity=".88"/>${shine(-8)}';
        shadow = cap(-8, T + 30);
      case 'quiff':
        front = '${path_(sweep())}<path d="M118 ${T + 40} C102 ${T - 24} 168 ${T - 70} 250 ${T - 52} C308 ${T - 40} 330 ${T + 10} 316 ${T + 50} C290 ${T + 6} 250 ${T - 4} 200 ${T + 4} C160 ${T + 10} 130 ${T + 24} 118 ${T + 40}Z" fill="$F"/>${shine(26)}';
        shadow = sweep();
      case 'curly':
      case 'afro':
      case 'curly_long':
        final k = style == 'afro' ? 1.22 : 1.0;
        final r = style == 'afro' ? 36 : 31;
        final cyC = T + 70;
        for (var ang = 168; ang <= 372; ang += 15) {
          final rad = ang * math.pi / 180;
          final x = 200 + (hw + 10) * k * math.cos(rad);
          final y = cyC + (hw * .95) * k * math.sin(rad);
          back += '<circle cx="${_n(x)}" cy="${_n(y)}" r="$r" fill="$F"/>';
        }
        if (style == 'curly_long') {
          for (var i = 0; i < 6; i++) {
            back +=
                '<circle cx="${L - 6 - (i % 2) * 6}" cy="${sideY + i * 36}" r="30" fill="$F"/>'
                '<circle cx="${Rr + 6 + (i % 2) * 6}" cy="${sideY + i * 36}" r="30" fill="$F"/>';
          }
        }
        front = path_(cap(0, T + 52));
        const offsets = [-2, -1, 0, 1, 2];
        for (var j = 0; j < offsets.length; j++) {
          final i = offsets[j];
          front +=
              '<circle cx="${200 + i * 34}" cy="${T + 46 + (j % 2) * 7}" r="19" fill="$F"/>';
        }
        front +=
            '<path d="M${200 - 60} ${T - 8} q26 -22 52 -8 M${200 + 14} ${T - 18} q26 -12 50 6" stroke="$hl" stroke-width="7" fill="none" opacity=".4" stroke-linecap="round"/>';
        shadow = cap(0, T + 52);
      case 'manbun':
        back =
            '<circle cx="200" cy="${T - 34}" r="31" fill="$F"/><circle cx="190" cy="${T - 44}" r="9" fill="$hl" opacity=".4"/>';
        front = path_(cap(0)) + shine();
        shadow = cap(0);
      case 'turban':
        final sb = StringBuffer('<path d="${cap(10, T + 30, 12)}" fill="$F"/>');
        for (var i = 0; i < 3; i++) {
          sb.write(
              '<path d="M${L + 8 + i * 10} ${sideY - 20 - i * 22} Q200 ${T + 6 - i * 4} ${Rr - 8 - i * 10} ${sideY - 20 - i * 22}" stroke="$dk" stroke-width="4" fill="none" opacity=".5"/>');
        }
        sb.write(shine(10));
        front = sb.toString();
        shadow = cap(10, T + 30, 12);
      case 'bob':
        back =
            '<path d="M${L - 14} $sideY C${L - 30} ${sideY + 70} ${L - 14} ${sideY + 118} ${L + 26} ${sideY + 112} L${Rr - 26} ${sideY + 112} C${Rr + 14} ${sideY + 118} ${Rr + 30} ${sideY + 70} ${Rr + 14} $sideY C${Rr + 12} ${T - 20} 262 ${T - 40} 200 ${T - 40} C138 ${T - 40} ${L - 12} ${T - 20} ${L - 14} ${sideY}Z" fill="$F"/>';
        front = path_(sweep()) + shine();
        shadow = sweep();
      case 'pixie':
        front =
            '${path_(sweep())}<path d="M${L + 2} $sideY q-8 28 8 46 q10 -30 6 -50Z" fill="$F"/><path d="M${Rr - 2} $sideY q8 28 -8 46 q-10 -30 -6 -50Z" fill="$F"/>${shine()}';
        shadow = sweep();
      case 'long_straight':
      case 'long_wavy':
        final wavy = style == 'long_wavy';
        final lt = wavy
            ? 'C${L - 26} ${sideY + 60} ${L - 4} ${sideY + 110} ${L - 22} ${sideY + 160} C${L - 38} ${sideY + 206} ${L - 6} ${sideY + 250} ${L - 16} 414'
            : 'C${L - 28} ${sideY + 90} ${L - 24} ${sideY + 170} ${L - 16} 414';
        final rt = wavy
            ? 'C${Rr + 6} ${sideY + 250} ${Rr + 38} ${sideY + 206} ${Rr + 22} ${sideY + 160} C${Rr + 4} ${sideY + 110} ${Rr + 26} ${sideY + 60} ${Rr + 14} $sideY'
            : 'C${Rr + 24} ${sideY + 170} ${Rr + 28} ${sideY + 90} ${Rr + 14} $sideY';
        back =
            '<path d="M${L - 14} $sideY $lt L${Rr + 16} 414 $rt C${Rr + 12} ${T - 20} 262 ${T - 40} 200 ${T - 40} C138 ${T - 40} ${L - 12} ${T - 20} ${L - 14} ${sideY}Z" fill="$F"/>';
        front =
            '${path_(cap(0, T + 40))}<path d="M200 ${T - 30} L200 ${T + 40}" stroke="$dk" stroke-width="3" opacity=".4"/>${shine()}';
        shadow = cap(0, T + 40);
      case 'ponytail_side':
        front = path_(sweep()) + shine();
        over =
            '<g transform="translate(-12 4)"><path d="M${L + 16} ${sideY - 70} C${L - 50} ${sideY - 30} ${L - 60} ${sideY + 50} ${L - 24} ${sideY + 108} C${L - 8} ${sideY + 138} ${L + 40} ${sideY + 146} ${L + 54} ${sideY + 108} C${L + 56} ${sideY + 50} ${L + 38} ${sideY - 10} ${L + 34} ${sideY - 52}Z" fill="$F"/><path d="M${L - 14} ${sideY + 10} q16 46 10 88" stroke="$hl" stroke-width="7" fill="none" opacity=".4" stroke-linecap="round"/><ellipse cx="${L + 20}" cy="${sideY - 56}" rx="13" ry="11" fill="#f2a516"/><ellipse cx="${L + 16}" cy="${sideY - 60}" rx="4.5" ry="3" fill="#fff" opacity=".6"/></g>';
        shadow = sweep();
      case 'ponytail_high':
        back =
            '<path d="M${200 + hw - 22} ${T - 10} C${Rr + 52} ${T - 86} ${Rr + 78} ${T + 10} ${Rr + 40} ${T + 110} C${Rr + 22} ${T + 74} ${Rr + 8} ${T + 34} ${200 + hw - 34} ${T + 8}Z" fill="$F"/>';
        front =
            '${path_(cap(0))}${shine()}<ellipse cx="${200 + hw - 12}" cy="${T - 2}" rx="13" ry="15" fill="#ee6aa7"/><ellipse cx="${200 + hw - 15}" cy="${T - 6}" rx="4" ry="5" fill="#fff" opacity=".55"/>';
        shadow = cap(0);
      case 'braids':
        front = path_(cap(0)) + shine();
        shadow = cap(0);
        for (final s in [-1, 1]) {
          for (var i = 0; i < 5; i++) {
            final bx = 200 + s * (hw + 8 + i * 2);
            final by = sideY + 40 + i * 34;
            over +=
                '<ellipse cx="$bx" cy="$by" rx="21" ry="21" fill="$F"/><path d="M${bx - 12} ${by - 8} q12 15 24 0" stroke="$dk" stroke-width="3.2" fill="none"/><ellipse cx="${bx - 6}" cy="${by - 9}" rx="5.5" ry="3" fill="$hl" opacity=".45"/>';
          }
          over +=
              '<ellipse cx="${200 + s * (hw + 18)}" cy="${sideY + 40 + 5 * 34 - 8}" rx="11" ry="10" fill="#ee6aa7"/>';
        }
      case 'bun':
        back =
            '<circle cx="200" cy="${T - 28}" r="37" fill="$F"/><circle cx="188" cy="${T - 40}" r="10" fill="$hl" opacity=".4"/>';
        front = path_(cap(0)) + shine();
        shadow = cap(0);
      case 'hijab':
        back =
            '<path d="M${L - 22} $sideY C${L - 36} ${T - 12} 144 ${T - 52} 200 ${T - 52} C256 ${T - 52} ${Rr + 36} ${T - 12} ${Rr + 22} $sideY C${Rr + 28} ${sideY + 84} ${Rr + 8} ${sideY + 130} ${Rr + 36} 414 L${L - 36} 414 C${L - 8} ${sideY + 130} ${L - 28} ${sideY + 84} ${L - 22} ${sideY}Z" fill="$F"/>';
        front =
            '<path d="M${L - 4} ${sideY - 8} C$L ${T + 4} 146 ${T - 16} 200 ${T - 16} C254 ${T - 16} $Rr ${T + 4} ${Rr + 4} ${sideY - 8} C${Rr - 16} ${sideY - 48} 262 ${T + 28} 200 ${T + 26} C138 ${T + 28} ${L + 16} ${sideY - 48} ${L - 4} ${sideY - 8}Z" fill="${_light(col, .1)}"/><path d="M${L + 6} ${sideY - 14} C${L + 26} ${sideY - 52} 150 ${T + 30} 200 ${T + 30}" stroke="$dk" stroke-width="3.5" fill="none" opacity=".35"/>${shine(-6)}';
      default:
        break;
    }
    return (back: back, front: front, over: over, shadow: shadow);
  }

  static String _eyeSVG(
    String kind,
    String side,
    double cx,
    double cy,
    double rx,
    double ry,
    String iris,
    String style,
    bool lashes,
    String skin,
    String uid,
  ) {
    final k = '$uid$side';
    final sgn = side == 'L' ? -1 : 1;
    const ink = '#241618';

    String glossy([double ox = 0, double oy = 0, double sc = 1]) {
      final x = cx + ox;
      final y = cy + oy;
      final a = rx * sc;
      final b = ry * sc;
      final sb = StringBuffer(
        '<defs>${_rg('eg$k', x, y + b * .5, b * 1.4, [
              (0, _light(iris, .55), 1),
              (.5, _dark(iris, .1), 1),
              (1, '#170e0e', 1),
            ])}</defs>',
      );
      if (style == 'classic') {
        final ir = math.min(a * .86, b * .74);
        sb.write(
          '<defs>${_lg('es$k', 0, y - b, 0, y + b, [
                (0, '#c9d0df'),
                (.35, '#ffffff'),
                (1, '#f4f6fb'),
              ])}${_rg('ei$k', x, y + ir * .5, ir * 1.5, [
                (0, _light(iris, .5), 1),
                (.5, iris, 1),
                (1, _dark(iris, .42), 1),
              ])}</defs>',
        );
        sb.write(
            '<ellipse cx="$x" cy="$y" rx="${_n(a)}" ry="${_n(b)}" fill="url(#es$k)"/>');
        sb.write(
            '<circle cx="$x" cy="${_n(y + 2)}" r="${_n(ir)}" fill="url(#ei$k)"/><circle cx="$x" cy="${_n(y + 2)}" r="${_n(ir * .46)}" fill="#140c0c"/>');
        sb.write(
            '<circle cx="${_n(x - ir * .36)}" cy="${_n(y - ir * .32)}" r="${_n(ir * .3)}" fill="#fff"/><circle cx="${_n(x + ir * .4)}" cy="${_n(y + ir * .5)}" r="${_n(ir * .14)}" fill="#fff" opacity=".9"/>');
      } else {
        sb.write(
            '<ellipse cx="$x" cy="$y" rx="${_n(a)}" ry="${_n(b)}" fill="url(#eg$k)"/>');
        sb.write(
            '<ellipse cx="${_n(x - a * .3)}" cy="${_n(y - b * .36)}" rx="${_n(a * .38)}" ry="${_n(b * .3)}" fill="#fff"/>');
        sb.write(
            '<circle cx="${_n(x + a * .36)}" cy="${_n(y + b * .4)}" r="${_n(a * .16)}" fill="#fff" opacity=".92"/>');
        sb.write(
            '<ellipse cx="$x" cy="${_n(y + b * .68)}" rx="${_n(a * .52)}" ry="${_n(b * .12)}" fill="${_light(iris, .7)}" opacity=".4"/>');
      }
      sb.write(
          '<path d="M${_n(x - a - 1)} ${_n(y - b * .1)} Q${_n(x - a * .6)} ${_n(y - b * 1.12)} $x ${_n(y - b * 1.12)} Q${_n(x + a * .6)} ${_n(y - b * 1.12)} ${_n(x + a + 1)} ${_n(y - b * .1)}" stroke="$ink" stroke-width="5.5" fill="none" stroke-linecap="round" opacity=".92"/>');
      if (lashes) {
        sb.write(
            '<path d="M${_n(x + sgn * (a + 1))} ${_n(y - b * .15)} q${sgn * 9} -5 ${sgn * 11} ${_n(-b * .42)}" stroke="$ink" stroke-width="4.5" fill="none" stroke-linecap="round"/>');
      }
      return sb.toString();
    }

    switch (kind) {
      case 'soft':
        return glossy(0, 2, 1.04);
      case 'wide':
        return glossy(0, 0, 1.12);
      case 'lookup':
        return glossy(3, -3, 1);
      case 'happy':
        return '<path d="M${_n(cx - rx * 1.05)} ${_n(cy + 8)} Q$cx ${_n(cy - ry * 1.15)} ${_n(cx + rx * 1.05)} ${_n(cy + 8)}" stroke="$ink" stroke-width="7" fill="none" stroke-linecap="round"/>';
      case 'wink':
        return side == 'R'
            ? '<path d="M${_n(cx - rx * 1.05)} ${_n(cy + 7)} Q$cx ${_n(cy - ry * 1.1)} ${_n(cx + rx * 1.05)} ${_n(cy + 7)}" stroke="$ink" stroke-width="7" fill="none" stroke-linecap="round"/>'
            : glossy(0, 0, 1);
      case 'half':
        final ly = cy - ry + 2 * ry * .5;
        return '${glossy(0, 3, 1)}<path d="M${_n(cx - rx - 4)} ${_n(cy - ry - 10)} H${_n(cx + rx + 4)} V${_n(ly)} Q$cx ${_n(ly + 8)} ${_n(cx - rx - 4)} ${_n(ly)}Z" fill="$skin"/><path d="M${_n(cx - rx - 1)} ${_n(ly)} Q$cx ${_n(ly + 8)} ${_n(cx + rx + 1)} ${_n(ly)}" stroke="$ink" stroke-width="5.5" fill="none" stroke-linecap="round"/>';
      case 'heart':
        final w = rx * 1.15;
        final h = ry * 1.05;
        return '<defs>${_lg('hh$k', 0, cy - h, 0, cy + h, [
              (0, '#ff7a9c'),
              (1, '#d81b50'),
            ])}</defs><path d="M$cx ${_n(cy + h * .95)} C${_n(cx - w * 1.5)} ${_n(cy + h * .1)} ${_n(cx - w * .85)} ${_n(cy - h * 1.05)} $cx ${_n(cy - h * .3)} C${_n(cx + w * .85)} ${_n(cy - h * 1.05)} ${_n(cx + w * 1.5)} ${_n(cy + h * .1)} $cx ${_n(cy + h * .95)}Z" fill="url(#hh$k)"/><ellipse cx="${_n(cx - w * .42)}" cy="${_n(cy - h * .28)}" rx="${_n(w * .24)}" ry="${_n(h * .16)}" fill="#fff" opacity=".75" transform="rotate(-30 ${_n(cx - w * .42)} ${_n(cy - h * .28)})"/>';
      case 'star':
        final R = ry * 1.12;
        final r = R * .46;
        final pts = <String>[];
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final rr = i.isOdd ? r : R;
          pts.add('${_n(cx + rr * math.cos(a))} ${_n(cy + rr * math.sin(a))}');
        }
        return '<defs>${_lg('hs$k', 0, cy - R, 0, cy + R, [
              (0, '#fff3a0'),
              (1, '#f2a516'),
            ])}</defs><polygon points="${pts.join(' ')}" fill="url(#hs$k)" stroke="#d98a0f" stroke-width="2" stroke-linejoin="round"/><circle cx="${_n(cx - R * .22)}" cy="${_n(cy - R * .22)}" r="${_n(R * .14)}" fill="#fff" opacity=".85"/>';
      default:
        return glossy(0, 0, 1);
    }
  }

  static String _mouthSVG(String kind, double my, String uid, String lip) {
    const cx = 200.0;
    final dk = _dark(lip, .25);
    String open(double w, double dp, bool teeth) {
      final d =
          'M${cx - w} ${my - 3} Q$cx ${my + 7} ${cx + w} ${my - 3} C${cx + w - 2} ${_n(my + dp * .62)} ${cx + w * .5} ${my + dp} $cx ${my + dp} C${cx - w * .5} ${my + dp} ${cx - w + 2} ${_n(my + dp * .62)} ${cx - w} ${my - 3}Z';
      final sb = StringBuffer(
        '<defs><clipPath id="mc$uid"><path d="$d"/></clipPath>${_lg('mg$uid', 0, my, 0, my + dp, [
              (0, '#8a2a38'),
              (1, '#4a1019'),
            ])}</defs><path d="$d" fill="url(#mg$uid)"/><g clip-path="url(#mc$uid)"><ellipse cx="$cx" cy="${_n(my + dp * .86)}" rx="${_n(w * .62)}" ry="${_n(dp * .3)}" fill="#ee7f8d"/>',
      );
      if (teeth) {
        sb.write(
            '<path d="M${cx - w} ${my - 4} Q$cx ${my + 6} ${cx + w} ${my - 4} L${cx + w} ${my + 10} Q$cx ${my + 20} ${cx - w} ${my + 10}Z" fill="#fff"/><path d="M${cx - w} ${my + 10} Q$cx ${my + 20} ${cx + w} ${my + 10}" stroke="#d9dde8" stroke-width="2" fill="none"/>');
      }
      sb.write(
          '</g><path d="$d" fill="none" stroke="$dk" stroke-width="3.5" stroke-linejoin="round"/>');
      return sb.toString();
    }

    switch (kind) {
      case 'smile_soft':
        return '<path d="M${cx - 20} ${my + 1} Q$cx ${my + 12} ${cx + 20} ${my + 1}" stroke="$dk" stroke-width="5" fill="none" stroke-linecap="round"/>';
      case 'smile':
        return '<path d="M${cx - 26} $my Q$cx ${my + 22} ${cx + 26} $my" stroke="$dk" stroke-width="5.5" fill="none" stroke-linecap="round"/><path d="M${cx - 29} ${my - 3} q-3 3 0 7 M${cx + 29} ${my - 3} q3 3 0 7" stroke="$dk" stroke-width="3" fill="none" stroke-linecap="round" opacity=".7"/>';
      case 'grin':
        return open(27, 30, true);
      case 'grin_small':
        return open(20, 20, true);
      case 'laugh':
        return open(33, 42, true);
      case 'o':
        return '<ellipse cx="$cx" cy="${my + 10}" rx="12" ry="16" fill="#4a1019"/><ellipse cx="$cx" cy="${my + 19}" rx="8" ry="6" fill="#ee7f8d"/><ellipse cx="$cx" cy="${my + 10}" rx="12" ry="16" fill="none" stroke="$dk" stroke-width="3.5"/>';
      case 'tiny_o':
        return '<ellipse cx="$cx" cy="${my + 8}" rx="8" ry="9" fill="#5a1620"/><ellipse cx="$cx" cy="${my + 8}" rx="8" ry="9" fill="none" stroke="$dk" stroke-width="3"/>';
      case 'frown':
        return '<path d="M${cx - 20} ${my + 14} Q$cx ${my - 3} ${cx + 20} ${my + 14}" stroke="$dk" stroke-width="5.5" fill="none" stroke-linecap="round"/>';
      case 'smirk':
        return '<path d="M${cx - 18} ${my + 6} Q${cx + 6} ${my + 16} ${cx + 26} ${my - 4}" stroke="$dk" stroke-width="5.5" fill="none" stroke-linecap="round"/>';
      default:
        return '';
    }
  }

  static String _browSVG(
      double cx, double y, int side, double tilt, String style, String col) {
    final w = switch (style) {
      'thin' => 4.5,
      'thick' => 10.0,
      _ => 7.0,
    };
    final x1 = cx - 25;
    final x2 = cx + 25;
    final inner = y - tilt;
    return side < 0
        ? '<path d="M$x1 ${y + 4 + tilt * .15} Q$cx ${y - 11} $x2 ${_n(inner)}" stroke="$col" stroke-width="$w" fill="none" stroke-linecap="round"/>'
        : '<path d="M$x1 ${_n(inner)} Q$cx ${y - 11} $x2 ${y + 4 + tilt * .15}" stroke="$col" stroke-width="$w" fill="none" stroke-linecap="round"/>';
  }

  static String _extrasSVG(List<String> list) {
    final sb = StringBuffer();
    for (final e in list) {
      if (e == 'hearts') {
        for (final h in const [(318, 120, 15), (342, 164, 10), (300, 86, 9)]) {
          sb.write(
              '<path d="M${h.$1} ${h.$2 + h.$3 * .9} C${h.$1 - h.$3 * 1.5} ${h.$2 + h.$3 * .1} ${h.$1 - h.$3 * .8} ${h.$2 - h.$3} ${h.$1} ${h.$2 - h.$3 * .3} C${h.$1 + h.$3 * .8} ${h.$2 - h.$3} ${h.$1 + h.$3 * 1.5} ${h.$2 + h.$3 * .1} ${h.$1} ${h.$2 + h.$3 * .9}Z" fill="#ff5c85" opacity=".92"/>');
        }
      } else if (e == 'sparkles') {
        for (final h in const [(320, 100, 14), (88, 120, 10), (340, 170, 8)]) {
          sb.write(
              '<path d="M${h.$1} ${h.$2 - h.$3} L${h.$1 + h.$3 * .3} ${h.$2 - h.$3 * .3} L${h.$1 + h.$3} ${h.$2} L${h.$1 + h.$3 * .3} ${h.$2 + h.$3 * .3} L${h.$1} ${h.$2 + h.$3} L${h.$1 - h.$3 * .3} ${h.$2 + h.$3 * .3} L${h.$1 - h.$3} ${h.$2} L${h.$1 - h.$3 * .3} ${h.$2 - h.$3 * .3}Z" fill="#ffd54a" stroke="#f2a516" stroke-width="1.5"/>');
        }
      } else if (e == 'dots') {
        sb.write(
            '<circle cx="322" cy="150" r="6" fill="#9aa3b5"/><circle cx="340" cy="128" r="8" fill="#9aa3b5"/><circle cx="362" cy="100" r="11" fill="#9aa3b5"/>');
      } else if (e == 'zzz') {
        sb.write(
            '<text x="318" y="124" font-family="Arial,Helvetica,sans-serif" font-weight="700" font-size="30" fill="#7a8aa8">Z</text><text x="342" y="98" font-family="Arial,Helvetica,sans-serif" font-weight="700" font-size="22" fill="#7a8aa8">z</text>');
      }
    }
    return sb.toString();
  }

  static String _headAcc(EmojiAvatarRecipe cfg, _AgeGeom P, String uid) {
    final hw = P.hw, T = P.top, ey = P.ey, edx = P.edx, erx = P.erx, ery = P.ery;
    final my = (P.top + P.bot) / 2 + 4;
    final sb = StringBuffer();
    final gc = cfg.glassesColor;
    if (cfg.glasses == 'round') {
      final r = erx + 15;
      sb.write(
          '<g fill="#bee1ff" fill-opacity="0.22" stroke="$gc" stroke-width="5.5"><circle cx="${200 - edx}" cy="$ey" r="$r"/><circle cx="${200 + edx}" cy="$ey" r="$r"/></g>');
      sb.write(
          '<path d="M${200 - edx + r} ${ey - 4} Q200 ${ey - 14} ${200 + edx - r} ${ey - 4}" stroke="$gc" stroke-width="5.5" fill="none"/>');
      sb.write(
          '<path d="M${200 - edx - r} ${ey - 3} L${200 - hw - 3} ${ey - 10} M${200 + edx + r} ${ey - 3} L${200 + hw + 3} ${ey - 10}" stroke="$gc" stroke-width="5"/>');
      sb.write(
          '<path d="M${200 - edx - r * .6} ${ey - r * .55} q${r * .3} -${r * .25} ${r * .7} -${r * .15} M${200 + edx - r * .6} ${ey - r * .55} q${r * .3} -${r * .25} ${r * .7} -${r * .15}" stroke="#fff" stroke-width="4" fill="none" stroke-linecap="round" opacity=".75"/>');
    } else if (cfg.glasses == 'square') {
      final w = erx * 2 + 30;
      final h = ery * 2 + 16;
      sb.write(
          '<g fill="#bee1ff" fill-opacity="0.22" stroke="$gc" stroke-width="5.5"><rect x="${200 - edx - w / 2}" y="${ey - h / 2}" width="$w" height="$h" rx="15"/><rect x="${200 + edx - w / 2}" y="${ey - h / 2}" width="$w" height="$h" rx="15"/></g>');
      sb.write(
          '<path d="M${200 - edx + w / 2} ${ey - 6} H${200 + edx - w / 2}" stroke="$gc" stroke-width="5.5"/>');
      sb.write(
          '<path d="M${200 - edx - w / 2} ${ey - 4} L${200 - hw - 3} ${ey - 10} M${200 + edx + w / 2} ${ey - 4} L${200 + hw + 3} ${ey - 10}" stroke="$gc" stroke-width="5"/>');
      sb.write(
          '<path d="M${200 - edx - w / 2 + 12} ${ey - h / 2 + 11} l16 -2 M${200 + edx - w / 2 + 12} ${ey - h / 2 + 11} l16 -2" stroke="#fff" stroke-width="4" stroke-linecap="round" opacity=".7"/>');
    } else if (cfg.glasses == 'sunglasses') {
      final r = erx + 15;
      sb.write(
          '<g fill="#17171f" stroke="#17171f" stroke-width="5"><rect x="${200 - edx - r}" y="${ey - r + 7}" width="${2 * r}" height="${2 * r - 14}" rx="20"/><rect x="${200 + edx - r}" y="${ey - r + 7}" width="${2 * r}" height="${2 * r - 14}" rx="20"/></g>');
      sb.write(
          '<path d="M${200 - edx + r} ${ey - 4} H${200 + edx - r}" stroke="#17171f" stroke-width="5.5"/>');
      sb.write(
          '<path d="M${200 - edx - r + 12} ${ey - 8} l22 -6 M${200 + edx - r + 12} ${ey - 8} l22 -6" stroke="#fff" stroke-width="4" stroke-linecap="round" opacity=".55"/>');
    }

    final hc = cfg.hatColor;
    if (cfg.hat == 'cap') {
      sb.write(
          '<defs>${_lg('cg$uid', 100, T - 50, 300, 190, [
                (0, _light(hc, .28)),
                (1, _dark(hc, .28)),
              ])}</defs>'
          '<path d="M${200 - hw - 10} ${my - 14} C${200 - hw - 14} ${T - 20} 146 ${T - 52} 200 ${T - 52} C254 ${T - 52} ${200 + hw + 14} ${T - 20} ${200 + hw + 10} ${my - 14} C${200 + hw - 34} ${my - 44} ${200 - hw + 34} ${my - 44} ${200 - hw - 10} ${my - 14}Z" fill="url(#cg$uid)"/>'
          '<path d="M${200 + hw - 40} ${my - 38} Q${200 + hw + 52} ${my - 46} ${200 + hw + 76} ${my - 14} Q${200 + hw + 16} ${my - 22} ${200 + hw - 44} ${my - 26}Z" fill="${_dark(hc, .32)}"/>'
          '<circle cx="200" cy="${T - 52}" r="7.5" fill="${_dark(hc, .32)}"/>'
          '<path d="M${200 - hw + 30} ${T - 10} Q200 ${T - 60} ${200 + hw - 40} ${T - 12}" stroke="#fff" stroke-width="9" fill="none" opacity=".28" stroke-linecap="round"/>');
    } else if (cfg.hat == 'beanie') {
      sb.write(
          '<defs>${_lg('bg$uid', 100, T - 50, 300, 190, [
                (0, _light(hc, .28)),
                (1, _dark(hc, .28)),
              ])}</defs>'
          '<path d="M${200 - hw - 12} ${my - 14} C${200 - hw - 16} ${T - 16} 146 ${T - 58} 200 ${T - 58} C254 ${T - 58} ${200 + hw + 16} ${T - 16} ${200 + hw + 12} ${my - 14} C${200 + hw - 34} ${my - 40} ${200 - hw + 34} ${my - 40} ${200 - hw - 12} ${my - 14}Z" fill="url(#bg$uid)"/>'
          '<path d="M${200 - hw - 14} ${my - 30} Q200 ${my - 70} ${200 + hw + 14} ${my - 30} L${200 + hw + 12} ${my - 8} Q200 ${my - 48} ${200 - hw - 12} ${my - 8}Z" fill="${_dark(hc, .2)}"/>'
          '<circle cx="200" cy="${T - 62}" r="18" fill="${_light(hc, .3)}"/><ellipse cx="193" cy="${T - 69}" rx="6" ry="4" fill="#fff" opacity=".5"/>');
    } else if (cfg.hat == 'grad') {
      sb.write(
          '<path d="M200 ${T - 70} L${200 + hw + 44} ${T - 20} L200 ${T + 28} L${200 - hw - 44} ${T - 20}Z" fill="#23232b"/>'
          '<path d="M${200 - hw + 18} ${T - 8} V${T + 38} Q200 ${T + 70} ${200 + hw - 18} ${T + 38} V${T - 8} L200 ${T + 18}Z" fill="#33333c"/>'
          '<path d="M${200 - hw - 24} ${T - 20} L200 ${T - 58} L${200 + hw + 24} ${T - 20}" stroke="#fff" stroke-width="3" fill="none" opacity=".25"/>'
          '<path d="M${200 + hw + 28} ${T - 12} V${T + 44}" stroke="#f2c94c" stroke-width="5"/><circle cx="${200 + hw + 28}" cy="${T + 50}" r="8" fill="#f2c94c"/>');
    }

    if (cfg.headphones) {
      sb.write(
          '<path d="M${200 - hw - 2} ${my + 8} C${200 - hw - 8} ${T - 44} ${200 + hw + 8} ${T - 44} ${200 + hw + 2} ${my + 8}" stroke="#23232b" stroke-width="15" fill="none" stroke-linecap="round"/>'
          '<rect x="${200 - hw - 28}" y="${my - 20}" width="38" height="66" rx="18" fill="#2b2b35"/><rect x="${200 + hw - 10}" y="${my - 20}" width="38" height="66" rx="18" fill="#2b2b35"/>'
          '<rect x="${200 - hw - 20}" y="${my - 8}" width="14" height="40" rx="7" fill="#fff" opacity=".3"/><rect x="${200 + hw + 6}" y="${my - 8}" width="14" height="40" rx="7" fill="#fff" opacity=".3"/>');
    }
    if (cfg.earrings) {
      for (final q in [-1, 1]) {
        sb.write(
            '<circle cx="${200 + q * (hw + 6)}" cy="${my + 44}" r="9.5" fill="#f2c94c" stroke="#b9892f" stroke-width="2.5"/><circle cx="${200 + q * (hw + 6) - 3}" cy="${my + 41}" r="3" fill="#fff" opacity=".75"/>');
      }
    }
    if (cfg.flower) {
      for (var k = 0; k < 5; k++) {
        sb.write(
            '<circle cx="${_n(200 - hw + 30 + 10 * math.cos(k * 1.2566))}" cy="${_n(T + 46 + 10 * math.sin(k * 1.2566))}" r="9.5" fill="#ff7aa2"/>');
      }
      sb.write(
          '<circle cx="${200 - hw + 30}" cy="${T + 46}" r="6" fill="#ffd34d"/>');
    }
    return sb.toString();
  }

  static String _outfitSVG(EmojiAvatarRecipe cfg, String uid) {
    final t = cfg.outfitType;
    final c1 = cfg.outfitColor;
    final c2 = cfg.outfitColor2;
    final d1 = _dark(c1, .22);
    final l1 = _light(c1, .3);

    String neckU(double w, double depth, String stroke) =>
        '<path d="M${200 - w} 318 Q200 ${318 + depth} ${200 + w} 318 L${200 + w} 296 L${200 - w} 296Z" fill="url(#nk$uid)"/>'
        '<path d="M${200 - w} 318 Q200 ${318 + depth} ${200 + w} 318" stroke="$stroke" stroke-width="6" fill="none" stroke-linecap="round"/>';

    switch (t) {
      case 'hoodie':
        return '<path d="M118 340 C118 296 282 296 282 340 L262 348 C262 316 138 316 138 348Z" fill="$d1"/>${neckU(34, 40, d1)}<path d="M184 344 V392 M216 344 V392" stroke="#fff" stroke-width="4.5" stroke-linecap="round"/><circle cx="184" cy="394" r="5" fill="#fff"/><circle cx="216" cy="394" r="5" fill="#fff"/>';
      case 'jacket':
        final stripes = cfg.outfitStripes != null
            ? [
                for (var i = 0; i < 6; i++)
                  '<rect x="160" y="${336 + i * 14}" width="80" height="5.5" fill="${cfg.outfitStripes}"/>',
              ].join()
            : '';
        return '<path d="M164 318 Q200 362 236 318 L246 410 L154 410Z" fill="$c2"/>$stripes'
            '<path d="M164 318 L142 352 L168 410 M236 318 L258 352 L232 410" fill="$d1" opacity=".35"/>'
            '<path d="M164 318 L156 410 M236 318 L244 410" stroke="$d1" stroke-width="5"/>'
            '<path d="M164 318 Q200 362 236 318" stroke="$d1" stroke-width="5" fill="none"/>';
      case 'blazer':
        return '<path d="M164 318 L200 384 L236 318 Q200 340 164 318Z" fill="$c2"/>'
            '<path d="M164 318 L136 358 L196 410 L200 384Z" fill="${_dark(c1, .14)}"/>'
            '<path d="M236 318 L264 358 L204 410 L200 384Z" fill="${_dark(c1, .14)}"/>'
            '<path d="M164 318 L200 384 L236 318" stroke="${_dark(c2, .12)}" stroke-width="2.5" fill="none"/>'
            '<circle cx="200" cy="396" r="5" fill="${_dark(c1, .4)}"/>';
      case 'sweater':
        final ribs = [
          for (var i = 0; i < 8; i++)
            '<path d="M${90 + i * 28} 350 V410" stroke="$d1" stroke-width="3" opacity=".25"/>',
        ].join();
        return '${neckU(38, 36, l1)}<path d="M162 322 Q200 354 238 322" stroke="$l1" stroke-width="12" fill="none" stroke-linecap="round" opacity=".7"/>$ribs';
      case 'kurta':
        final btns = [
          for (var i = 0; i < 3; i++)
            '<circle cx="200" cy="${358 + i * 18}" r="4.5" fill="${_dark(c2, .2)}"/>',
        ].join();
        final motifs = [
          for (final q in [-1, 1])
            '<path d="M${200 + q * 74} 376 l7 -12 l7 12 l-7 12Z" fill="$c2" opacity=".8"/>',
        ].join();
        return '<path d="M168 318 Q200 348 232 318" stroke="$c2" stroke-width="9" fill="none" stroke-linecap="round"/>${neckU(30, 26, c2)}<path d="M200 344 V410" stroke="$c2" stroke-width="8"/>$btns$motifs';
      case 'denim':
        return '<path d="M164 318 Q200 360 236 318 L246 410 L154 410Z" fill="$c2"/>'
            '<path d="M164 318 L136 360 L168 410 M236 318 L264 360 L232 410" stroke="$d1" stroke-width="5" fill="none"/>'
            '<path d="M104 352 H146 M254 352 H296" stroke="$l1" stroke-width="3" stroke-dasharray="6 5"/>'
            '<rect x="112" y="372" width="36" height="32" rx="5" fill="none" stroke="$l1" stroke-width="3" stroke-dasharray="6 5"/>'
            '<path d="M164 318 Q200 360 236 318" stroke="$d1" stroke-width="5" fill="none"/>';
      default:
        final stripes = cfg.outfitStripes != null
            ? [
                for (var i = 0; i < 6; i++)
                  '<rect x="40" y="${346 + i * 14}" width="320" height="6" fill="${cfg.outfitStripes}" opacity=".9"/>',
              ].join() +
                neckU(36, 34, d1)
            : '';
        return neckU(36, 34, d1) + stripes;
    }
  }

  static String _bgSVG(EmojiAvatarRecipe cfg, String uid) {
    if (cfg.bgType == 'transparent') return '';
    final c1 = cfg.bgC1, c2 = cfg.bgC2, t = cfg.bgType;
    final sb = StringBuffer(
      '<defs>${_lg('bl$uid', 0, 0, 0, 400, [
            (0, _light(c1, .1)),
            (1, c2),
          ])}${_rg('bw$uid', 150, 110, 320, [
            (0, '#fff', .5),
            (.6, '#fff', .04),
            (1, '#000', .1),
          ])}${_rg('bh$uid', 200, 220, 160, [
            (0, '#000', .16),
            (1, '#000', 0),
          ])}</defs>',
    );
    sb.write(
        '<g clip-path="url(#bc$uid)"><rect width="400" height="400" fill="url(#bl$uid)"/>');
    var seed = 7;
    double rnd() {
      seed = (seed * 9301 + 49297) % 233280;
      return seed / 233280.0;
    }

    if (t == 'bokeh') {
      for (var i = 0; i < 28; i++) {
        final x = rnd() * 400, y = rnd() * 400, r = 10 + rnd() * 26;
        sb.write(
            '<circle cx="${_n(x)}" cy="${_n(y)}" r="${_n(r)}" fill="#ffd27a" opacity="${_n(.14 + rnd() * .3)}"/>');
      }
    } else if (t == 'sparkle') {
      for (var i = 0; i < 16; i++) {
        final x = 24 + rnd() * 352, y = 24 + rnd() * 300, k = 6 + rnd() * 9;
        sb.write(
            '<path d="M${_n(x)} ${_n(y - k)} L${_n(x + k * .28)} ${_n(y - k * .28)} L${_n(x + k)} ${_n(y)} L${_n(x + k * .28)} ${_n(y + k * .28)} L${_n(x)} ${_n(y + k)} L${_n(x - k * .28)} ${_n(y + k * .28)} L${_n(x - k)} ${_n(y)} L${_n(x - k * .28)} ${_n(y - k * .28)}Z" fill="#fff" opacity=".85"/>');
      }
    } else if (t == 'rays') {
      for (var i = 0; i < 12; i++) {
        final a = i * 30 * math.pi / 180;
        final b = (i * 30 + 13) * math.pi / 180;
        sb.write(
            '<path d="M200 210 L${_n(200 + 420 * math.cos(a))} ${_n(210 + 420 * math.sin(a))} L${_n(200 + 420 * math.cos(b))} ${_n(210 + 420 * math.sin(b))}Z" fill="#fff" opacity=".2"/>');
      }
    }
    sb.write(
        '<rect width="400" height="400" fill="url(#bw$uid)"/><ellipse cx="206" cy="226" rx="160" ry="160" fill="url(#bh$uid)"/>');
    return sb.toString();
  }

  /// Renders the exact 400x400 SVG matching Emoji_Avatars_Bezier_Pack/avatar_engine.js.
  static String renderSvg(
    EmojiAvatarRecipe cfg, {
    String uid = 'a',
    int size = 400,
    bool includeExtras = true,
  }) {
    final P = _ageMap[cfg.age] ?? _ageMap['t']!;
    final g = cfg.gender;
    final skin = cfg.skin;
    final hairCol = cfg.hairColor;
    final ex = expressions[cfg.expression] ?? expressions['smile']!;
    final isCover =
        cfg.hairStyle == 'hijab' || cfg.hairStyle == 'turban' || cfg.hairStyle == 'bald';
    final browCol = isCover ? '#3a2418' : _dark(hairCol, .22);
    final my = (P.top + P.bot) / 2 + 4;
    final ey = P.ey, edx = P.edx, erx = P.erx, ery = P.ery;
    final iris = cfg.eyeColor;
    final lash = cfg.lashes ?? (g == 'f');
    final fPath = _facePath(P, g);
    final hair = _hairShapes(cfg.hairStyle, hairCol, P, uid);
    final bgOn = cfg.bgType != 'transparent';

    final sb = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" viewBox="0 0 400 400">',
    );
    sb.write(
      '<defs><clipPath id="bc$uid"><rect width="400" height="400" rx="56"/></clipPath>'
      '${_lg('hg$uid', 100, 20, 300, 280, [
            (0, _light(hairCol, .3)),
            (.45, hairCol),
            (1, _dark(hairCol, .3)),
          ])}'
      '${_lg('nk$uid', 176, 0, 224, 0, [
            (0, _dark(skin, .26)),
            (.5, _dark(skin, .05)),
            (1, _dark(skin, .28)),
          ])}'
      '${_rg('fg$uid', 166, 128, 200, [
            (0, _light(skin, .26)),
            (.5, skin),
            (1, _dark(skin, .2)),
          ])}'
      '${_rgb('bl${uid}x', [(0, '#ff5d7a', .55), (1, '#ff5d7a', 0)])}'
      '${_rg('fh$uid', 172, 120, 64, [
            (0, '#fff', .42),
            (1, '#fff', 0),
          ])}'
      '${_lg('js$uid', 0, P.bot - 80, 0, P.bot + 4, [
            (0, _dark(skin, .4), 0),
            (1, _dark(skin, .4), .3),
          ])}'
      '${_rg('ts$uid', 200, 330, 90, [
            (0, '#000', .4),
            (1, '#000', 0),
          ])}'
      '${_lg('tg$uid', 40, 0, 360, 0, [
            (0, '#000', .3),
            (.3, '#000', 0),
            (.68, '#fff', .13),
            (1, '#000', .32),
          ])}'
      '<clipPath id="fc$uid"><path d="$fPath"/></clipPath>'
      '<clipPath id="tq$uid"><path d="${_torsoPath(g, P.torso)}"/></clipPath></defs>',
    );

    if (bgOn) sb.write(_bgSVG(cfg, uid));
    sb.write('<g transform="translate(200 300) scale(.9) translate(-200 -300)">');
    sb.write('<g>${hair.back}</g>');
    sb.write(
        '<rect x="174" y="${P.bot - 26}" width="52" height="96" rx="22" fill="url(#nk$uid)"/>');
    sb.write(
        '<path d="${_torsoPath(g, P.torso)}" fill="${cfg.outfitColor}"/><g clip-path="url(#tq$uid)">${_outfitSVG(cfg, uid)}<rect x="0" y="290" width="400" height="120" fill="url(#tg$uid)"/><ellipse cx="200" cy="318" rx="86" ry="36" fill="url(#ts$uid)"/><path d="M70 352 Q130 322 196 326" stroke="#fff" stroke-width="6" fill="none" opacity=".16" stroke-linecap="round"/></g>');
    if (cfg.necklace) {
      sb.write(
          '<path d="M166 326 Q200 372 234 326" stroke="#f2c94c" stroke-width="4" fill="none"/><circle cx="200" cy="358" r="8" fill="#e0405a"/><circle cx="197" cy="355" r="2.5" fill="#fff" opacity=".8"/>');
    }
    if (cfg.scarf != null) {
      sb.write(
          '<path d="M150 322 Q200 366 250 322 L260 352 Q200 392 140 352Z" fill="${cfg.scarf}"/><path d="M228 360 L248 420 L214 424 L206 368Z" fill="${_dark(cfg.scarf!, .15)}"/>');
    }
    sb.write(
        '<ellipse cx="200" cy="${P.bot + 6}" rx="22" ry="9" fill="${_dark(skin, .5)}" opacity=".38"/>');
    for (final q in [-1, 1]) {
      sb.write(
          '<ellipse cx="${200 + q * (P.hw - 1)}" cy="${my + 8}" rx="14" ry="20" fill="$skin"/><ellipse cx="${200 + q * (P.hw + 1)}" cy="${my + 9}" rx="7" ry="11" fill="${_dark(skin, .2)}" opacity=".7"/>');
    }
    sb.write('<path d="$fPath" fill="url(#fg$uid)"/>');
    sb.write('<g clip-path="url(#fc$uid)">');
    if (hair.shadow.isNotEmpty) {
      sb.write(
          '<path d="${hair.shadow}" fill="${_dark(skin, .5)}" opacity=".22" transform="translate(0 9)"/>');
    }
    sb.write(
        '<rect x="60" y="${P.bot - 80}" width="280" height="90" fill="url(#js$uid)"/>');
    sb.write(
        '<path d="M${200 + P.hw - 8} ${my - 70} C${200 + P.hw + 6} ${my - 20} ${200 + P.hw - 6} ${my + 50} ${200 + P.hw - 44} ${P.bot}" stroke="${_light(skin, .6)}" stroke-width="7" fill="none" opacity=".26"/>');
    sb.write(
        '<ellipse cx="172" cy="${P.top + 52}" rx="60" ry="26" fill="url(#fh$uid)"/>');
    if (cfg.blush) {
      final bk = ex.blush;
      for (final q in [-1, 1]) {
        sb.write(
            '<ellipse cx="${200 + q * (edx + 32)}" cy="${ey + 36}" rx="${_n(30 * bk)}" ry="${_n(19 * bk)}" fill="url(#bl${uid}x)"/>');
      }
    }
    sb.write('</g>');
    if (cfg.freckles) {
      var seed = 11;
      double rnd() {
        seed = (seed * 9301 + 49297) % 233280;
        return seed / 233280.0;
      }

      for (final q in [-1, 1]) {
        for (var i = 0; i < 9; i++) {
          sb.write(
              '<circle cx="${_n(200 + q * (edx + 24) + (rnd() - .5) * 34)}" cy="${_n(ey + 32 + (rnd() - .4) * 22)}" r="${_n(1.5 + rnd() * 1.2)}" fill="${_dark(skin, .42)}" opacity=".6"/>');
        }
      }
    }
    sb.write(_eyeSVG(ex.eyes, 'L', 200 - edx, ey, erx, ery, iris, cfg.eyeStyle,
        lash, skin, uid));
    sb.write(_eyeSVG(ex.eyes, 'R', 200 + edx, ey, erx, ery, iris, cfg.eyeStyle,
        lash, skin, uid));
    final by = ey - ery - P.browGap + ex.brow[0];
    final tilt = ex.brow[1];
    final rdy = ex.brow[2];
    sb.write(_browSVG(200 - edx, by, -1, tilt, cfg.brow, browCol));
    sb.write(_browSVG(200 + edx, by + rdy, 1, tilt, cfg.brow, browCol));
    final ny = ey + 34;
    sb.write(
        '<path d="M194 $ny Q190 ${ny + 9} 200 ${ny + 10} Q210 ${ny + 9} 206 $ny" stroke="${_dark(skin, .3)}" stroke-width="3.4" fill="none" stroke-linecap="round" opacity=".8"/><ellipse cx="197" cy="${ny - 9}" rx="5.5" ry="3.2" fill="#fff" opacity=".4"/>');

    final fh = cfg.facialHair;
    final hf = 'url(#hg$uid)';
    if (fh == 'stubble') {
      sb.write(
          '<path d="M${200 - P.hw + 8} ${my + 14} C${200 - P.hw + 6} ${my + 70} 160 ${P.bot + 4} 200 ${P.bot + 4} C240 ${P.bot + 4} ${200 + P.hw - 6} ${my + 70} ${200 + P.hw - 8} ${my + 14} C${200 + P.hw - 24} ${my + 52} 236 ${P.my - 14} 200 ${P.my - 14} C164 ${P.my - 14} ${200 - P.hw + 24} ${my + 52} ${200 - P.hw + 8} ${my + 14}Z" fill="$hairCol" opacity=".26"/>');
    } else if (fh == 'beard') {
      sb.write(
          '<path d="M${200 - P.hw + 8} ${my + 40} C${200 - P.hw + 4} ${my + 92} 158 ${P.bot + 20} 200 ${P.bot + 20} C242 ${P.bot + 20} ${200 + P.hw - 4} ${my + 92} ${200 + P.hw - 8} ${my + 40} C${200 + P.hw - 22} ${my + 60} 232 ${P.my - 12} 200 ${P.my - 12} C168 ${P.my - 12} ${200 - P.hw + 22} ${my + 60} ${200 - P.hw + 8} ${my + 40}Z" fill="$hf"/>');
    }
    sb.write(_mouthSVG(ex.mouth, P.my, uid, '#a63a48'));
    if (fh == 'mustache' || fh == 'beard') {
      sb.write(
          '<path d="M168 ${P.my - 12} Q184 ${P.my - 28} 200 ${P.my - 13} Q216 ${P.my - 28} 232 ${P.my - 12} Q216 ${P.my - 5} 200 ${P.my - 9} Q184 ${P.my - 5} 168 ${P.my - 12}Z" fill="$hf"/>');
    }
    sb.write(
        '<g>${hair.front}</g>${_headAcc(cfg, P, uid)}<g>${hair.over}</g>');
    if (includeExtras) sb.write(_extrasSVG(ex.extras));
    sb.write('</g>');
    if (bgOn) sb.write('</g>');
    sb.write('</svg>');
    return sb.toString();
  }
}
