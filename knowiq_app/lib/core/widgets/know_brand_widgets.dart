import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/brand_tokens.dart';
import '../theme/app_theme.dart';
import 'emoji_avatar_engine.dart';

enum KnowLogoVariant { full, compact, iconOnly, monochromeLight, monochromeDark }

/// Custom KnowIQ? Logo & App Icon combining a question mark + subtle neural orbit.
class KnowLogo extends StatelessWidget {
  final double size;
  final KnowLogoVariant variant;

  const KnowLogo({
    super.key,
    this.size = 36,
    this.variant = KnowLogoVariant.full,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final logoBox = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        BrandTokens.primaryLogoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => CustomPaint(
          size: Size.square(size),
          painter: _KnowLogoPainter(
            primary: c.primary,
            lime: c.secondary,
            variant: variant,
          ),
        ),
      ),
    );
    final icon = variant == KnowLogoVariant.monochromeLight
        ? Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: logoBox,
          )
        : logoBox;

    if (variant == KnowLogoVariant.iconOnly) return icon;

    final compact = variant == KnowLogoVariant.compact;
    final ink = variant == KnowLogoVariant.monochromeLight
        ? Colors.white
        : variant == KnowLogoVariant.monochromeDark
            ? const Color(0xFF171725)
            : c.textPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        SizedBox(width: compact ? 8 : 10),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: compact ? 18 : 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: ink,
            ),
            children: [
              const TextSpan(text: 'Know'),
              TextSpan(
                text: 'IQ',
                style: TextStyle(
                  color: variant == KnowLogoVariant.monochromeLight ||
                          variant == KnowLogoVariant.monochromeDark
                      ? ink
                      : c.primary,
                ),
              ),
              TextSpan(
                text: '?',
                style: TextStyle(
                  color: variant == KnowLogoVariant.monochromeLight ||
                          variant == KnowLogoVariant.monochromeDark
                      ? ink
                      : c.coral,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KnowLogoPainter extends CustomPainter {
  final Color primary;
  final Color lime;
  final KnowLogoVariant variant;

  _KnowLogoPainter({
    required this.primary,
    required this.lime,
    required this.variant,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);

    final isMonoLight = variant == KnowLogoVariant.monochromeLight;
    final isMonoDark = variant == KnowLogoVariant.monochromeDark;

    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(2, 2, 60, 60),
      const Radius.circular(18),
    );
    if (isMonoLight) {
      canvas.drawRRect(rect, Paint()..color = Colors.white);
    } else if (isMonoDark) {
      canvas.drawRRect(rect, Paint()..color = const Color(0xFF171725));
    } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primary, const Color(0xFF4A32B8)],
          ).createShader(const Rect.fromLTWH(0, 0, 64, 64)),
      );
    }

    final fg = isMonoLight ? const Color(0xFF171725) : Colors.white;
    final dot = (isMonoLight || isMonoDark) ? fg : lime;

    // Subtle neural orbit arc
    canvas.drawCircle(
      const Offset(32, 29),
      19,
      Paint()
        ..color = fg.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Question mark stem & curve
    final qPath = Path()
      ..moveTo(23.5, 23.5)
      ..cubicTo(23.5, 18.6, 27.4, 15, 32.3, 15)
      ..cubicTo(37.2, 15, 41, 18.4, 41, 23)
      ..cubicTo(41, 26.8, 38.4, 28.9, 35.4, 30.7)
      ..cubicTo(33.4, 31.9, 32.2, 33.2, 32.2, 35.8)
      ..lineTo(32.2, 37.2);
    canvas.drawPath(
      qPath,
      Paint()
        ..color = fg
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(32.2, 46.2), 3.8, Paint()..color = dot);
    canvas.drawCircle(const Offset(46, 18), 2.5, Paint()..color = dot);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KnowLogoPainter oldDelegate) =>
      oldDelegate.variant != variant || oldDelegate.primary != primary;
}

/// High-craft color-graded portrait frame specification (KnowIQ? signature arc).
class KnowAvatarFrameSpec {
  final String name;
  final String tag;
  final List<Color> colors;
  final Color badgeInk;

  const KnowAvatarFrameSpec({
    required this.name,
    required this.tag,
    required this.colors,
    this.badgeInk = Colors.white,
  });
}

class KnowAvatarPreset {
  final String id;
  final String name;
  final String role;
  final KnowAvatarConfig config;

  const KnowAvatarPreset({
    required this.id,
    required this.name,
    required this.role,
    required this.config,
  });
}

/// Customizable personal identity state supporting 3D-style Cartoon Avatars,
/// 28+28 Female/Male Studio Presets, and Photo Profiles.
class KnowAvatarConfig {
  final bool usePhoto;
  final int bgIndex;
  final int skinIndex;
  final int hairIndex;
  final int hairStyle; // 0..7 rich studio hairstyles
  final int outfitIndex;
  final int outfitStyle; // 0: Hoodie, 1: Crewneck, 2: Blazer, 3: Turtleneck, 4: Varsity, 5: Denim
  final bool glasses;
  final int glassesStyle; // 0: None, 1: Round, 2: Wayfarer, 3: Cat-Eye, 4: Shades
  final int eyeColor; // 0..5 iris colors
  final int beardStyle; // 0: None, 1: Stubble, 2: Goatee, 3: Mustache, 4: Trim Beard, 5: Executive
  final int hatStyle; // 0: None, 1: Beanie, 2: Snapback, 3: Headphones, 4: Headband
  final int earringStyle; // 0: None, 1: Gold Studs, 2: Silver Hoops, 3: Gem Drops
  final int photoTintIndex;
  final String genderStyle; // 'female' or 'male'
  final int expression; // 0: Warm Smile, 1: Cheerful Grin, 2: Playful Wink, 3: Confident Smirk, 4: Calm Scholar
  final String presetId;
  final EmojiAvatarRecipe? emojiRecipe;

