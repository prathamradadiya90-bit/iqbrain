import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/question_item.dart';

/// Human-like Socratic AI Brain Coach engine modeled after modern conversational
/// tutoring systems: supports natural greetings, empathetic affective responses,
/// arithmetic evaluation, number-sequence rule solving, 9-domain strategies,
/// and multi-turn topic memory.
class AiCoachEngine {
  static ({String reply, String topic}) generateReply({
    required String prompt,
    required String userName,
    required int iqScore,
    required int iqLevel,
    required int xp,
    required int streakDays,
    required int heartsRemaining,
    required CognitiveField weakestField,
    String? lastTopic,
    QuestionItem? focusItem,
  }) {
    final trimmed = prompt.trim();
    final lower = trimmed.toLowerCase();
    final name = userName.trim().isEmpty ? 'Explorer' : userName.trim();

    // 1. Focus Puzzle Context (if opened directly from an active puzzle/mistake)
    if (focusItem != null) {
      if (lower.contains('why') ||
          lower.contains('explain') ||
          lower.contains('solve') ||
          lower.contains('answer') ||
          lower.contains('miss')) {
        final correctLabel = focusItem.options
            .firstWhere(
              (o) => o.id == focusItem.correctId,
              orElse: () => QuestionOption(
                id: focusItem.correctId,
                label: focusItem.correctId,
              ),
            )
            .label;
        return (
          reply:
              "Let's walk through this ${focusItem.field.shortName} puzzle together, $name.\n\n"
              "Step-by-step: ${focusItem.explanation}\n\n"
              "So the answer is **$correctLabel**. Does that logic click for you now?",
          topic: 'puzzle_explain',
        );
      }
      if (lower.contains('hint') || lower.contains('simpler') || lower.contains('clue')) {
        return (
          reply:
              "Here's a nudge without spoiling it: ${focusItem.hint}\n\n"
              "Try testing that clue on the options — want the full walkthrough after you try?",
          topic: 'puzzle_hint',
        );
      }
    }

    // 2. Gratitude / Sign-offs
    if (_matchesAny(lower, const ['thank', 'thx', 'tysm', 'awesome', 'helpful', 'nice', 'cool', 'bye', 'see ya'])) {
      return (
        reply:
            "Anytime, $name! 😊 You're showing real curiosity today — keep that $streakDays-day momentum going, and ask me anytime you hit a wall!",
        topic: lastTopic ?? 'general',
      );
    }

    // 3. Natural Greetings & Persona Small Talk
    if (_isGreeting(lower)) {
      return (
        reply:
            "Hey $name! 😊 Great to chat with you. You're sitting at **Level $iqLevel** with **$xp XP** — solid progress!\n\n"
            "What can I help you crack right now? Paste a tough math or number pattern, ask why a puzzle works, or ask how to sharpen **${weakestField.shortName}**.",
        topic: 'greeting',
      );
    }
    if (lower.contains('who are you') || lower.contains('your name') || lower.contains('how are you')) {
      return (
        reply:
            "I'm **Nova**, your personal AI Brain Coach here on KnowIQ?! Think of me like a friendly study partner — ready to break down tricky logic, arithmetic, memory tricks, or sound puzzles step by step.",
        topic: 'persona',
      );
    }

    // 4. Live Number Sequence Pattern Solver (e.g. "2, 6, 12, 20, ?")
    final seqReply = _trySolveSequence(trimmed, name);
    if (seqReply != null) {
      return (reply: seqReply, topic: 'sequence');
    }

    // 5. Live Arithmetic Expression Evaluator (e.g. "what is 14 * 6 - 12")
    final mathReply = _trySolveArithmetic(trimmed);
    if (mathReply != null) {
      return (reply: mathReply, topic: 'math');
    }

    // 6. Follow-ups using multi-turn conversation memory
    if ((_matchesAny(lower, const ['more', 'another', 'example', 'simpler', 'detail']) ||
            lower == 'why' ||
            lower == 'why?') &&
        lastTopic != null) {
      if (lastTopic == 'memory') {
        return (
          reply:
              "Let's try a concrete memory trick right now! Suppose you flash **K · 7 · M · 3**.\n"
              "Instead of 4 loose symbols, pair them mentally as **\"K7\"** and **\"M3\"**. When asked for reverse order, flip the pairs from the back: **3 · M · 7 · K** — way faster!",
          topic: 'memory',
        );
      }
      if (lastTopic == 'spatial') {
        return (
          reply:
              "Here's an easy spatial example: imagine a **▲** pointing up at **12 o'clock**.\n"
              "Rotate 90° clockwise -> it moves like a clock hand to **3 o'clock (▶)**.\n"
              "Another 90° clockwise -> **6 o'clock (▼)**. Always track just the tip!",
          topic: 'spatial',
        );
      }
      return (
        reply:
            "Sure thing! Think of a pattern like **2 → 5 → 9 → 14 → ?**.\n"
            "Write the jumps between neighbors: **+3, +4, +5**.\n"
            "Notice the jumps grow by +1 every step, so the next jump must be **+6** -> **14 + 6 = 20**! Writing the gaps always reveals hidden rules.",
        topic: 'sequence',
      );
    }

    // 7. Affective Empathy (frustration, overwhelm, difficulty)
    if (_matchesAny(lower, const ['hard', 'difficult', 'tough', 'stuck', 'confus', "don't get", 'cant solve', "can't solve", 'frustrat'])) {
      return (
        reply:
            "I hear you, $name — hitting a tough puzzle can feel frustrating, and honestly that's the exact moment your working memory grows.\n\n"
            "Let's slow down and isolate one layer at a time: is it numbers changing, shapes rotating, or a memory order? Paste the question right here and we'll solve it together!",
        topic: 'empathy',
      );
    }

    // 8. Domain-Specific Human Coaching Strategies
    if (_matchesAny(lower, const ['memory', 'remember', 'recall', 'reverse', 'forget', 'flash'])) {
      return (
        reply:
            "Working memory shines when you **chunk** rather than cram! Next time tokens flash:\n"
            "1. Group items in **pairs** (e.g., `K7` + `M3`).\n"
            "2. Whisper them silently as one rhythm.\n"
            "3. For reverse prompts, lock onto the **very last item first** while it's freshest!",
        topic: 'memory',
      );
    }
    if (_matchesAny(lower, const ['rotat', 'spatial', '3d', 'cube', 'prism', 'mirror', 'shape'])) {
      return (
        reply:
            "For 3D & spatial rotations, never try to spin the whole figure at once — it overloads visual memory!\n\n"
            "Pick **one anchor edge or arrow tip**, imagine it on a clock face (`12 -> 3 -> 6 -> 9`), and follow just that point. Everything else snaps into place automatically.",
        topic: 'spatial',
      );
    }
    if (_matchesAny(lower, const ['sound', 'music', 'pitch', 'tone', 'audio', 'ear', 'cadence', 'acoustic'])) {
      return (
        reply:
            "Great tip for the **Acoustic & Sound IQ Suite**: don't worry about naming musical notes!\n\n"
            "Instead, hum the **contour shape** with your head — notice whether each chime goes **Up (↑)**, **Down (↓)**, or stays **Flat (→)** relative to the very first note.",
        topic: 'sound',
      );
    }
    if (_matchesAny(lower, const ['verbal', 'word', 'analog', 'synonym', 'antonym', 'vocabulary'])) {
      return (
        reply:
            "For verbal analogies like **A : B :: C : ?**, build a tight **bridge sentence** linking A to B!\n"
            "Example: *\"A Telescope magnifies Stars\"* -> apply the same bridge: *\"A Microscope magnifies ___\"* -> **Cells**. Clear verb bridges beat guessing every time!",
        topic: 'verbal',
      );
    }
    if (_matchesAny(lower, const ['pattern', 'matrix', 'logic', 'syllogism', 'miss', 'why', 'trick', 'strategy'])) {
      return (
        reply:
            "When decoding matrix or logic puzzles, test rules in **3 clean passes**:\n"
            "1. **Count** (are items adding +1 or doubling?)\n"
            "2. **Rotation / Position** (did shapes turn 90° clockwise?)\n"
            "3. **Elimination** (rule out impossible options first!)\n\n"
            "Have a specific puzzle? Paste it here!",
        topic: 'matrix',
      );
    }

    // 9. KnowIQ? App Stats, Practice Index, Hearts, Streaks
    if (_matchesAny(lower, const ['iq', 'practice', 'index', 'score', 'level', 'rank', 'improve', 'better'])) {
      return (
        reply:
            "Right now your **Practice Index (beta) is $iqScore** (**Level $iqLevel** · **$xp XP**).\n\n"
            "Notice your highest upside right now is **${weakestField.shortName}** — playing just a couple of tasks there will lift your practice progress fastest!\n\n"
            "_Note: Reflects in-app practice only, not a clinical IQ test._",
        topic: 'iq',
      );
    }
    if (_matchesAny(lower, const ['heart', 'life', 'lives', 'refill', 'limit', 'test', '24h'])) {
      return (
        reply:
            "You currently have **$heartsRemaining/5 hearts** ❤️. Whenever you lose a heart on a mistake, **+1 auto-regenerates every 5 hours**, plus you unlock **+1 bonus heart every 5 completed tasks** (and up to 3 chapter tests every 24h)!",
        topic: 'hearts',
      );
    }

    // 10. Warm Human Fallback
    return (
      reply:
          "That's an interesting angle, $name! I can help best when you tell me what you're tackling:\n"
          "• Paste a **math or number pattern** (like `2, 6, 12, 20, ?`) and I'll walk through the rule\n"
          "• Ask for a **Memory, Spatial, Verbal, or Sound IQ trick**\n"
          "• Or tap a chip below to jump straight into tailored **${weakestField.shortName}** coaching!",
      topic: lastTopic ?? 'general',
    );
  }

