import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/brand_tokens.dart';
import '../theme/app_theme.dart';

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

/// Customizable personal identity state supporting Cartoon Avatar and Photo Profile.
class KnowAvatarConfig {
  final bool usePhoto;
  final int bgIndex;
  final int skinIndex;
  final int hairIndex;
  final int hairStyle; // 0: wavy, 1: short, 2: bob, 3: curls
  final int outfitIndex;
  final bool glasses;
  final int photoTintIndex;
  final String genderStyle; // 'female' or 'male'
  final int expression; // 0: Happy, 1: Genius Spark, 2: Wink

  const KnowAvatarConfig({
    this.usePhoto = false,
    this.bgIndex = 0,
    this.skinIndex = 1,
    this.hairIndex = 0,
    this.hairStyle = 0,
    this.outfitIndex = 0,
    this.glasses = true,
    this.photoTintIndex = 0,
    this.genderStyle = 'female',
    this.expression = 0,
  });

  static const bgPalette = [
    Color(0xFFEFEAFE),
    Color(0xFFBCEFD7),
    Color(0xFFFFF0ED),
    Color(0xFFFEF1DF),
    Color(0xFFE5EEFF),
  ];
  static const skinPalette = [
    Color(0xFFFAD7C0),
    Color(0xFFF1C29B),
    Color(0xFFD69A6A),
    Color(0xFFA76D45),
    Color(0xFF75472B),
  ];
  static const hairPalette = [
    Color(0xFF282042),
    Color(0xFF6B3E26),
    Color(0xFFD19A45),
    Color(0xFF9C3D28),
    Color(0xFF7B8296),
  ];
  static const outfitPalette = [
    Color(0xFF7055E8),
    Color(0xFF169C6E),
    Color(0xFFFF806B),
    Color(0xFF4E8DF5),
    Color(0xFF2A2A42),
  ];

  KnowAvatarConfig copyWith({
    bool? usePhoto,
    int? bgIndex,
    int? skinIndex,
    int? hairIndex,
    int? hairStyle,
    int? outfitIndex,
    bool? glasses,
    int? photoTintIndex,
    String? genderStyle,
    int? expression,
  }) {
    return KnowAvatarConfig(
      usePhoto: usePhoto ?? this.usePhoto,
      bgIndex: bgIndex ?? this.bgIndex,
      skinIndex: skinIndex ?? this.skinIndex,
      hairIndex: hairIndex ?? this.hairIndex,
      hairStyle: hairStyle ?? this.hairStyle,
      outfitIndex: outfitIndex ?? this.outfitIndex,
      glasses: glasses ?? this.glasses,
      photoTintIndex: photoTintIndex ?? this.photoTintIndex,
      genderStyle: genderStyle ?? this.genderStyle,
      expression: expression ?? this.expression,
    );
  }

  Map<String, dynamic> toJson() => {
        'usePhoto': usePhoto,
        'bgIndex': bgIndex,
        'skinIndex': skinIndex,
        'hairIndex': hairIndex,
        'hairStyle': hairStyle,
        'outfitIndex': outfitIndex,
        'glasses': glasses,
        'photoTintIndex': photoTintIndex,
        'genderStyle': genderStyle,
        'expression': expression,
      };

  factory KnowAvatarConfig.fromJson(Map<String, dynamic> json) =>
      KnowAvatarConfig(
        usePhoto: json['usePhoto'] as bool? ?? false,
        bgIndex: (json['bgIndex'] as num?)?.toInt() ?? 0,
        skinIndex: (json['skinIndex'] as num?)?.toInt() ?? 1,
        hairIndex: (json['hairIndex'] as num?)?.toInt() ?? 0,
        hairStyle: (json['hairStyle'] as num?)?.toInt() ?? 0,
        outfitIndex: (json['outfitIndex'] as num?)?.toInt() ?? 0,
        glasses: json['glasses'] as bool? ?? true,
        photoTintIndex: (json['photoTintIndex'] as num?)?.toInt() ?? 0,
        genderStyle: json['genderStyle'] as String? ?? 'female',
        expression: (json['expression'] as num?)?.toInt() ?? 0,
      );
}

/// Renders either the user's custom Cartoon Avatar or their Portrait Photo identity.
class KnowAvatar extends StatelessWidget {
  final KnowAvatarConfig config;
  final String displayName;
  final double size;
  final String photoBase64;
  final VoidCallback? onTap;