  const KnowAvatarConfig({
    this.usePhoto = false,
    this.bgIndex = 0,
    this.skinIndex = 1,
    this.hairIndex = 0,
    this.hairStyle = 0,
    this.outfitIndex = 0,
    this.outfitStyle = 0,
    this.glasses = true,
    this.glassesStyle = 1,
    this.eyeColor = 0,
    this.beardStyle = 0,
    this.hatStyle = 0,
    this.earringStyle = 0,
    this.photoTintIndex = 0,
    this.genderStyle = 'female',
    this.expression = 0,
    this.presetId = '',
    this.emojiRecipe,
  });

  /// 10 chapter-themed color-graded arc frames unlocked through progression.
  static const List<KnowAvatarFrameSpec> frameSpecs = [
    KnowAvatarFrameSpec(
      name: 'Emerald Canopy',
      tag: 'CH.1 · #THINK SHARP',
      colors: [Color(0xFF059669), Color(0xFF10B981), Color(0xFFCEF818)],
      badgeInk: Color(0xFF062E22),
    ),
    KnowAvatarFrameSpec(
      name: 'Sphinx Amber',
      tag: 'CH.2 · #ANCIENT',
      colors: [Color(0xFFD97706), Color(0xFFF59E0B), Color(0xFFFDE047)],
      badgeInk: Color(0xFF331802),
    ),
    KnowAvatarFrameSpec(
      name: 'Scholar Cobalt',
      tag: 'CH.3 · #SCHOLAR',
      colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6), Color(0xFF93C5FD)],
      badgeInk: Color(0xFF061E45),
    ),
    KnowAvatarFrameSpec(
      name: 'Quad Amethyst',
      tag: 'CH.4 · #HONORS',
      colors: [Color(0xFF5C11ED), Color(0xFF9333EA), Color(0xFFF472B6)],
    ),
    KnowAvatarFrameSpec(
      name: 'Pulse Teal',
      tag: 'CH.5 · #CLINICAL',
      colors: [Color(0xFF0F766E), Color(0xFF14B8A6), Color(0xFF99F6E4)],
      badgeInk: Color(0xFF042F2E),
    ),
    KnowAvatarFrameSpec(
      name: 'Studio Sunset',
      tag: 'CH.6 · #DESIGN',
      colors: [Color(0xFFE11D48), Color(0xFFF43F5E), Color(0xFFFDA4AF)],
    ),
    KnowAvatarFrameSpec(
      name: 'Cyber Neon',
      tag: 'CH.7 · #MATRIX',
      colors: [Color(0xFF1D4ED8), Color(0xFF06B6D4), Color(0xFF67E8F9)],
      badgeInk: Color(0xFF05203C),
    ),
    KnowAvatarFrameSpec(
      name: 'Abyssal Tide',
      tag: 'CH.8 · #OCEAN',
      colors: [Color(0xFF0369A1), Color(0xFF0EA5E9), Color(0xFF7DD3FC)],
      badgeInk: Color(0xFF082F49),
    ),
    KnowAvatarFrameSpec(
      name: 'Alpine Frost',
      tag: 'CH.9 · #SUMMIT',
      colors: [Color(0xFF475569), Color(0xFF94A3B8), Color(0xFFE2E8F0)],
      badgeInk: Color(0xFF0F172A),
    ),
    KnowAvatarFrameSpec(
      name: 'Cosmic Aura',
      tag: 'CH.10 · #GENIUS',
      colors: [Color(0xFF311068), Color(0xFFC026D3), Color(0xFFFB7185)],
    ),
  ];

  static const bgPalette = [
    Color(0xFFEDE9FE),
    Color(0xFFD1FAE5),
    Color(0xFFFFE4E6),
    Color(0xFFFEF3C7),
    Color(0xFFDBEAFE),
    Color(0xFFF3E8FF),
    Color(0xFFCFFAFE),
    Color(0xFF1E1B4B),
  ];
  static const skinPalette = [
    Color(0xFFFFE0CC),
    Color(0xFFF6C7A3),
    Color(0xFFE0A377),
    Color(0xFFC68652),
    Color(0xFF9F643A),
    Color(0xFF7B4928),
    Color(0xFF5A341C),
    Color(0xFFF8D8D8),
  ];
  static const hairPalette = [
    Color(0xFF1E1B3A),
    Color(0xFF532E1C),
    Color(0xFF8E4D29),
    Color(0xFFD99B3D),
    Color(0xFFA63429),
    Color(0xFF8E95A8),
    Color(0xFF6D28D9),
    Color(0xFF0F766E),
  ];
  static const outfitPalette = [
    Color(0xFF5C11ED),
    Color(0xFF059669),
    Color(0xFFE11D48),
    Color(0xFF2563EB),
    Color(0xFF1F243D),
    Color(0xFFD97706),
    Color(0xFF0891B2),
    Color(0xFF9333EA),
  ];
  static const eyePalette = [
    Color(0xFF2B1C19),
    Color(0xFF6E4726),
    Color(0xFF1D4ED8),
    Color(0xFF047857),
    Color(0xFF6D28D9),
    Color(0xFF334155),
  ];

  static final List<KnowAvatarPreset> femalePresets = List.generate(28, (i) {
    const names = [
      ('Maya', 'Tech Lead'), ('Aria', 'Scholar'), ('Zoya', 'Cyber Ace'), ('Chloe', 'Artist'),
      ('Diya', 'Thinker'), ('Sora', 'Starlight'), ('Elena', 'Strategist'), ('Noor', 'Architect'),
      ('Hana', 'Musician'), ('Kavya', 'Scientist'), ('Lina', 'Explorer'), ('Freya', 'Polymath'),
      ('Mira', 'Creator'), ('Sana', 'Analyst'), ('Tara', 'Visionary'), ('Yuna', 'Prodigy'),
      ('Riya', 'Founder'), ('Clara', 'Editor'), ('Nadia', 'Mentor'), ('Aanya', 'Innovator'),
      ('Eva', 'Puzzle Pro'), ('Zara', 'Designer'), ('Kira', 'Pilot'), ('Leila', 'Linguist'),
      ('Meera', 'Financier'), ('Ruby', 'Champion'), ('Neha', 'Coder'), ('Sofia', 'Director'),
    ];
    final (n, r) = names[i];
    return KnowAvatarPreset(
      id: 'fem_$i',
      name: n,
      role: r,
      config: KnowAvatarConfig(
        genderStyle: 'female',
        bgIndex: i % 8,
        skinIndex: (i * 3) % 7,
        hairIndex: (i * 5) % 8,
        hairStyle: i % 8,
        outfitIndex: (i * 2 + 1) % 8,
        outfitStyle: i % 6,
        glasses: i % 3 == 0,
        glassesStyle: i % 3 == 0 ? ((i % 4) + 1) : 0,
        eyeColor: i % 6,
        beardStyle: 0,
        hatStyle: (i % 5 == 4) ? ((i % 4) + 1) : 0,
        earringStyle: (i % 4),
        photoTintIndex: i % 5,
        expression: i % 5,
        presetId: 'fem_$i',
      ),
    );
  });

  static final List<KnowAvatarPreset> malePresets = List.generate(28, (i) {
    const names = [
      ('Aarav', 'Founder'), ('Liam', 'Strategist'), ('Kenji', 'Hacker'), ('Mateo', 'Creator'),
      ('Omar', 'Architect'), ('Noah', 'Professor'), ('Rohan', 'Athlete'), ('Theo', 'Designer'),
      ('Kai', 'Voyager'), ('Dev', 'Analyst'), ('Julian', 'Musician'), ('Tariq', 'Scholar'),
      ('Arjun', 'Engineer'), ('Lucas', 'Scientist'), ('Ethan', 'Champion'), ('Vikram', 'Mentor'),
      ('Leo', 'Innovator'), ('Soren', 'Polymath'), ('Kabir', 'Filmmaker'), ('Marco', 'Chef'),
      ('Caleb', 'Researcher'), ('Zayn', 'Gamer'), ('Hugo', 'Thinker'), ('Nikhil', 'Builder'),
      ('Axel', 'Director'), ('Rishi', 'Tactician'), ('Owen', 'Navigator'), ('Dante', 'Visionary'),
    ];
    final (n, r) = names[i];
    return KnowAvatarPreset(
      id: 'male_$i',
      name: n,
      role: r,
      config: KnowAvatarConfig(
        genderStyle: 'male',
        bgIndex: (i + 2) % 8,
        skinIndex: (i * 2 + 1) % 7,
        hairIndex: (i * 3) % 8,
        hairStyle: i % 8,
        outfitIndex: (i * 3 + 2) % 8,
        outfitStyle: (i + 1) % 6,
        glasses: i % 2 == 0,
        glassesStyle: i % 2 == 0 ? ((i % 4) + 1) : 0,
        eyeColor: (i + 1) % 6,
        beardStyle: i % 6,
        hatStyle: (i % 6 == 5) ? ((i % 4) + 1) : 0,
        earringStyle: (i % 7 == 0) ? 1 : 0,
        photoTintIndex: (i + 1) % 5,
        expression: i % 5,
        presetId: 'male_$i',
      ),
    );
  });

  KnowAvatarConfig copyWith({
    bool? usePhoto,
    int? bgIndex,
    int? skinIndex,
    int? hairIndex,
    int? hairStyle,
    int? outfitIndex,
    int? outfitStyle,
    bool? glasses,
    int? glassesStyle,
    int? eyeColor,
    int? beardStyle,
    int? hatStyle,
    int? earringStyle,
    int? photoTintIndex,
    String? genderStyle,
    int? expression,
    String? presetId,
    EmojiAvatarRecipe? emojiRecipe,
    bool clearEmojiRecipe = false,
  }) {
    return KnowAvatarConfig(
      usePhoto: usePhoto ?? this.usePhoto,
      bgIndex: bgIndex ?? this.bgIndex,
      skinIndex: skinIndex ?? this.skinIndex,
      hairIndex: hairIndex ?? this.hairIndex,
      hairStyle: hairStyle ?? this.hairStyle,
      outfitIndex: outfitIndex ?? this.outfitIndex,
      outfitStyle: outfitStyle ?? this.outfitStyle,
      glasses: glasses ?? this.glasses,
      glassesStyle: glassesStyle ?? this.glassesStyle,
      eyeColor: eyeColor ?? this.eyeColor,
      beardStyle: beardStyle ?? this.beardStyle,
      hatStyle: hatStyle ?? this.hatStyle,
      earringStyle: earringStyle ?? this.earringStyle,
      photoTintIndex: photoTintIndex ?? this.photoTintIndex,
      genderStyle: genderStyle ?? this.genderStyle,
      expression: expression ?? this.expression,
      presetId: presetId ?? this.presetId,
      emojiRecipe: clearEmojiRecipe ? null : (emojiRecipe ?? this.emojiRecipe),
    );
  }

  Map<String, dynamic> toJson() => {
        'usePhoto': usePhoto,
        'bgIndex': bgIndex,
        'skinIndex': skinIndex,
        'hairIndex': hairIndex,
        'hairStyle': hairStyle,
        'outfitIndex': outfitIndex,
        'outfitStyle': outfitStyle,
        'glasses': glasses,
        'glassesStyle': glassesStyle,
        'eyeColor': eyeColor,
        'beardStyle': beardStyle,
        'hatStyle': hatStyle,
        'earringStyle': earringStyle,
        'photoTintIndex': photoTintIndex,
        'genderStyle': genderStyle,
        'expression': expression,
        'presetId': presetId,
        if (emojiRecipe != null) 'emojiRecipe': emojiRecipe!.toJson(),
      };

  factory KnowAvatarConfig.fromJson(Map<String, dynamic> json) =>
      KnowAvatarConfig(
        usePhoto: json['usePhoto'] as bool? ?? false,
        bgIndex: (json['bgIndex'] as num?)?.toInt() ?? 0,
        skinIndex: (json['skinIndex'] as num?)?.toInt() ?? 1,
        hairIndex: (json['hairIndex'] as num?)?.toInt() ?? 0,
        hairStyle: (json['hairStyle'] as num?)?.toInt() ?? 0,
        outfitIndex: (json['outfitIndex'] as num?)?.toInt() ?? 0,
        outfitStyle: (json['outfitStyle'] as num?)?.toInt() ?? 0,
        glasses: json['glasses'] as bool? ?? true,
        glassesStyle: (json['glassesStyle'] as num?)?.toInt() ??
            ((json['glasses'] as bool? ?? true) ? 1 : 0),
        eyeColor: (json['eyeColor'] as num?)?.toInt() ?? 0,
        beardStyle: (json['beardStyle'] as num?)?.toInt() ?? 0,
        hatStyle: (json['hatStyle'] as num?)?.toInt() ?? 0,
        earringStyle: (json['earringStyle'] as num?)?.toInt() ?? 0,
        photoTintIndex: (json['photoTintIndex'] as num?)?.toInt() ?? 0,
        genderStyle: json['genderStyle'] as String? ?? 'female',
        expression: (json['expression'] as num?)?.toInt() ?? 0,
        presetId: json['presetId'] as String? ?? '',
        emojiRecipe: json['emojiRecipe'] is Map<String, dynamic>
            ? EmojiAvatarRecipe.fromJson(
                json['emojiRecipe'] as Map<String, dynamic>)
            : null,
      );
}

