import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';
import 'emoji_avatar_engine.dart';

/// Complete Emoji Avatars Bezier Pack studio panel:
/// 12 Starter Characters (6 men + 6 women) + full parametric customization.
class EmojiAvatarStudioPanel extends StatefulWidget {
  final EmojiAvatarRecipe recipe;
  final String selectedStarterName;
  final void Function(EmojiAvatarRecipe recipe, String starterName) onChanged;

  const EmojiAvatarStudioPanel({
    super.key,
    required this.recipe,
    required this.selectedStarterName,
    required this.onChanged,
  });

  @override
  State<EmojiAvatarStudioPanel> createState() => _EmojiAvatarStudioPanelState();
}

class _EmojiAvatarStudioPanelState extends State<EmojiAvatarStudioPanel> {
  String _section = 'starters'; // starters | face | hair | style | extra

  static Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length != 6) return const Color(0xFF5C11ED);
    return Color(int.parse('FF$clean', radix: 16));
  }

  Future<void> _pickCustomHairColor(BuildContext context) async {
    final ctrl = TextEditingController(text: widget.recipe.hairColor);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom Hair Color (Hex)'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: '#8a5cd6',
            labelText: 'Hex color (#RRGGBB)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final raw = ctrl.text.trim();
              final hex = raw.startsWith('#') ? raw : '#$raw';
              if (RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) {
                Navigator.of(ctx).pop(hex);
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (!mounted) return;
    if (result != null) {
      widget.onChanged(
        widget.recipe.copyWith(hairColor: result),
        '',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final r = widget.recipe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'starters', label: Text('12 Starters')),
              ButtonSegment(value: 'face', label: Text('Face & Eyes')),
              ButtonSegment(value: 'hair', label: Text('Hair (19)')),
              ButtonSegment(value: 'style', label: Text('Outfit & Mood')),
              ButtonSegment(value: 'extra', label: Text('Accessories')),
            ],
            selected: {_section},
            onSelectionChanged: (s) => setState(() => _section = s.first),
          ),
        ),
        const SizedBox(height: 14),
        if (_section == 'starters') _buildStarters(theme, c),
        if (_section == 'face') _buildFaceAndEyes(theme, c, r),
        if (_section == 'hair') _buildHair(context, theme, c, r),
        if (_section == 'style') _buildOutfitAndMood(theme, c, r),
        if (_section == 'extra') _buildAccessoriesAndBg(theme, c, r),
      ],
    );
  }

  Widget _buildStarters(ThemeData theme, KnowColors c) {
    final entries = EmojiAvatarEngine.starterRecipes.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '6 Men & 6 Women Starters',
          style: theme.textTheme.labelSmall,
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 10,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (_, idx) {
            final e = entries[idx];
            final selected = widget.selectedStarterName == e.key;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => widget.onChanged(e.value, e.key),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: selected
                      ? c.primary.withValues(alpha: 0.14)
                      : Colors.transparent,
                  border: Border.all(
                    color: selected ? c.primary : c.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipOval(
                        child: SvgPicture.string(
                          EmojiAvatarEngine.renderSvg(
                            e.value,
                            uid: 'st_${e.key}',
                            includeExtras: false,
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        color: selected ? c.primary : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFaceAndEyes(
      ThemeData theme, KnowColors c, EmojiAvatarRecipe r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gender & Age Band', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Male'),
              selected: r.gender == 'm',
              onSelected: (_) =>
                  widget.onChanged(r.copyWith(gender: 'm'), ''),
            ),
            ChoiceChip(
              label: const Text('Female'),
              selected: r.gender == 'f',
              onSelected: (_) =>
                  widget.onChanged(r.copyWith(gender: 'f', facialHair: 'none'), ''),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Child'),
              selected: r.age == 'k',
              onSelected: (_) => widget.onChanged(r.copyWith(age: 'k'), ''),
            ),
            ChoiceChip(
              label: const Text('Teen'),
              selected: r.age == 't',
              onSelected: (_) => widget.onChanged(r.copyWith(age: 't'), ''),
            ),
            ChoiceChip(
              label: const Text('Adult'),
              selected: r.age == 'a',
              onSelected: (_) => widget.onChanged(r.copyWith(age: 'a'), ''),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Skin Tone (12)', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        _swatchRow(
          EmojiAvatarEngine.skinTones,
          r.skin,
          (hex) => widget.onChanged(r.copyWith(skin: hex), ''),
          c,
        ),
        const SizedBox(height: 14),
        Text('Eye Style & Color', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Glossy (3D)'),
              selected: r.eyeStyle == 'glossy',
              onSelected: (_) =>
                  widget.onChanged(r.copyWith(eyeStyle: 'glossy'), ''),
            ),
            ChoiceChip(
              label: const Text('Classic'),
              selected: r.eyeStyle == 'classic',
              onSelected: (_) =>
                  widget.onChanged(r.copyWith(eyeStyle: 'classic'), ''),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _swatchRow(
          EmojiAvatarEngine.eyeColors.values.toList(),
          r.eyeColor,
          (hex) => widget.onChanged(r.copyWith(eyeColor: hex), ''),
          c,
        ),
        const SizedBox(height: 14),
        Text('Eyebrows & Details', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in const ['thin', 'normal', 'thick'])
              ChoiceChip(
                label: Text(b[0].toUpperCase() + b.substring(1)),
                selected: r.brow == b,
                onSelected: (_) => widget.onChanged(r.copyWith(brow: b), ''),
              ),
            FilterChip(
              label: const Text('Blush'),
              selected: r.blush,
              onSelected: (v) => widget.onChanged(r.copyWith(blush: v), ''),
            ),
            FilterChip(
              label: const Text('Freckles'),
              selected: r.freckles,
              onSelected: (v) => widget.onChanged(r.copyWith(freckles: v), ''),
            ),
            FilterChip(
              label: const Text('Lashes'),
              selected: r.lashes ?? (r.gender == 'f'),
              onSelected: (v) => widget.onChanged(r.copyWith(lashes: v), ''),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Facial Hair', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final fh in const ['none', 'stubble', 'beard', 'mustache'])
              ChoiceChip(
                label: Text(fh[0].toUpperCase() + fh.substring(1)),
                selected: r.facialHair == fh,
                onSelected: (_) =>
                    widget.onChanged(r.copyWith(facialHair: fh), ''),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHair(
    BuildContext context,
    ThemeData theme,
    KnowColors c,
    EmojiAvatarRecipe r,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hair Style (19)', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final st in EmojiAvatarEngine.allHairStyles)
              ChoiceChip(
                label: Text(EmojiAvatarEngine.hairLabels[st] ?? st),
                selected: r.hairStyle == st,
                onSelected: (_) =>
                    widget.onChanged(r.copyWith(hairStyle: st), ''),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text('Hair Color (10 + Custom)', style: theme.textTheme.labelSmall),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _pickCustomHairColor(context),
              icon: const Icon(Icons.colorize_rounded, size: 16),
              label: const Text('Custom'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _swatchRow(
          EmojiAvatarEngine.hairColors.values.toList(),
          r.hairColor,
          (hex) => widget.onChanged(r.copyWith(hairColor: hex), ''),
          c,
        ),
      ],
    );
  }

  Widget _buildOutfitAndMood(
      ThemeData theme, KnowColors c, EmojiAvatarRecipe r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Expression (12)', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in EmojiAvatarEngine.expressions.entries)
              ChoiceChip(
                label: Text(entry.value.label),
                selected: r.expression == entry.key,
                onSelected: (_) =>
                    widget.onChanged(r.copyWith(expression: entry.key), ''),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Outfit (7)', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in EmojiAvatarEngine.outfits)
              ChoiceChip(
                label: Text(EmojiAvatarEngine.outfitLabels[o] ?? o),
                selected: r.outfitType == o,
                onSelected: (_) =>
                    widget.onChanged(r.copyWith(outfitType: o), ''),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _swatchRow(
          EmojiAvatarEngine.outfitColors,
          r.outfitColor,
          (hex) => widget.onChanged(r.copyWith(outfitColor: hex), ''),
          c,
        ),
      ],
    );
  }

  Widget _buildAccessoriesAndBg(
      ThemeData theme, KnowColors c, EmojiAvatarRecipe r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Glasses & Hat', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final gl in const ['none', 'round', 'square', 'sunglasses'])
              ChoiceChip(
                label: Text('Glasses: $gl'),
                selected: r.glasses == gl,
                onSelected: (_) => widget.onChanged(r.copyWith(glasses: gl), ''),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ht in const ['none', 'cap', 'beanie', 'grad'])
              ChoiceChip(
                label: Text('Hat: $ht'),
                selected: r.hat == ht,
                onSelected: (_) => widget.onChanged(r.copyWith(hat: ht), ''),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Extras', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('Headphones'),
              selected: r.headphones,
              onSelected: (v) =>
                  widget.onChanged(r.copyWith(headphones: v), ''),
            ),
            FilterChip(
              label: const Text('Earrings'),
              selected: r.earrings,
              onSelected: (v) => widget.onChanged(r.copyWith(earrings: v), ''),
            ),
            FilterChip(
              label: const Text('Flower'),
              selected: r.flower,
              onSelected: (v) => widget.onChanged(r.copyWith(flower: v), ''),
            ),
            FilterChip(
              label: const Text('Necklace'),
              selected: r.necklace,
              onSelected: (v) => widget.onChanged(r.copyWith(necklace: v), ''),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Background', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final bg in const ['gradient', 'sparkle', 'rays', 'bokeh'])
              ChoiceChip(
                label: Text(bg[0].toUpperCase() + bg.substring(1)),
                selected: r.bgType == bg,
                onSelected: (_) => widget.onChanged(r.copyWith(bgType: bg), ''),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _swatchRow(
          EmojiAvatarEngine.bgColors,
          r.bgC1,
          (hex) => widget.onChanged(r.copyWith(bgC1: hex, bgC2: hex), ''),
          c,
        ),
      ],
    );
  }

  Widget _swatchRow(
    List<String> hexes,
    String current,
    ValueChanged<String> onPick,
    KnowColors c,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: hexes.map((hex) {
        final selected = current.toLowerCase() == hex.toLowerCase();
        return InkWell(
          onTap: () => onPick(hex),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _hexToColor(hex),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? c.primary : c.borderStrong,
                width: selected ? 3 : 1,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