  const KnowAvatar({
    super.key,
    required this.config,
    required this.displayName,
    this.size = 44,
    this.photoBase64 = '',
    this.onTap,
  });

  String get _initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'KQ';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    Widget child;
    if (config.usePhoto) {
      final tintA = KnowAvatarConfig
          .outfitPalette[config.photoTintIndex % KnowAvatarConfig.outfitPalette.length];
      final tintB = c.coral;
      final initialsBadge = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tintA, tintB],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.36,
          ),
        ),
      );

      Widget photoContent = initialsBadge;
      if (photoBase64.isNotEmpty) {
        try {
          photoContent = ClipOval(
            child: Image.memory(
              base64Decode(photoBase64),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initialsBadge,
            ),
          );
        } catch (_) {
          photoContent = initialsBadge;
        }
      }

      child = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.surface, width: 2),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            photoContent,
            if (size >= 40)
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: c.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.photo_camera_rounded,
                      size: size * 0.22, color: c.primary),
                ),
              ),
          ],
        ),
      );
    } else {
      child = SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: CustomPaint(
            painter: _AvatarPainter(config: config),
          ),
        ),
      );
    }

    final wrapped = Semantics(
      image: true,
      label: 'Profile avatar for $displayName',
      child: child,
    );
    if (onTap == null) return wrapped;
    return GestureDetector(onTap: onTap, child: wrapped);
  }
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
    final hair = KnowAvatarConfig
        .hairPalette[config.hairIndex % KnowAvatarConfig.hairPalette.length];
    final outfit = KnowAvatarConfig
        .outfitPalette[config.outfitIndex % KnowAvatarConfig.outfitPalette.length];

    final isFemale = config.genderStyle != 'male';

    // Radial halo & crisp vector backdrop
    canvas.drawCircle(const Offset(32, 32), 32, Paint()..color = bg);
    canvas.drawCircle(
      const Offset(24, 20),
      20,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );

    // Back hair layer for Female long wavy / ponytail / bob silhouettes
    final hairPaint = Paint()..color = hair;
    final hairShade = Paint()..color = Color.lerp(hair, Colors.black, 0.2)!;
    if (isFemale) {
      if (config.hairStyle == 0) {
        // Long wavy cascading locks
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13, 18, 38, 30),
            const Radius.circular(18),
          ),
          hairShade,
        );
      } else if (config.hairStyle == 1) {
        // High ponytail
        canvas.drawOval(
          const Rect.fromLTWH(38, 8, 16, 22),
          hairShade,
        );
      } else if (config.hairStyle == 2) {
        // Classic silky bob
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(15, 15, 34, 26),
            const Radius.circular(16),
          ),
          hairShade,
        );
      } else {
        // Twin buns
        canvas.drawCircle(const Offset(17, 16), 7.5, hairShade);
        canvas.drawCircle(const Offset(47, 16), 7.5, hairShade);
      }
    }

    // Neck + Outfit shoulders with crisp collar highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 40, 10, 10),
        const Radius.circular(4),
      ),
      Paint()..color = Color.lerp(skin, Colors.black, 0.1)!,
    );
    canvas.drawPath(
      Path()
        ..moveTo(9, 64)
        ..quadraticBezierTo(15, 44, 32, 44)
        ..quadraticBezierTo(49, 44, 55, 64)
        ..close(),
      Paint()..color = outfit,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 46)
        ..lineTo(32, 53)
        ..lineTo(40, 46),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Expressive Head with warm chin/ear shading
    canvas.drawCircle(const Offset(18.5, 31), 3.2, Paint()..color = skin);
    canvas.drawCircle(const Offset(45.5, 31), 3.2, Paint()..color = skin);
    canvas.drawCircle(const Offset(32, 30), 14, Paint()..color = skin);

    // Female pearl stud earrings
    if (isFemale) {
      canvas.drawCircle(const Offset(18, 34), 1.7, Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(46, 34), 1.7, Paint()..color = Colors.white);
    }

    // Front hair crown per Male/Female + hairStyle (0..3)
    if (isFemale) {
      if (config.hairStyle == 0 || config.hairStyle == 2) {
        canvas.drawPath(
          Path()
            ..moveTo(17, 29)
            ..cubicTo(17, 14, 26, 12, 32, 13)
            ..cubicTo(39, 12, 47, 16, 47, 29)
            ..quadraticBezierTo(37, 20, 32, 23)
            ..quadraticBezierTo(26, 20, 17, 29)
            ..close(),
          hairPaint,
        );
      } else {
        canvas.drawArc(
          const Rect.fromLTWH(18, 13, 28, 18),
          math.pi,
          math.pi,
          true,
          hairPaint,
        );
      }
    } else {
      if (config.hairStyle == 0) {
        // Stylized modern quiff
        canvas.drawPath(
          Path()
            ..moveTo(18, 28)
            ..cubicTo(17, 13, 28, 9, 41, 12)
            ..cubicTo(48, 15, 47, 23, 46, 28)
            ..quadraticBezierTo(36, 19, 18, 28)
            ..close(),
          hairPaint,
        );
      } else if (config.hairStyle == 1) {
        // Spiky crown
        canvas.drawPath(
          Path()
            ..moveTo(18, 26)
            ..lineTo(22, 13)
            ..lineTo(28, 18)
            ..lineTo(33, 10)
            ..lineTo(39, 17)
            ..lineTo(44, 13)
            ..lineTo(46, 26)
            ..quadraticBezierTo(32, 20, 18, 26)
            ..close(),
          hairPaint,
        );
      } else if (config.hairStyle == 2) {
        // Sleek side part
        canvas.drawArc(
          const Rect.fromLTWH(18, 14, 28, 20),
          math.pi,
          math.pi,
          true,
          hairPaint,
        );
      } else {
        // Curly top
        for (final cx in [22.0, 29.0, 36.0, 42.0]) {
          canvas.drawCircle(Offset(cx, 17.5), 6.0, hairPaint);
        }
      }
    }

    // Soft blush cheeks
    final blush = Paint()..color = const Color(0xFFFF7A90).withValues(alpha: 0.34);
    canvas.drawOval(const Rect.fromLTWH(21, 32, 5.5, 3.2), blush);
    canvas.drawOval(const Rect.fromLTWH(37.5, 32, 5.5, 3.2), blush);

    // Expressive cartoon eyes + anime catchlight sparkles + lashes/brows
    const ink = Color(0xFF171725);
    final browPaint = Paint()
      ..color = hairShade.color
      ..strokeWidth = isFemale ? 1.5 : 2.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(24, 24.5), const Offset(29, 24), browPaint);
    canvas.drawLine(const Offset(35, 24), const Offset(40, 24.5), browPaint);

    // Left eye
    canvas.drawCircle(const Offset(26.8, 29.5), 2.6, Paint()..color = ink);
    canvas.drawCircle(const Offset(27.5, 28.6), 0.9, Paint()..color = Colors.white);

    // Right eye (wink when expression == 2)
    if (config.expression == 2) {
      canvas.drawPath(
        Path()
          ..moveTo(34.5, 29.8)
          ..quadraticBezierTo(37.2, 27.6, 40, 29.8),
        Paint()
          ..color = ink
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawCircle(const Offset(37.2, 29.5), 2.6, Paint()..color = ink);
      canvas.drawCircle(const Offset(38.0, 28.6), 0.9, Paint()..color = Colors.white);
    }

    if (isFemale) {
      final lash = Paint()
        ..color = ink
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(24.2, 28.0), const Offset(22.6, 27.0), lash);
      if (config.expression != 2) {
        canvas.drawLine(const Offset(39.8, 28.0), const Offset(41.4, 27.0), lash);
      }
    }

    if (config.glasses) {
      final gp = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(21.5, 25.8, 9.5, 7.5),
          const Radius.circular(3.5),
        ),
        gp,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(33, 25.8, 9.5, 7.5),
          const Radius.circular(3.5),
        ),
        gp,
      );
      canvas.drawLine(const Offset(31, 29.5), const Offset(33, 29.5), gp);
    }

    // Expressive cheerful smile
    if (config.expression == 1) {
      // Open happy grin
      canvas.drawArc(
        const Rect.fromLTWH(27.5, 34.5, 9, 5.5),
        0,
        math.pi,
        true,
        Paint()..color = const Color(0xFFE11D48),
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(27.5, 36.2)
          ..quadraticBezierTo(32, 40.2, 36.5, 36.2),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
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
      oldDelegate.config.glasses != config.glasses ||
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