/// Renders either the user's custom Cartoon Avatar or their Portrait Photo identity,
/// wrapped inside any of the 5 color-graded KnowIQ? crescent frames.
class KnowAvatar extends StatelessWidget {
  final KnowAvatarConfig config;
  final String displayName;
  final double size;
  final String photoBase64;
  final VoidCallback? onTap;
  final bool showCameraBadge;

  const KnowAvatar({
    super.key,
    required this.config,
    required this.displayName,
    this.size = 44,
    this.photoBase64 = '',
    this.onTap,
    this.showCameraBadge = false,
  });

  static final Map<String, Uint8List> _photoBytesCache = {};

  static Uint8List _decodePhotoBytes(String encoded) {
    final cached = _photoBytesCache[encoded];
    if (cached != null) return cached;
    final decoded = base64Decode(encoded);
    if (_photoBytesCache.length >= 8) {
      _photoBytesCache.remove(_photoBytesCache.keys.first);
    }
    _photoBytesCache[encoded] = decoded;
    return decoded;
  }

  String get _initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'KQ';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final frameSpec = KnowAvatarConfig.frameSpecs[
        config.photoTintIndex % KnowAvatarConfig.frameSpecs.length];
    final innerSize = size * 0.86;

    Widget portrait;
    if (config.usePhoto) {
      final initialsBadge = Container(
        width: innerSize,
        height: innerSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [frameSpec.colors.first, frameSpec.colors[1]],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: innerSize * 0.38,
          ),
        ),
      );

      portrait = initialsBadge;
      if (photoBase64.isNotEmpty) {
        try {
          portrait = ClipOval(
            child: Image.memory(
              _decodePhotoBytes(photoBase64),
              width: innerSize,
              height: innerSize,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => initialsBadge,
            ),
          );
        } catch (_) {
          portrait = initialsBadge;
        }
      }
    } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: CustomPaint(
            painter: _AvatarPainter(config: config),
          ),
        ),
      );
    }

    final child = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _KnowArcFramePainter(
              spec: frameSpec,
              showTag: size >= 78,
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: innerSize,
              height: innerSize,
              child: portrait,
            ),
          ),
          if (showCameraBadge || (config.usePhoto && size >= 44))
            Positioned(
              bottom: size * 0.08,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(size * 0.06),
                decoration: BoxDecoration(
                  color: c.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: frameSpec.colors.first, width: 1.5),
                ),
                child: Icon(
                  Icons.photo_camera_rounded,
                  size: size * 0.2,
                  color: c.primary,
                ),
              ),
            ),
        ],
      ),
    );

    final wrapped = Semantics(
      image: true,
      label: 'Profile avatar for $displayName',
      child: child,
    );
    if (onTap == null) return wrapped;
    return GestureDetector(onTap: onTap, child: wrapped);
  }
}