  static bool _isGreeting(String lower) {
    final cleaned = lower.replaceAll(RegExp(r'[^a-z\s]'), '').trim();
    const greets = [
      'hi',
      'hello',
      'hey',
      'hii',
      'hiii',
      'helo',
      'hola',
      'namaste',
      'yo',
      'sup',
      'good morning',
      'good afternoon',
      'good evening',
    ];
    return greets.contains(cleaned) ||
        greets.any((g) => cleaned.startsWith('$g '));
  }

  static bool _matchesAny(String lower, List<String> keywords) =>
      keywords.any(lower.contains);

  static String? _trySolveSequence(String text, String name) {
    // Only trigger when text looks like a sequence (commas or 3+ integers without operators like +, *, /)
    if (text.contains('*') || text.contains('×') || text.contains('/') || text.contains('÷')) {
      return null;
    }
    final matches = RegExp(r'-?\d+').allMatches(text).toList();
    if (matches.length < 3) return null;
    final nums = <int>[];
    for (final m in matches) {
      final parsed = int.tryParse(m.group(0)!);
      if (parsed == null) return null;
      nums.add(parsed);
    }

    // Check constant arithmetic difference
    final diffs = <int>[
      for (var i = 1; i < nums.length; i++) nums[i] - nums[i - 1],
    ];
    if (diffs.toSet().length == 1) {
      final d = diffs.first;
      final next = nums.last + d;
      final op = d >= 0 ? '+$d' : '$d';
      return "Nice sequence, $name! Look at the gap between consecutive numbers:\n"
          "Every step adds **$op** (${nums.join(' → ')}).\n\n"
          "So the next number is **${nums.last} + ($d) = $next**!";
    }

    // Check second-order difference (e.g. +4, +6, +8 -> +10)
    if (diffs.length >= 2) {
      final secondDiffs = <int>[
        for (var i = 1; i < diffs.length; i++) diffs[i] - diffs[i - 1],
      ];
      if (secondDiffs.toSet().length == 1) {
        final d2 = secondDiffs.first;
        final nextJump = diffs.last + d2;
        final next = nums.last + nextJump;
        return "Ooh, classic layered pattern! Check the first-level gaps between your numbers:\n"
            "**${diffs.map((x) => x >= 0 ? '+$x' : '$x').join(', ')}**\n"
            "Notice each jump increases by **${d2 >= 0 ? '+$d2' : '$d2'}**, so the next jump is **${nextJump >= 0 ? '+$nextJump' : '$nextJump'}**.\n\n"
            "That gives **${nums.last} + ($nextJump) = $next**!";
      }
    }

    // Check geometric ratio
    if (nums.every((n) => n != 0)) {
      final ratios = <double>[
        for (var i = 1; i < nums.length; i++) nums[i] / nums[i - 1],
      ];
      if (ratios.toSet().length == 1 && ratios.first == ratios.first.roundToDouble()) {
        final r = ratios.first.round();
        final next = nums.last * r;
        return "Look closely — instead of adding, each term **multiplies by ×$r**!\n"
            "${nums.join(' → ')} -> **${nums.last} × $r = $next**!";
      }
    }
    return null;
  }