class _KnowArcFramePainter extends CustomPainter {
  final KnowAvatarFrameSpec spec;
  final bool showTag;
  const _KnowArcFramePainter({required this.spec, required this.showTag});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.48;
    final rect = Rect.fromCircle(center: center, radius: outerR);

    // Subtle full perimeter bevel ring
    canvas.drawCircle(
      center,
      outerR,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            spec.colors[0].withValues(alpha: 0.45),
            spec.colors[1].withValues(alpha: 0.65),
            spec.colors[2].withValues(alpha: 0.45),
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.055,
    );

    // Signature color-graded lower crescent arc (tapered arc sweep shifted gently left of camera icon)
    final arcRect = Rect.fromCircle(center: center, radius: outerR * 0.96);
    const startAngle = 0.28 * math.pi;
    const sweepAngle = 0.56 * math.pi;
    canvas.drawArc(
      arcRect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..shader = LinearGradient(
          colors: spec.colors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(arcRect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.width * 0.11,
    );

    if (showTag) {
      final tp = TextPainter(
        text: TextSpan(
          text: spec.tag,
          style: TextStyle(
            fontSize: size.width * 0.064,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
            color: spec.badgeInk,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(center.dx - tp.width / 2 - size.width * 0.05, size.height * 0.905 - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KnowArcFramePainter old) =>
      old.spec != spec || old.showTag != showTag;
}

class _AvatarPainter extends CustomPainter {
  final KnowAvatarConfig config;
  _AvatarPainter({required this.config});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);

    final bg = KnowAvatarConfig
        .bgPalette[config.bgIndex % KnowAvatarConfig.bgPalette.length];
    final skin = KnowAvatarConfig
        .skinPalette[config.skinIndex % KnowAvatarConfig.skinPalette.length];
    final skinDeep = Color.lerp(skin, const Color(0xFF4A2010), 0.16)!;
    final hair = KnowAvatarConfig
        .hairPalette[config.hairIndex % KnowAvatarConfig.hairPalette.length];
    final hairShade = Color.lerp(hair, Colors.black, 0.28)!;
    final hairHighlight = Color.lerp(hair, Colors.white, 0.32)!;
    final outfit = KnowAvatarConfig
        .outfitPalette[config.outfitIndex % KnowAvatarConfig.outfitPalette.length];
    final outfitDark = Color.lerp(outfit, Colors.black, 0.25)!;
    final eyeIris = KnowAvatarConfig
        .eyePalette[config.eyeColor % KnowAvatarConfig.eyePalette.length];

    final isFemale = config.genderStyle != 'male';
    final hs = config.hairStyle % 8;
    const ink = Color(0xFF171725);

    // 1. Multi-stop 3D radial studio backdrop + subtle halo
    canvas.drawCircle(
      const Offset(32, 32),
      32,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(24, 18),
          40,
          [Color.lerp(bg, Colors.white, 0.45)!, bg, Color.lerp(bg, outfit, 0.14)!],
          const [0.0, 0.65, 1.0],
        ),
    );
    canvas.drawCircle(
      const Offset(32, 30),
      23,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 2. Back hair depth layer
    final hairShadePaint = Paint()..color = hairShade;
    final hairPaint = Paint()..color = hair;
    if (isFemale) {
      if (hs == 0 || hs == 6) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(12, 17, 40, 34), const Radius.circular(18)),
          hairShadePaint,
        );
      } else if (hs == 1) {
        canvas.drawOval(const Rect.fromLTWH(37, 7, 17, 25), hairShadePaint);
      } else if (hs == 2 || hs == 7) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(14, 15, 36, 27), const Radius.circular(16)),
          hairShadePaint,
        );
      } else if (hs == 3) {
        canvas.drawCircle(const Offset(16, 15), 8.2, hairShadePaint);
        canvas.drawCircle(const Offset(48, 15), 8.2, hairShadePaint);
      } else if (hs == 4 || hs == 5) {
        canvas.drawCircle(const Offset(32, 23), 20.5, hairShadePaint);
      }
    } else if (hs == 7) {
      canvas.drawCircle(const Offset(32, 10), 6.2, hairShadePaint);
    }

    // 3. Neck + cast shadow + Styled Outfits (0..5)
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(26.5, 39, 11, 12), const Radius.circular(4.5)),
      Paint()..color = skinDeep,
    );
    canvas.drawOval(const Rect.fromLTWH(26.5, 41, 11, 4.5), Paint()..color = Colors.black.withValues(alpha: 0.14));

    final shoulderPath = Path()
      ..moveTo(8, 64)
      ..quadraticBezierTo(13, 44, 32, 44)
      ..quadraticBezierTo(51, 44, 56, 64)
      ..close();
    canvas.drawPath(
      shoulderPath,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(16, 44),
          const Offset(48, 64),
          [Color.lerp(outfit, Colors.white, 0.14)!, outfit, outfitDark],
          const [0.0, 0.55, 1.0],
        ),
    );
    final os = config.outfitStyle % 6;
    if (os == 0) {
      // Hoodie collar + drawstrings
      canvas.drawArc(const Rect.fromLTWH(22, 42, 20, 10), 0, math.pi, false,
          Paint()..color = outfitDark..style = PaintingStyle.stroke..strokeWidth = 2.6);
      canvas.drawLine(const Offset(27.5, 49), const Offset(27.5, 59),
          Paint()..color = Colors.white.withValues(alpha: 0.9)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
      canvas.drawLine(const Offset(36.5, 49), const Offset(36.5, 59),
          Paint()..color = Colors.white.withValues(alpha: 0.9)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
    } else if (os == 2) {
      // Blazer lapels + crisp white shirt V
      canvas.drawPath(Path()..moveTo(26, 46)..lineTo(32, 57)..lineTo(38, 46)..close(), Paint()..color = Colors.white);
      canvas.drawLine(const Offset(24, 46), const Offset(30, 56), Paint()..color = outfitDark..strokeWidth = 2.2);
      canvas.drawLine(const Offset(40, 46), const Offset(34, 56), Paint()..color = outfitDark..strokeWidth = 2.2);
    } else if (os == 3) {
      // Turtleneck ribbed collar
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 42.5, 16, 6.5), const Radius.circular(3)),
          Paint()..color = outfitDark);
    } else if (os == 4) {
      // Varsity stripes
      canvas.drawLine(const Offset(14, 54), const Offset(23, 47), Paint()..color = Colors.white.withValues(alpha: 0.8)..strokeWidth = 2.2);
      canvas.drawLine(const Offset(50, 54), const Offset(41, 47), Paint()..color = Colors.white.withValues(alpha: 0.8)..strokeWidth = 2.2);
    } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      canvas.drawArc(const Rect.fromLTWH(24, 43, 16, 8), 0, math.pi, false,
          Paint()..color = Colors.white.withValues(alpha: 0.85)..style = PaintingStyle.stroke..strokeWidth = 2.0);
    }

    // 4. Ears + inner curve + Earrings
    canvas.drawCircle(const Offset(17.5, 31.2), 3.4, Paint()..color = skinDeep);
    canvas.drawCircle(const Offset(46.5, 31.2), 3.4, Paint()..color = skinDeep);
    canvas.drawCircle(const Offset(17.8, 31.2), 1.6, Paint()..color = Colors.black.withValues(alpha: 0.12));
    canvas.drawCircle(const Offset(46.2, 31.2), 1.6, Paint()..color = Colors.black.withValues(alpha: 0.12));

    final earS = config.earringStyle % 4;
    if (earS == 1) {
      canvas.drawCircle(const Offset(17.2, 34.4), 1.6, Paint()..color = const Color(0xFFFACC15));
      canvas.drawCircle(const Offset(46.8, 34.4), 1.6, Paint()..color = const Color(0xFFFACC15));
    } else if (earS == 2) {
      canvas.drawCircle(const Offset(17.2, 35.2), 2.3, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.2);
      canvas.drawCircle(const Offset(46.8, 35.2), 2.3, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.2);
    } else if (earS == 3) {
      canvas.drawOval(const Rect.fromLTWH(16.0, 33.8, 2.4, 3.8), Paint()..color = const Color(0xFF38BDF8));
      canvas.drawOval(const Rect.fromLTWH(45.6, 33.8, 2.4, 3.8), Paint()..color = const Color(0xFF38BDF8));
    }

    // 5. 3D Radial-Shaded Head + Nose Shadow + Blush
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(17.8, 15.2, 28.4, 30.2), const Radius.circular(14.2)),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(28, 24),
          20,
          [Color.lerp(skin, Colors.white, 0.22)!, skin, skinDeep],
          const [0.0, 0.68, 1.0],
        ),
    );
    // Soft blush glow
    final blush = Paint()..color = const Color(0xFFFF6B8B).withValues(alpha: 0.26);
    canvas.drawOval(const Rect.fromLTWH(20.2, 31.8, 5.8, 3.2), blush);
    canvas.drawOval(const Rect.fromLTWH(38.0, 31.8, 5.8, 3.2), blush);
    // Subtle 3D nose contour
    canvas.drawPath(
      Path()..moveTo(31.8, 29.2)..quadraticBezierTo(30.4, 32.8, 32.2, 33.4),
      Paint()..color = skinDeep..style = PaintingStyle.stroke..strokeWidth = 1.3..strokeCap = StrokeCap.round,
    );

    // 6. Facial Hair / Beards (0..5)
    final bs = config.beardStyle % 6;
    if (bs == 1) {
      canvas.drawArc(const Rect.fromLTWH(19.5, 29, 25, 16.5), 0.15, math.pi - 0.3, false,
          Paint()..color = hairShade.withValues(alpha: 0.28)..style = PaintingStyle.stroke..strokeWidth = 3.2);
    } else if (bs == 2) {
      canvas.drawArc(const Rect.fromLTWH(26.5, 35, 11, 10), 0, math.pi, true, Paint()..color = hairShade);
    } else if (bs == 3) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(26, 34.0, 12, 2.6), const Radius.circular(1.3)),
          Paint()..color = hairShade);
    } else if (bs >= 4) {
      canvas.drawPath(
        Path()
          ..moveTo(19, 31)
          ..quadraticBezierTo(19, 45.5, 32, 46.5)
          ..quadraticBezierTo(45, 45.5, 45, 31)
          ..quadraticBezierTo(38, 38.5, 32, 35.5)
          ..quadraticBezierTo(26, 38.5, 19, 31)
          ..close(),
        Paint()..color = bs == 5 ? hair : hairShade,
      );
    }

    // 7. Front Hair Crown + Specular Gloss Arc
    if (isFemale) {
      if (hs == 0 || hs == 2 || hs == 6) {
        canvas.drawPath(
          Path()
            ..moveTo(17.2, 27)
            ..cubicTo(17, 13, 27, 11, 33, 12.5)
            ..cubicTo(40, 11, 47, 16, 46.8, 27)
            ..quadraticBezierTo(37, 18.5, 32, 21.5)
            ..quadraticBezierTo(25, 18.5, 17.2, 27)
            ..close(),
          hairPaint,
        );
      } else if (hs == 4 || hs == 5) {
        for (final cx in [21.5, 28.0, 36.0, 42.5]) {
          canvas.drawCircle(Offset(cx, 16.5), 5.6, hairPaint);
        }
      } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
        canvas.drawArc(const Rect.fromLTWH(17.5, 12.5, 29, 17), math.pi, math.pi, true, hairPaint);
      }
    } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      if (hs == 0 || hs == 5) {
        canvas.drawPath(
          Path()
            ..moveTo(17.8, 26.5)
            ..cubicTo(17, 11, 29, 8.5, 42, 11.5)
            ..cubicTo(47.5, 14, 46.8, 22, 46, 26.5)
            ..quadraticBezierTo(35, 18, 17.8, 26.5)
            ..close(),
          hairPaint,
        );
      } else if (hs == 1 || hs == 4) {
        canvas.drawPath(
          Path()
            ..moveTo(18, 25)
            ..lineTo(22, 12)..lineTo(28, 17)..lineTo(33, 10)..lineTo(39, 16.5)..lineTo(44, 12.5)..lineTo(46, 25)
            ..quadraticBezierTo(32, 19, 18, 25)..close(),
          hairPaint,
        );
      } else if (hs == 3) {
        for (final cx in [22.0, 29.0, 36.0, 42.0]) {
          canvas.drawCircle(Offset(cx, 16.5), 5.8, hairPaint);
        }
      } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
        canvas.drawArc(const Rect.fromLTWH(17.8, 13.5, 28.4, 17), math.pi, math.pi, true, hairPaint);
      }
    }
    // Hair gloss highlight stroke
    canvas.drawArc(
      const Rect.fromLTWH(23, 14.5, 18, 8),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      Paint()..color = hairHighlight.withValues(alpha: 0.45)..style = PaintingStyle.stroke..strokeWidth = 1.6..strokeCap = StrokeCap.round,
    );

    // 8. Detailed Eyebrows & Multi-Layered Eyes (Sclera + Colored Iris + Double Catchlight)
    final browPaint = Paint()
      ..color = hairShade
      ..strokeWidth = isFemale ? 1.5 : 2.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(23.5, 24.4), const Offset(29.0, 23.8), browPaint);
    canvas.drawLine(const Offset(35.0, 23.8), const Offset(40.5, 24.4), browPaint);

    void drawEye(double cx) {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, 29.0), width: 6.2, height: 5.2), Paint()..color = Colors.white);
      canvas.drawCircle(Offset(cx, 29.0), 2.1, Paint()..color = eyeIris);
      canvas.drawCircle(Offset(cx, 29.0), 1.15, Paint()..color = ink);
      canvas.drawCircle(Offset(cx - 0.7, 28.1), 0.75, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(cx + 0.7, 29.8), 0.38, Paint()..color = Colors.white);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, 29.0), width: 6.2, height: 5.0),
        math.pi * 1.05,
        math.pi * 0.9,
        false,
        Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = 1.2..strokeCap = StrokeCap.round,
      );
    }
    drawEye(26.2);
    if (config.expression == 2) {
      canvas.drawPath(
        Path()..moveTo(34.6, 29.2)..quadraticBezierTo(37.6, 27.0, 40.6, 29.2),
        Paint()..color = ink..strokeWidth = 1.8..style = PaintingStyle.stroke..strokeCap = StrokeCap.round,
      );
    } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      drawEye(37.8);
    }
    if (isFemale) {
      final lash = Paint()..color = ink..strokeWidth = 1.2..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(23.2, 27.6), const Offset(21.8, 26.5), lash);
      if (config.expression != 2) {
        canvas.drawLine(const Offset(40.8, 27.6), const Offset(42.2, 26.5), lash);
      }
    }

    // 9. Eyewear Styles (0: None, 1: Round Scholar, 2: Wayfarer, 3: Cat-Eye, 4: Shades)
    final gs = config.glasses ? (config.glassesStyle == 0 ? 1 : config.glassesStyle % 5) : 0;
    if (gs > 0) {
      final frameColor = gs == 3 ? const Color(0xFF9D174D) : ink;
      final gp = Paint()..color = frameColor..style = PaintingStyle.stroke..strokeWidth = 1.5;
      final lensTint = Paint()
        ..color = gs == 4
            ? const Color(0xFF0F172A).withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.20);
      final rL = gs == 1 ? 4.4 : 2.6;
      final rectL = RRect.fromRectAndRadius(const Rect.fromLTWH(21.2, 25.4, 9.8, 7.6), Radius.circular(rL));
      final rectR = RRect.fromRectAndRadius(const Rect.fromLTWH(33.0, 25.4, 9.8, 7.6), Radius.circular(rL));
      canvas.drawRRect(rectL, lensTint);
      canvas.drawRRect(rectR, lensTint);
      canvas.drawRRect(rectL, gp);
      canvas.drawRRect(rectR, gp);
      canvas.drawLine(const Offset(31.0, 29.0), const Offset(33.0, 29.0), gp);
    }

    // 10. Expressive Mouths (0..4)
    final exp = config.expression % 5;
    if (exp == 1) {
      canvas.drawArc(const Rect.fromLTWH(27.2, 35.0, 9.6, 5.6), 0, math.pi, true, Paint()..color = const Color(0xFFBE123C));
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28.5, 35.2, 7.0, 1.8), const Radius.circular(0.8)), Paint()..color = Colors.white);
    } else if (exp == 3) {
      canvas.drawPath(
        Path()..moveTo(28.0, 37.2)..quadraticBezierTo(33.0, 38.6, 36.6, 35.8),
        Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round,
      );
    } else if (exp == 4) {
      canvas.drawLine(const Offset(28.5, 36.8), const Offset(35.5, 36.8),
          Paint()..color = ink..strokeWidth = 1.8..strokeCap = StrokeCap.round);
    } else if (config.emojiRecipe != null) {
      portrait = SizedBox(
        width: innerSize,
        height: innerSize,
        child: ClipOval(
          child: SvgPicture.string(
            EmojiAvatarEngine.renderSvg(
              config.emojiRecipe!,
              uid: 'av_${config.presetId}_${size.round()}',
              includeExtras: size >= 64,
            ),
            width: innerSize,
            height: innerSize,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      canvas.drawPath(
        Path()..moveTo(27.4, 36.0)..quadraticBezierTo(32, 40.4, 36.6, 36.0),
        Paint()..color = ink..style = PaintingStyle.stroke..strokeWidth = 1.9..strokeCap = StrokeCap.round,
      );
    }

    // 11. Headgear / Headphones (0..4)
    final hat = config.hatStyle % 5;
    if (hat == 1) {
      // Cozy Beanie
      canvas.drawArc(const Rect.fromLTWH(16.8, 9.5, 30.4, 20), math.pi, math.pi, true, Paint()..color = outfit);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16.2, 17.5, 31.6, 4.4), const Radius.circular(2.2)), Paint()..color = outfitDark);
    } else if (hat == 2) {
      // Street Snapback
      canvas.drawArc(const Rect.fromLTWH(17, 11, 30, 18), math.pi, math.pi, true, Paint()..color = outfit);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(15, 18.2, 36, 3.4), const Radius.circular(1.7)), Paint()..color = outfitDark);
    } else if (hat == 3) {
      // Studio Headphones
      canvas.drawArc(const Rect.fromLTWH(14.5, 11.5, 35, 32), math.pi * 1.04, math.pi * 0.92, false,
          Paint()..color = outfitDark..style = PaintingStyle.stroke..strokeWidth = 2.8);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(13.2, 25.5, 4.8, 9.5), const Radius.circular(2.4)), Paint()..color = outfit);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(46.0, 25.5, 4.8, 9.5), const Radius.circular(2.4)), Paint()..color = outfit);
    } else if (hat == 4) {
      // Minimal Headband
      canvas.drawArc(const Rect.fromLTWH(17.5, 13.5, 29, 20), math.pi * 1.08, math.pi * 0.84, false,
          Paint()..color = const Color(0xFFCEF818)..style = PaintingStyle.stroke..strokeWidth = 2.4);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter oldDelegate) =>
      oldDelegate.config.bgIndex != config.bgIndex ||
      oldDelegate.config.skinIndex != config.skinIndex ||
      oldDelegate.config.hairIndex != config.hairIndex ||
      oldDelegate.config.hairStyle != config.hairStyle ||
      oldDelegate.config.outfitIndex != config.outfitIndex ||
      oldDelegate.config.outfitStyle != config.outfitStyle ||
      oldDelegate.config.glasses != config.glasses ||
      oldDelegate.config.glassesStyle != config.glassesStyle ||
      oldDelegate.config.eyeColor != config.eyeColor ||
      oldDelegate.config.beardStyle != config.beardStyle ||
      oldDelegate.config.hatStyle != config.hatStyle ||
      oldDelegate.config.earringStyle != config.earringStyle ||
      oldDelegate.config.genderStyle != config.genderStyle ||
      oldDelegate.config.expression != config.expression;
}