  static String? _trySolveArithmetic(String text) {
    final normalized = text
        .replaceAll('×', '*')
        .replaceAll('x', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-');
    final exprMatch = RegExp(r'[\d\(\)][\d\s\+\-\*\/\.\(\)]{2,}[\d\)]').firstMatch(normalized);
    if (exprMatch == null) return null;
    final expr = exprMatch.group(0)!.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'[\+\-\*\/]').hasMatch(expr)) return null;
    try {
      final val = _SimpleExprParser(expr).parse();
      if (val.isNaN || val.isInfinite) return null;
      final formatted = val.abs() < 1e15 && (val - val.round()).abs() < 1e-9
          ? '${val.round()}'
          : val.toStringAsFixed(2);
      return "Let's walk through **$expr** cleanly using order of operations (Brackets → ×/÷ → +/−):\n\n"
          "Evaluating step by step gives **$formatted**!\n"
          "Tip: always double-check any multiplication/brackets before the final add or subtract.";
    } catch (_) {
      return null;
    }
  }
}

class _SimpleExprParser {
  final String _s;
  int _pos = 0;
  _SimpleExprParser(this._s);

  double parse() {
    final v = _parseExpr();
    if (_pos != _s.length) throw const FormatException('Unexpected token');
    return v;
  }

  double _parseExpr() {
    var left = _parseTerm();
    while (_pos < _s.length && (_s[_pos] == '+' || _s[_pos] == '-')) {
      final op = _s[_pos++];
      final right = _parseTerm();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  }

  double _parseTerm() {
    var left = _parseFactor();
    while (_pos < _s.length && (_s[_pos] == '*' || _s[_pos] == '/')) {
      final op = _s[_pos++];
      final right = _parseFactor();
      if (op == '/' && right.abs() < 1e-9) return double.nan;
      left = op == '*' ? left * right : left / right;
    }
    return left;
  }

  double _parseFactor() {
    if (_pos < _s.length && _s[_pos] == '(') {
      _pos++;
      final v = _parseExpr();
      if (_pos < _s.length && _s[_pos] == ')') _pos++;
      return v;
    }
    final start = _pos;
    if (_pos < _s.length && _s[_pos] == '-') _pos++;
    while (_pos < _s.length && (RegExp(r'[\d\.]').hasMatch(_s[_pos]))) {
      _pos++;
    }
    if (start == _pos) throw const FormatException('Expected number');
    return double.parse(_s.substring(start, _pos));
  }
}