/// Clean circular progress ring for XP, Levels, and Skill mastery.
class KnowProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final Color? color;
  final Widget? center;

  const KnowProgressRing({
    super.key,
    required this.progress,
    this.size = 64,
    this.color,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: progress.clamp(0.0, 1.0),
              track: c.surfaceSubtle,
              fill: color ?? c.primary,
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color fill;
  _RingPainter({required this.progress, required this.track, required this.fill});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = (size.width * 0.11).clamp(4.0, 9.0);
    final rect = Offset.zero & size;
    final deflated = rect.deflate(stroke / 2);
    canvas.drawArc(
      deflated,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      deflated,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = fill
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.fill != fill;
}

/// Interactive Mobile Home-Screen Streak Widget preview with rotating dynamic emojis
/// and Duolingo-inspired playful daily reminder hooks.
class KnowStreakWidgetCard extends StatefulWidget {
  final int streakDays;
  final int totalXp;
  final bool isPinned;
  final VoidCallback onTogglePin;
  final VoidCallback onQuickStart;

  const KnowStreakWidgetCard({
    super.key,
    required this.streakDays,
    required this.totalXp,
    required this.isPinned,
    required this.onTogglePin,
    required this.onQuickStart,
  });

  static const rotatingMoods = [
    (emoji: '🔥', mood: 'Streak Flame', line: 'Your neurons are warmed up — keep the streak glowing!'),
    (emoji: '⚡', mood: 'Spark Mode', line: '2 minutes of speed & logic before the clock runs out!'),
    (emoji: '🧠', mood: 'Genius Aura', line: 'Tiny daily puzzles build unstoppable mental clarity.'),
    (emoji: '🚀', mood: 'Orbit Boost', line: 'Your brain streak is launching toward Level Up!'),
    (emoji: '💎', mood: 'Crystal Focus', line: 'Sharp minds shine brighter when practiced every day.'),
    (emoji: '👑', mood: 'Mind Crown', line: 'Protect today’s crown — 1 quick challenge awaits!'),
  ];

  @override
  State<KnowStreakWidgetCard> createState() => _KnowStreakWidgetCardState();
}

class _KnowStreakWidgetCardState extends State<KnowStreakWidgetCard> {
  int _emojiOffset = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final idx = (widget.streakDays + DateTime.now().hour + _emojiOffset) %
        KnowStreakWidgetCard.rotatingMoods.length;
    final current = KnowStreakWidgetCard.rotatingMoods[idx];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.primary, const Color(0xFF1E0B5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => setState(() => _emojiOffset++),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Text(current.emoji, style: const TextStyle(fontSize: 30)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOME SCREEN WIDGET · ${current.mood.toUpperCase()}',
                      style: TextStyle(
                        color: c.secondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      '${widget.streakDays} Day Streak ${current.emoji}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '⚡ ${widget.totalXp} XP · Tap emoji to preview mood',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            current.line,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondary,
                    foregroundColor: c.secondaryInk,
                  ),
                  onPressed: widget.onTogglePin,
                  icon: Icon(
                    widget.isPinned
                        ? Icons.check_circle_rounded
                        : Icons.widgets_rounded,
                    size: 16,
                  ),
                  label: Text(widget.isPinned ? 'Widget Pinned ✓' : 'Pin Streak Widget'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                ),
                onPressed: widget.onQuickStart,
                child: const Text('Play Now'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
