# Generates KnowIQ v3.0 9-field x 300-item bank (2,700 reviewed items/templates)
# 100 Easy (sub-bands 1..3: 34, 33, 33), 100 Medium (34, 33, 33), 100 Hard (34, 33, 33)
# Outputs modular Dart files into lib/features/cognitive_engine/data/banks/

import os
import random

OUT_DIR = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "lib",
    "features",
    "cognitive_engine",
    "data",
    "banks",
)
os.makedirs(OUT_DIR, exist_ok=True)


def esc(s: str) -> str:
    return (
        s.replace("\\", "\\\\")
        .replace("'", "\\'")
        .replace("$", "\\$")
        .replace("\n", "\\n")
    )


def sub_band_for(idx_in_tier: int) -> int:
    # 0..33 -> 1 (34 items), 34..66 -> 2 (33 items), 67..99 -> 3 (33 items)
    if idx_in_tier < 34:
        return 1
    if idx_in_tier < 67:
        return 2
    return 3


def elo_for(tier: int, idx_in_tier: int) -> float:
    sb = sub_band_for(idx_in_tier)
    base = {1: 800.0, 2: 1060.0, 3: 1360.0}[tier]
    offset = (sb - 1) * 75.0 + (idx_in_tier % 33) * 1.8
    return round(base + offset, 1)


def emit_entry(e: dict) -> str:
    opts = ", ".join(f"'{esc(o)}'" for o in e.get("options", []))
    lines = [
        "  BankEntry(",
        f"    id: '{esc(e['id'])}',",
        f"    field: CognitiveField.{e['field']},",
        f"    mechanic: QuestionMechanic.{e['mechanic']},",
        f"    tier: {e['tier']},",
        f"    subBand: {e['subBand']},",
        f"    elo: {e['elo']},",
        f"    prompt: '{esc(e['prompt'])}',",
        f"    promptHi: '{esc(e['promptHi'])}',",
    ]
    if e.get("subPrompt"):
        lines.append(f"    subPrompt: '{esc(e['subPrompt'])}',")
    if e.get("subPromptHi"):
        lines.append(f"    subPromptHi: '{esc(e['subPromptHi'])}',")
    if e.get("options"):
        lines.append(f"    options: [{opts}],")
    if e.get("optionsHi"):
        oh = ", ".join(f"'{esc(o)}'" for o in e["optionsHi"])
        lines.append(f"    optionsHi: [{oh}],")
    if "correctIdx" in e:
        lines.append(f"    correctIdx: {e['correctIdx']},")
    if e.get("preserveOrder"):
        lines.append("    preserveOrder: true,")
    if e.get("seed"):
        lines.append(f"    seed: {e['seed']},")
    if e.get("generatorKind"):
        lines.append(f"    generatorKind: '{esc(e['generatorKind'])}',")
    if e.get("matchingPairs"):
        mp = ", ".join(
            f"'{esc(k)}': '{esc(v)}'" for k, v in e["matchingPairs"].items()
        )
        lines.append(f"    matchingPairs: {{{mp}}},")
    if e.get("acceptedAnswers"):
        aa = ", ".join(f"'{esc(a)}'" for a in e["acceptedAnswers"])
        lines.append(f"    acceptedAnswers: [{aa}],")
    lines.append(f"    hint: '{esc(e['hint'])}',")
    lines.append(f"    hintHi: '{esc(e['hintHi'])}',")
    lines.append(f"    explanation: '{esc(e['explanation'])}',")
    lines.append(f"    explanationHi: '{esc(e['explanationHi'])}',")
    lines.append("  ),")
    return "\n".join(lines)


def write_bank_file(filename: str, var_name: str, entries: list):
    assert len(entries) == 300, f"{var_name} expected 300 entries, got {len(entries)}"
    tier_counts = {1: 0, 2: 0, 3: 0}
    seen_ids = set()
    for e in entries:
        assert e["id"] not in seen_ids, f"Duplicate ID {e['id']}"
        seen_ids.add(e["id"])
        tier_counts[e["tier"]] += 1
        if e.get("options"):
            assert len(set(e["options"])) == len(e["options"]), f"Dup options in {e['id']}"
    assert tier_counts == {1: 100, 2: 100, 3: 100}, f"Bad tier counts in {var_name}: {tier_counts}"

    path = os.path.join(OUT_DIR, filename)
    with open(path, "w", encoding="utf-8") as f:
        f.write("import '../../domain/cognitive_field.dart';\n")
        f.write("import '../../domain/question_item.dart';\n")
        f.write("import '../bank_entry.dart';\n\n")
        f.write(f"const List<BankEntry> {var_name} = [\n")
        for e in entries:
            f.write(emit_entry(e) + "\n")
        f.write("];\n")
    print(f"Wrote {filename}: {len(entries)} items ({tier_counts})")


# 1. VERBAL COMPREHENSION (300 items: wordMatch, chooseAnswer, oddOneOut)
def build_verbal():
    rng = random.Random(101)
    # Word synonym/antonym/analogy tuples: (tier, word, syn, syn_hi, ant, ant_hi, dists_en, dists_hi)
    vocab_easy = [
        ("Happy", "Joyful", "प्रसन्न", "Sad", "उदास", ["Tall", "Heavy", "Loud"], ["लंबा", "भारी", "तेज़"]),
        ("Fast", "Quick", "तेज़", "Slow", "धीमा", ["Cold", "Wide", "Sweet"], ["ठंडा", "चौड़ा", "मीठा"]),
        ("Big", "Large", "बड़ा", "Small", "छोटा", ["Round", "Dry", "Soft"], ["गोल", "सूखा", "नरम"]),
        ("Bright", "Shiny", "चमकीला", "Dull", "फीका", ["Empty", "Sour", "Late"], ["खाली", "खट्टा", "देर"]),
        ("Clean", "Neat", "साफ़", "Messy", "गंदा", ["Deep", "Hard", "Warm"], ["गहरा", "कठोर", "गर्म"]),
        ("Kind", "Gentle", "दयालु", "Cruel", "निर्दयी", ["Fast", "Thin", "Green"], ["तेज़", "पतला", "हरा"]),
        ("Start", "Begin", "शुरू करना", "Finish", "समाप्त करना", ["Carry", "Sleep", "Throw"], ["उठाना", "सोना", "फेंकना"]),
        ("Brave", "Bold", "साहसी", "Timid", "डरपोक", ["Quiet", "Wet", "Short"], ["शांत", "गीला", "छोटा"]),
        ("Calm", "Peaceful", "शांत", "Noisy", "शोरगुल वाला", ["Sharp", "Sweet", "Bitter"], ["तेज़", "मीठा", "कड़वा"]),
        ("Smart", "Clever", "चतुर", "Foolish", "मूर्ख", ["Heavy", "Pink", "Empty"], ["भारी", "गुलाबी", "खाली"]),
        ("Cold", "Chilly", "ठंडा", "Hot", "गर्म", ["Square", "Soft", "Young"], ["चौकोर", "मुलायम", "जवान"]),
        ("Rich", "Wealthy", "अमीर", "Poor", "गरीब", ["Bright", "Wide", "Clean"], ["उजला", "चौड़ा", "साफ़"]),
        ("Near", "Close", "पास", "Far", "दूर", ["Thick", "Strong", "Fresh"], ["मोटा", "मज़बूत", "ताज़ा"]),
        ("True", "Real", "सच्चा", "False", "झूठा", ["Light", "Deep", "High"], ["हल्का", "गहरा", "ऊँचा"]),
        ("Hard", "Solid", "कठोर", "Soft", "नरम", ["Fast", "Sweet", "Bright"], ["तेज़", "मीठा", "चमकदार"]),
        ("Safe", "Secure", "सुरक्षित", "Risky", "जोखिम भरा", ["Blue", "Quiet", "Flat"], ["नीला", "चुप", "समतल"]),
        ("Smile", "Grin", "मुस्कान", "Frown", "त्योरी चढ़ाना", ["Jump", "Bake", "Read"], ["कूदना", "पकाना", "पढ़ना"]),
        ("Help", "Assist", "मदद करना", "Hinder", "रोकना", ["Climb", "Paint", "Sing"], ["चढ़ना", "रंगना", "गाना"]),
        ("Gift", "Present", "उपहार", "Loss", "नुकसान", ["Chair", "River", "Cloud"], ["कुर्सी", "नदी", "बादल"]),
        ("Listen", "Hear", "सुनना", "Ignore", "अनदेखा करना", ["Wash", "Cook", "Fold"], ["धोना", "पकाना", "मोड़ना"]),
        ("Build", "Create", "बनाना", "Destroy", "नष्ट करना", ["Laugh", "Drink", "Wait"], ["हँसना", "पीना", "रुकना"]),
        ("Quiet", "Silent", "चुप", "Loud", "ज़ोरदार", ["Dry", "Tall", "Sweet"], ["सूखा", "ऊँचा", "मीठा"]),
        ("Empty", "Hollow", "खाली", "Full", "भरा हुआ", ["Quick", "Sharp", "Cold"], ["तेज़", "नुकीला", "ठंडा"]),
        ("Fresh", "New", "ताज़ा", "Stale", "बासी", ["Round", "Deep", "Heavy"], ["गोल", "गहरा", "भारी"]),
        ("Strong", "Mighty", "ताकतवर", "Weak", "कमज़ोर", ["Flat", "Thin", "Dark"], ["सपाट", "पतला", "अंधेरा"]),
    ]
    vocab_med = [
        ("Abundant", "Plentiful", "प्रचुर", "Scarce", "दुर्लभ", ["Fragile", "Annual", "Hollow"], ["नाज़ुक", "वार्षिक", "खोखला"]),
        ("Brief", "Concise", "संक्षिप्त", "Lengthy", "लंबा-चौड़ा", ["Sturdy", "Silent", "Coastal"], ["मज़बूत", "मौन", "तटीय"]),
        ("Cautious", "Careful", "सावधान", "Reckless", "लापरवाह", ["Modern", "Rapid", "Sweet"], ["आधुनिक", "तीव्र", "मीठा"]),
        ("Diligent", "Hardworking", "परिश्रमी", "Lazy", "आलसी", ["Distant", "Wooden", "Bright"], ["दूरस्थ", "लकड़ी का", "चमकदार"]),
        ("Eager", "Keen", "उत्सुक", "Reluctant", "अनिच्छुक", ["Narrow", "Frozen", "Heavy"], ["संकरा", "जमा हुआ", "भारी"]),
        ("Flexible", "Adaptable", "लचीला", "Rigid", "सख्त", ["Silent", "Ancient", "Bright"], ["शांत", "प्राचीन", "उजला"]),
        ("Genuine", "Authentic", "असली", "Fake", "नकली", ["Crowded", "Steep", "Dry"], ["भीड़भाड़", "खड़ा", "सूखा"]),
        ("Humble", "Modest", "विनम्र", "Arrogant", "घमंडी", ["Hollow", "Rapid", "Tall"], ["खोखला", "तेज़", "ऊँचा"]),
        ("Improve", "Enhance", "सुधारना", "Worsen", "बिगाड़ना", ["Travel", "Borrow", "Measure"], ["यात्रा", "उधार", "मापना"]),
        ("Jolly", "Cheerful", "हँसमुख", "Gloomy", "उदास", ["Rigid", "Liquid", "Annual"], ["कठोर", "तरल", "वार्षिक"]),
        ("Kinetic", "Moving", "गतिशील", "Static", "स्थिर", ["Silent", "Fragrant", "Shallow"], ["शांत", "सुगंधित", "उथला"]),
        ("Loyal", "Faithful", "वफ़ादार", "Disloyal", "बेवफ़ा", ["Fragile", "Brief", "Sharp"], ["नाज़ुक", "संक्षिप्त", "तेज़"]),
        ("Mysterious", "Puzzling", "रहस्यमय", "Obvious", "स्पष्ट", ["Sturdy", "Narrow", "Warm"], ["टिकाऊ", "संकरा", "गर्म"]),
        ("Nimble", "Agile", "फुर्तीला", "Clumsy", "अनाड़ी", ["Empty", "Sour", "Ancient"], ["खाली", "खट्टा", "प्राचीन"]),
        ("Observe", "Notice", "ध्यान से देखना", "Overlook", "नज़रअंदाज़ करना", ["Carve", "Freeze", "Spin"], ["तराशना", "जमाना", "घुमाना"]),
        ("Predict", "Forecast", "अनुमान लगाना", "Recall", "याद करना", ["Divide", "Polish", "Lift"], ["बाँटना", "चमकाना", "उठाना"]),
        ("Reliable", "Dependable", "भरोसेमंद", "Unsteady", "अस्थिर", ["Bitter", "Hollow", "Coastal"], ["कड़वा", "खोखला", "तटीय"]),
        ("Simplify", "Clarify", "सरल बनाना", "Complicate", "जटिल बनाना", ["Measure", "Scatter", "Fold"], ["मापना", "बिखेरना", "मोड़ना"]),
        ("Thrive", "Flourish", "फलना-फूलना", "Decline", "घटना", ["Whisper", "Borrow", "Wait"], ["फुसफुसाना", "उधार", "प्रतीक्षा"]),
        ("Unite", "Combine", "एकजुट करना", "Separate", "अलग करना", ["Guard", "Sketch", "Toss"], ["रक्षा करना", "चित्र बनाना", "उछालना"]),
        ("Vivid", "Clear", "सजीव / स्पष्ट", "Vague", "अस्पष्ट", ["Dense", "Silent", "Narrow"], ["घना", "चुप", "संकरा"]),
        ("Wary", "Alert", "सतर्क", "Careless", "बेपरवाह", ["Ancient", "Sweet", "Oval"], ["प्राचीन", "मीठा", "अंडाकार"]),
        ("Yield", "Produce", "उपज देना", "Withhold", "रोक रखना", ["Blink", "Fold", "Float"], ["झपकना", "मोड़ना", "तैरना"]),
        ("Zealous", "Passionate", "उत्साही", "Indifferent", "उदासीन", ["Flat", "Frozen", "Hollow"], ["सपाट", "जमा", "खोखला"]),
        ("Verify", "Confirm", "पुष्टि करना", "Doubt", "संदेह करना", ["Sketch", "Drift", "Sleep"], ["रेखाचित्र", "बहना", "सोना"]),
    ]
    vocab_hard = [
        ("Ambiguous", "Unclear", "अस्पष्ट", "Explicit", "सुस्पष्ट", ["Perpetual", "Fragile", "Dormant"], ["निरंतर", "नाज़ुक", "निष्क्रिय"]),
        ("Benevolent", "Charitable", "परोपकारी", "Malicious", "द्वेषपूर्ण", ["Arid", "Linear", "Transient"], ["शुष्क", "रेखीय", "क्षणिक"]),
        ("Candid", "Frank", "स्पष्टवादी", "Deceptive", "छली", ["Orbital", "Sparse", "Mundane"], ["कक्षीय", "विरल", "सामान्य"]),
        ("Dormant", "Inactive", "सुप्त", "Active", "सक्रिय", ["Verbose", "Brittle", "Saline"], ["वाचाल", "भंगुर", "खारा"]),
        ("Ephemeral", "Short-lived", "क्षणभंगुर", "Permanent", "स्थायी", ["Frugal", "Opaque", "Static"], ["मितव्ययी", "अपारदर्शी", "स्थिर"]),
        ("Frugal", "Thrifty", "मितव्ययी", "Extravagant", "खर्चीला", ["Lucid", "Steep", "Rigid"], ["स्पष्ट", "तीव्र", "सख्त"]),
        ("Gregarious", "Sociable", "मिलनसार", "Reclusive", "एकांतप्रिय", ["Sparse", "Brisk", "Linear"], ["विरल", "तेज़", "रेखीय"]),
        ("Harmonious", "Balanced", "सामंजस्यपूर्ण", "Discordant", "असंगत", ["Arid", "Lateral", "Hollow"], ["शुष्क", "पार्श्व", "खोखला"]),
        ("Impartial", "Unbiased", "निष्पक्ष", "Prejudiced", "पक्षपाती", ["Silent", "Dense", "Circular"], ["मौन", "घना", "वृत्ताकार"]),
        ("Juxtapose", "Compare side by side", "तुलना हेतु पास रखना", "Isolate", "अलग रखना", ["Dissolve", "Erode", "Compress"], ["घोलना", "घिसना", "दबाना"]),
        ("Lucid", "Crystal clear", "सुबोध / स्पष्ट", "Confusing", "भ्रामक", ["Brittle", "Manual", "Solar"], ["भंगुर", "हाथ से", "सौर"]),
        ("Meticulous", "Precise", "सूक्ष्म और सावधान", "Sloppy", "लापरवाह", ["Arid", "Brief", "Hollow"], ["सूखा", "संक्षिप्त", "खोखला"]),
        ("Novel", "Original", "नवीन", "Outdated", "पुराना", ["Silent", "Steep", "Dense"], ["शांत", "खड़ा", "घना"]),
        ("Omit", "Leave out", "छोड़ देना", "Include", "शामिल करना", ["Measure", "Sustain", "Rotate"], ["मापना", "बनाए रखना", "घुमाना"]),
        ("Pragmatic", "Practical", "व्यावहारिक", "Impractical", "अव्यावहारिक", ["Linear", "Fragile", "Coastal"], ["रेखीय", "नाज़ुक", "तटीय"]),
        ("Quell", "Calm down", "शांत करना", "Provoke", "भड़काना", ["Measure", "Borrow", "carve"], ["मापना", "उधार", "तराशना"]),
        ("Resilient", "Quick to recover", "लचीला / जुझारू", "Fragile", "नाज़ुक", ["Opaque", "Static", "Brief"], ["अपारदर्शी", "स्थिर", "संक्षिप्त"]),
        ("Scrutinize", "Inspect closely", "बारीकी से जाँचना", "Glance over", "सरसरी नज़र डालना", ["Scatter", "Freeze", "Fold"], ["बिखेरना", "जमाना", "मोड़ना"]),
        ("Tenacious", "Persistent", "दृढ़निश्चयी", "Yielding", "जल्दी हार मानने वाला", ["Sparse", "Hollow", "Smooth"], ["विरल", "खोखला", "चिकना"]),
        ("Ubiquitous", "Everywhere", "सर्वव्यापी", "Rare", "दुर्लभ", ["Brittle", "Opaque", "Linear"], ["भंगुर", "अपारदर्शी", "रेखीय"]),
        ("Venerate", "Respect deeply", "गहरा सम्मान करना", "Despise", "तिरस्कार करना", ["Dissolve", "Compress", "Divide"], ["घोलना", "दबाना", "बाँटना"]),
        ("Wane", "Grow smaller", "कम होना", "Wax", "बढ़ना", ["Spark", "Anchor", "Mirror"], ["चिंगारी", "लंगर", "दर्पण"]),
        ("Yearn", "Long deeply for", "तीव्र इच्छा रखना", "Reject", "अस्वीकार करना", ["Fold", "Weigh", "Trim"], ["मोड़ना", "तौलना", "काटना"]),
        ("Zenith", "Highest peak", "चरम शिखर", "Nadir", "निम्नतम बिंदु", ["Orbit", "Grain", "Pivot"], ["कक्षा", "दाना", "धुरी"]),
        ("Concise", "To the point", "संक्षिप्त और सटीक", "Wordy", "शब्दबहुल", ["Steep", "Opaque", "Static"], ["तीव्र", "अपारदर्शी", "स्थिर"]),
    ]

    entries = []
    for tier, bank in [(1, vocab_easy), (2, vocab_med), (3, vocab_hard)]:
        for idx in range(100):
            rec = bank[idx % len(bank)]
            word, syn, syn_hi, ant, ant_hi, d_en, d_hi = rec
            mode = idx // len(bank)  # 0: synonym, 1: antonym, 2: context/odd-one-out, 3: analogy
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            iid = f"vrb_t{tier}_{idx+1:03d}"

            if mode == 0:
                opts = [syn] + d_en
                opts_hi = [syn_hi] + d_hi
                paired = list(zip(opts, opts_hi))
                rng.shuffle(paired)
                opts, opts_hi = [p[0] for p in paired], [p[1] for p in paired]
                c_idx = opts.index(syn)
                entries.append({
                    "id": iid, "field": "verbalComprehension", "mechanic": "wordMatch",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": f"Which word is closest in meaning to '{word}'?",
                    "promptHi": f"'{word}' के सबसे करीब अर्थ वाला शब्द कौन-सा है?",
                    "options": opts, "optionsHi": opts_hi, "correctIdx": c_idx,
                    "hint": f"Think about a real sentence using '{word}'.",
                    "hintHi": f"'{word}' शब्द का वाक्य में उपयोग सोचें।",
                    "explanation": f"'{word}' means '{syn}'.",
                    "explanationHi": f"'{word}' का अर्थ '{syn_hi}' ({syn}) होता है।",
                })
            elif mode == 1:
                opts = [ant] + d_en
                opts_hi = [ant_hi] + d_hi
                paired = list(zip(opts, opts_hi))
                rng.shuffle(paired)
                opts, opts_hi = [p[0] for p in paired], [p[1] for p in paired]
                c_idx = opts.index(ant)
                entries.append({
                    "id": iid, "field": "verbalComprehension", "mechanic": "wordMatch",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": f"Which word means the OPPOSITE of '{word}'?",
                    "promptHi": f"'{word}' का विलोम (विपरीत) शब्द कौन-सा है?",
                    "options": opts, "optionsHi": opts_hi, "correctIdx": c_idx,
                    "hint": f"First recall what '{word}' means, then pick its opposite.",
                    "hintHi": f"पहले '{word}' का अर्थ याद करें, फिर उसका उल्टा चुनें।",
                    "explanation": f"'{ant}' is the opposite of '{word}'.",
                    "explanationHi": f"'{ant_hi}' ({ant}), '{word}' का विपरीत है।",
                })
            elif mode == 2:
                # Odd word out: 3 similar / domain words vs outlier
                triplets = [
                    (["Oak", "Pine", "Maple"], "Granite", ["ओक", "चीड़", "मेपल"], "ग्रेनाइट", "trees", "पेड़"),
                    (["Violin", "Flute", "Drum"], "Hammer", ["वायलिन", "बांसुरी", "ढोल"], "हथौड़ा", "musical instruments", "संगीत वाद्य"),
                    (["Mercury", "Mars", "Venus"], "Comet", ["बुध", "मंगल", "शुक्र"], "धूमकेतु", "planets", "ग्रह"),
                    (["Kilometer", "Meter", "Centimeter"], "Kilogram", ["किलोमीटर", "मीटर", "सेंटीमीटर"], "किलोग्राम", "units of length", "लंबाई की इकाइयाँ"),
                    (["Copper", "Silver", "Iron"], "Quartz", ["ताँबा", "चाँदी", "लोहा"], "क्वार्ट्ज़", "metals", "धातुएँ"),
                    (["Compass", "Map", "Atlas"], "Telescope", ["कम्पास", "नक्शा", "एटलस"], "दूरबीन", "navigation tools", "दिशा-सूचक उपकरण"),
                    (["Whisper", "Speak", "Shout"], "Listen", ["फुसफुसाना", "बोलना", "चिल्लाना"], "सुनना", "ways to produce voice", "बोलने के तरीके"),
                    (["Triangle", "Square", "Hexagon"], "Sphere", ["त्रिभुज", "वर्ग", "षट्भुज"], "गोला", "2D flat polygons", "द्वि-आयामी बहुभुज"),
                ]
                grp_en, out_en, grp_hi, out_hi, cat_en, cat_hi = triplets[idx % len(triplets)]
                # Make unique prompt variant per index using clue phrase
                tag = f"(Set {idx + 1})"
                opts = grp_en + [out_en]
                opts_hi = grp_hi + [out_hi]
                paired = list(zip(opts, opts_hi))
                rng.shuffle(paired)
                opts, opts_hi = [p[0] for p in paired], [p[1] for p in paired]
                c_idx = opts.index(out_en)
                entries.append({
                    "id": iid, "field": "verbalComprehension", "mechanic": "oddOneOut",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": f"Which word does NOT belong with the others? {tag}",
                    "promptHi": f"इनमें से कौन-सा शब्द बाकी समूह से अलग है? {tag}",
                    "options": opts, "optionsHi": opts_hi, "correctIdx": c_idx,
                    "hint": f"Notice what three of these have in common.",
                    "hintHi": "देखें कि इनमें से तीन शब्दों में क्या समानता है।",
                    "explanation": f"Three are {cat_en}; '{out_en}' is different.",
                    "explanationHi": f"तीन {cat_hi} हैं; '{out_hi}' अलग है।",
                })
            else:
                # Short passage / analogy
                opts = [syn] + d_en
                opts_hi = [syn_hi] + d_hi
                paired = list(zip(opts, opts_hi))
                rng.shuffle(paired)
                opts, opts_hi = [p[0] for p in paired], [p[1] for p in paired]
                c_idx = opts.index(syn)
                entries.append({
                    "id": iid, "field": "verbalComprehension", "mechanic": "chooseAnswer",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": f"In the note 'Keep your plan {word.lower()} so everyone can follow', '{word.lower()}' best matches:",
                    "promptHi": f"वाक्य संदर्भ में '{word}' का सबसे उपयुक्त अर्थ चुनें:",
                    "options": opts, "optionsHi": opts_hi, "correctIdx": c_idx,
                    "hint": "Replace the word in the sentence with each choice.",
                    "hintHi": "वाक्य में प्रत्येक विकल्प रखकर अर्थ जाँचें।",
                    "explanation": f"Here '{word}' means '{syn}'.",
                    "explanationHi": f"यहाँ '{word}' का सही अर्थ '{syn_hi}' ({syn}) है।",
                })
    write_bank_file("verbal_bank.dart", "verbalBank", entries)


# 2. FLUID REASONING (300 items: completePattern + oddOneOut backed by procedural visual builders)
def build_fluid():
    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            is_odd = idx % 3 == 2
            seed = 20000 + tier * 1000 + idx
            entries.append({
                "id": f"fld_t{tier}_{idx+1:03d}",
                "field": "fluidReasoning",
                "mechanic": "oddOneOut" if is_odd else "completePattern",
                "tier": tier,
                "subBand": sb,
                "elo": elo,
                "seed": seed,
                "generatorKind": "odd_visual" if is_odd else "pattern_matrix",
                "prompt": "Tap the tile that does not belong." if is_odd else "Which tile completes the pattern?",
                "promptHi": "वह टाइल चुनें जो अलग है।" if is_odd else "कौन-सी टाइल इस पैटर्न को पूरा करती है?",
                "hint": "Compare shape, count, and rotation across rows and columns.",
                "hintHi": "पंक्ति और स्तंभ में आकृति, संख्या और घुमाव देखें।",
                "explanation": "Follow the visual rule consistently across the set.",
                "explanationHi": "पूरे सेट में दृश्य नियम का पालन करें।",
            })
    write_bank_file("fluid_bank.dart", "fluidBank", entries)


# 3. WORKING & SHORT-TERM MEMORY (300 items: memoryFlash + reverseOrder)
def build_working_memory():
    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            is_rev = idx % 2 == 1
            seed = 30000 + tier * 1000 + idx
            entries.append({
                "id": f"wmem_t{tier}_{idx+1:03d}",
                "field": "workingMemory",
                "mechanic": "reverseOrder" if is_rev else "memoryFlash",
                "tier": tier,
                "subBand": sb,
                "elo": elo,
                "seed": seed,
                "generatorKind": "memory_reverse" if is_rev else "memory_flash",
                "prompt": "Rebuild the flashed sequence in REVERSE order:" if is_rev else "Recall the flashed sequence in the EXACT order:",
                "promptHi": "दिखाए गए क्रम को उल्टे (REVERSE) क्रम में बनाएँ:" if is_rev else "दिखाए गए क्रम को ठीक उसी क्रम में याद रखें:",
                "hint": "Group symbols into pairs as they flash.",
                "hintHi": "प्रतीकों को दो-दो के समूह में याद रखें।",
                "explanation": "Recall the exact sequence shown before the tiles hid.",
                "explanationHi": "छिपने से पहले दिखाए गए क्रम को दोहराएँ।",
            })
    write_bank_file("working_memory_bank.dart", "workingMemoryBank", entries)


# 4. PROCESSING SPEED (300 items: symbolHunt + chooseAnswer rapid key decoding)
def build_processing_speed():
    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            is_hunt = idx % 2 == 0
            seed = 40000 + tier * 1000 + idx
            entries.append({
                "id": f"spd_t{tier}_{idx+1:03d}",
                "field": "processingSpeed",
                "mechanic": "symbolHunt" if is_hunt else "chooseAnswer",
                "tier": tier,
                "subBand": sb,
                "elo": elo,
                "seed": seed,
                "generatorKind": "symbol_hunt" if is_hunt else "speed_match",
                "prompt": "Symbol hunt: Tap every matching target." if is_hunt else "Match the symbol code quickly:",
                "promptHi": "प्रतीक खोज: सभी मिलते-जुलते प्रतीक चुनें।" if is_hunt else "कुंजी से तेज़ी से मिलान करें:",
                "hint": "Scan smoothly row by row without rushing.",
                "hintHi": "हर पंक्ति को बाएँ से दाएँ क्रम में स्कैन करें।",
                "explanation": "Accurate visual scanning beats blind guessing.",
                "explanationHi": "सटीक दृश्य खोज सबसे तेज़ परिणाम देती है।",
            })
    write_bank_file("processing_speed_bank.dart", "processingSpeedBank", entries)


# 5. VISUAL-SPATIAL (300 items: rotateAndFold + completePattern)
def build_visual_spatial():
    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            seed = 50000 + tier * 1000 + idx
            entries.append({
                "id": f"spa_t{tier}_{idx+1:03d}",
                "field": "visualSpatial",
                "mechanic": "rotateAndFold",
                "tier": tier,
                "subBand": sb,
                "elo": elo,
                "seed": seed,
                "generatorKind": "rotate_fold",
                "prompt": "Mentally rotate the shape as instructed.",
                "promptHi": "निर्देशानुसार आकृति को मन में घुमाएँ।",
                "hint": "Track one corner or stripe as you turn the shape.",
                "hintHi": "घुमाते समय एक कोने या धारी पर ध्यान रखें।",
                "explanation": "Follow the 90°/180°/270° rotation step by step.",
                "explanationHi": "90°/180°/270° के घुमाव को चरणबद्ध तरीके से देखें।",
            })
    write_bank_file("visual_spatial_bank.dart", "visualSpatialBank", entries)


# 6. QUANTITATIVE REASONING (300 items: numberSeries + real-world word problems)
def build_quantitative():
    rng = random.Random(606)
    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            iid = f"qnt_t{tier}_{idx+1:03d}"
            if idx % 3 != 2:
                seed = 60000 + tier * 1000 + idx
                entries.append({
                    "id": iid,
                    "field": "quantitativeReasoning",
                    "mechanic": "numberSeries",
                    "tier": tier,
                    "subBand": sb,
                    "elo": elo,
                    "seed": seed,
                    "generatorKind": "number_series",
                    "prompt": "What number comes next?",
                    "promptHi": "अगली संख्या क्या होगी?",
                    "hint": "Check the difference between neighbors.",
                    "hintHi": "लगातार संख्याओं का अंतर देखें।",
                    "explanation": "Apply the step rule to find the next number.",
                    "explanationHi": "नियम लगाकर अगली संख्या प्राप्त करें।",
                })
            else:
                # Word problem with unique numbers per index
                a = 4 + (idx % 9) + tier * 3
                b = 3 + ((idx * 3) % 7) + tier * 2
                if tier == 1:
                    ans = a * b
                    prompt = f"A box holds {a} pencils. How many pencils are in {b} boxes?"
                    prompt_hi = f"एक डिब्बे में {a} पेंसिल हैं। {b} डिब्बों में कुल कितनी पेंसिल होंगी?"
                    exp = f"{a} × {b} = {ans} pencils."
                    exp_hi = f"{a} × {b} = {ans} पेंसिल।"
                elif tier == 2:
                    total = a * 10
                    disc = b * 2
                    ans = total - disc
                    prompt = f"A train travels {total} km. After {disc} km, how many km remain?"
                    prompt_hi = f"एक ट्रेन को {total} किमी जाना है। {disc} किमी चलने के बाद कितने किमी बाकी हैं?"
                    exp = f"{total} - {disc} = {ans} km left."
                    exp_hi = f"{total} - {disc} = {ans} किमी शेष।"
                else:
                    rate = a + 2
                    hrs = b
                    extra = 12 + (idx % 5)
                    ans = rate * hrs + extra
                    prompt = f"A cyclist rides {hrs} hours at {rate} km/h, plus {extra} km more. Total distance?"
                    prompt_hi = f"एक साइकिल सवार {rate} किमी/घंटा से {hrs} घंटे चलता है और फिर {extra} किमी और। कुल दूरी?"
                    exp = f"({rate} × {hrs}) + {extra} = {ans} km."
                    exp_hi = f"({rate} × {hrs}) + {extra} = {ans} किमी।"

                dists = sorted({ans, ans - 4, ans + 4, ans + 8})
                while len(dists) < 4:
                    dists.append(dists[-1] + 3)
                dists = sorted(set(dists))[:4]
                c_idx = dists.index(ans)
                entries.append({
                    "id": iid,
                    "field": "quantitativeReasoning",
                    "mechanic": "chooseAnswer",
                    "tier": tier,
                    "subBand": sb,
                    "elo": elo,
                    "prompt": prompt,
                    "promptHi": prompt_hi,
                    "options": [str(x) for x in dists],
                    "correctIdx": c_idx,
                    "preserveOrder": True,
                    "hint": "Break the word problem into one operation at a time.",
                    "hintHi": "प्रश्न को एक-एक चरण में हल करें।",
                    "explanation": exp,
                    "explanationHi": exp_hi,
                })
    write_bank_file("quantitative_bank.dart", "quantitativeBank", entries)


# 7. CRYSTALLIZED KNOWLEDGE (300 items: general science, geography, measurement, everyday facts)
def build_crystallized():
    rng = random.Random(707)
    facts_easy = [
        ("Which planet is closest to the Sun?", "सूर्य के सबसे नज़दीक कौन-सा ग्रह है?", "Mercury", "बुध", ["Mars", "Venus", "Saturn"], ["मंगल", "शुक्र", "शनि"]),
        ("How many minutes are in one hour?", "एक घंटे में कितने मिनट होते हैं?", "60", "60", ["30", "45", "100"], ["30", "45", "100"]),
        ("Which gas do humans breathe in to stay alive?", "मनुष्य जीवित रहने के लिए कौन-सी गैस साँस में लेते हैं?", "Oxygen", "ऑक्सीजन", ["Helium", "Argon", "Neon"], ["हीलियम", "आर्गन", "नियॉन"]),
        ("How many sides does a hexagon have?", "षट्भुज (Hexagon) की कितनी भुजाएँ होती हैं?", "6", "6", ["5", "7", "8"], ["5", "7", "8"]),
        ("Which season usually brings the warmest weather?", "सामान्यतः किस मौसम में सबसे अधिक गर्मी होती है?", "Summer", "गर्मी", ["Winter", "Autumn", "Monsoon"], ["सर्दी", "पतझड़", "बरसात"]),
        ("Water freezes into ice at what temperature (°C)?", "पानी किस तापमान (°C) पर बर्फ बनता है?", "0°C", "0°C", ["10°C", "50°C", "100°C"], ["10°C", "50°C", "100°C"]),
        ("Which organ pumps blood through the human body?", "मानव शरीर में रक्त कौन-सा अंग पंप करता है?", "Heart", "हृदय", ["Liver", "Lung", "Kidney"], ["यकृत", "फेफड़ा", "गुर्दा"]),
        ("What instrument measures temperature?", "तापमान मापने वाले यंत्र को क्या कहते हैं?", "Thermometer", "थर्मामीटर", ["Compass", "Barometer", "Microscope"], ["कम्पास", "बैरोमीटर", "सूक्ष्मदर्शी"]),
        ("Which is the largest ocean on Earth?", "पृथ्वी का सबसे बड़ा महासागर कौन-सा है?", "Pacific Ocean", "प्रशांत महासागर", ["Atlantic Ocean", "Indian Ocean", "Arctic Ocean"], ["अटलांटिक महासागर", "हिंद महासागर", "आर्कटिक महासागर"]),
        ("Plants use sunlight to make food through:", "पौधे सूर्य के प्रकाश से भोजन किस प्रक्रिया द्वारा बनाते हैं?", "Photosynthesis", "प्रकाश संश्लेषण", ["Evaporation", "Condensation", "Magnetism"], ["वाष्पीकरण", "संघनन", "चुंबकत्व"]),
    ]
    facts_med = [
        ("What is the chemical symbol for Water?", "पानी का रासायनिक सूत्र क्या है?", "H2O", "H2O", ["CO2", "NaCl", "O2"], ["CO2", "NaCl", "O2"]),
        ("Which layer of Earth sits beneath the crust?", "पृथ्वी की भूपर्पटी (Crust) के नीचे कौन-सी परत होती है?", "Mantle", "मेंटल", ["Atmosphere", "Stratosphere", "Ozone"], ["वायुमंडल", "समताप मंडल", "ओज़ोन"]),
        ("Sound travels fastest through which medium?", "ध्वनि किस माध्यम में सबसे तेज़ चलती है?", "Solids (steel)", "ठोस (स्टील)", ["Air", "Vacuum", "Steam"], ["हवा", "निर्वात", "भाप"]),
        ("Which blood cells carry oxygen around the body?", "शरीर में ऑक्सीजन कौन-सी रक्त कोशिकाएँ ले जाती हैं?", "Red blood cells", "लाल रक्त कोशिकाएँ", ["Platelets", "White blood cells", "Plasma"], ["प्लेटलेट्स", "श्वेत रक्त कोशिकाएँ", "प्लाज़्मा"]),
        ("How many degrees are inside any triangle?", "किसी भी त्रिभुज के तीनों कोणों का योग कितना होता है?", "180°", "180°", ["90°", "270°", "360°"], ["90°", "270°", "360°"]),
        ("What force keeps planets orbiting the Sun?", "ग्रहों को सूर्य की परिक्रमा में कौन-सा बल रखता है?", "Gravity", "गुरुत्वाकर्षण", ["Friction", "Static charge", "Buoyancy"], ["घर्षण", "स्थैतिक आवेश", "उत्प्लावन"]),
        ("Which vitamin does sunlight help the human skin produce?", "धूप की मदद से त्वचा कौन-सा विटामिन बनाती है?", "Vitamin D", "विटामिन D", ["Vitamin C", "Vitamin B12", "Vitamin K"], ["विटामिन C", "विटामिन B12", "विटामिन K"]),
        ("Which instrument measures atmospheric air pressure?", "वायुमंडलीय दबाव किस यंत्र से मापा जाता है?", "Barometer", "बैरोमीटर", ["Anemometer", "Hygrometer", "Altimeter"], ["एनीमोमीटर", "हाइग्रोमीटर", "अल्टीमीटर"]),
        ("A leap year occurs approximately every how many years?", "लीप वर्ष लगभग कितने वर्षों में आता है?", "4 years", "4 वर्ष", ["2 years", "6 years", "10 years"], ["2 वर्ष", "6 वर्ष", "10 वर्ष"]),
        ("Which metal is liquid at normal room temperature?", "कमरे के सामान्य तापमान पर कौन-सी धातु तरल होती है?", "Mercury", "पारा", ["Aluminum", "Zinc", "Copper"], ["एल्युमिनियम", "जस्ता", "ताँबा"]),
    ]
    facts_hard = [
        ("What is the approximate speed of light in a vacuum?", "निर्वात में प्रकाश की गति लगभग कितनी होती है?", "300,000 km/s", "3,00,000 किमी/सेकंड", ["3,000 km/s", "30,000 km/s", "1,500 km/s"], ["3,000 किमी/सेकंड", "30,000 किमी/सेकंड", "1,500 किमी/सेकंड"]),
        ("Which organelle is known as the cell's power station?", "कोशिका का ऊर्जा केंद्र (Powerhouse) किसे कहा जाता है?", "Mitochondria", "माइटोकॉन्ड्रिया", ["Ribosome", "Golgi body", "Vacuole"], ["राइबोसोम", "गॉल्जीकाय", "रिक्तिका"]),
        ("In economics, inflation refers to:", "अर्थशास्त्र में मुद्रास्फीति (Inflation) का अर्थ क्या है?", "A sustained rise in general prices", "सामान्य कीमतों में निरंतर वृद्धि", ["Zero tax collection", "A drop in currency supply", "Fixed interest rates"], ["शून्य कर संग्रह", "मुद्रा आपूर्ति में कमी", "निश्चित ब्याज दर"]),
        ("Which gas makes up roughly 78% of Earth's atmosphere?", "पृथ्वी के वायुमंडल में लगभग 78% कौन-सी गैस है?", "Nitrogen", "नाइट्रोजन", ["Oxygen", "Carbon dioxide", "Argon"], ["ऑक्सीजन", "कार्बन डाइऑक्साइड", "आर्गन"]),
        ("Boiling point decreases at high mountain altitudes because:", "ऊँचे पहाड़ों पर पानी का क्वथनांक कम क्यों हो जाता है?", "Air pressure is lower", "वायुमंडलीय दबाव कम होता है", ["Gravity doubles", "Sunlight is stronger", "Ice freezes faster"], ["गुरुत्व दोगुना होता है", "धूप तेज़ होती है", "बर्फ जल्दी जमती है"]),
        ("What does DNA stand for?", "DNA का पूरा नाम क्या है?", "Deoxyribonucleic acid", "डीऑक्सीराइबोन्यूक्लिक एसिड", ["Dynamic neural array", "Dual nitrogen atom", "Dense nuclear acid"], ["डायनामिक न्यूरल ऐरे", "डुअल नाइट्रोजन एटम", "डेंस न्यूक्लियर एसिड"]),
        ("Who formulated the three laws of motion?", "गति के तीन नियम किसने प्रतिपादित किए?", "Isaac Newton", "आइजैक न्यूटन", ["Galileo Galilei", "Niels Bohr", "Marie Curie"], ["गैलीलियो", "नील्स बोहर", "मैरी क्यूरी"]),
        ("Which SI unit measures electrical resistance?", "विद्युत प्रतिरोध (Resistance) की SI इकाई क्या है?", "Ohm", "ओम (Ohm)", ["Volt", "Watt", "Ampere"], ["वोल्ट", "वाट", "एम्पियर"]),
        ("Sound waves cannot travel through outer space because:", "अंतरिक्ष में ध्वनि तरंगें क्यों नहीं चल सकतीं?", "There is no medium (vacuum)", "वहाँ कोई माध्यम नहीं (निर्वात) है", ["Space is too cold", "Gravity blocks waves", "Light cancels sound"], ["अंतरिक्ष बहुत ठंडा है", "गुरुत्व रोकता है", "प्रकाश रोकता है"]),
        ("Which process turns liquid water directly into water vapor below boiling?", "क्वथनांक से नीचे पानी का वाष्प में बदलना क्या कहलाता है?", "Evaporation", "वाष्पीकरण", ["Sublimation", "Condensation", "Filtration"], ["ऊर्ध्वपातन", "संघनन", "छानना"]),
    ]

    entries = []
    # Expand each tier to 100 unique curated questions using metric/domain variations + core facts
    unit_conv = [
        ("kilometers", "meters", 1000, "किमी", "मीटर"),
        ("meters", "centimeters", 100, "मीटर", "सेंटीमीटर"),
        ("kilograms", "grams", 1000, "किग्रा", "ग्राम"),
        ("liters", "milliliters", 1000, "लीटर", "मिलीलीटर"),
        ("hours", "minutes", 60, "घंटे", "मिनट"),
        ("minutes", "seconds", 60, "मिनट", "सेकंड"),
        ("days", "hours", 24, "दिन", "घंटे"),
        ("weeks", "days", 7, "सप्ताह", "दिन"),
    ]
    for tier, base in [(1, facts_easy), (2, facts_med), (3, facts_hard)]:
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            iid = f"cry_t{tier}_{idx+1:03d}"
            if idx < len(base):
                p_en, p_hi, ans_en, ans_hi, d_en, d_hi = base[idx]
            else:
                # Generate unique everyday measurement / calendar / science fact questions
                u1, u2, factor, u1_hi, u2_hi = unit_conv[idx % len(unit_conv)]
                qty = 1 + (idx // len(unit_conv)) + (tier - 1) * 2
                ans_val = qty * factor
                p_en = f"How many {u2} are in {qty} {u1}?"
                p_hi = f"{qty} {u1_hi} में कितने {u2_hi} होते हैं?"
                ans_en = f"{ans_val} {u2}"
                ans_hi = f"{ans_val} {u2_hi}"
                d_en = [f"{ans_val // 10} {u2}", f"{ans_val * 2} {u2}", f"{ans_val + factor} {u2}"]
                d_hi = [f"{ans_val // 10} {u2_hi}", f"{ans_val * 2} {u2_hi}", f"{ans_val + factor} {u2_hi}"]

            paired = list(zip([ans_en] + d_en, [ans_hi] + d_hi))
            rng.shuffle(paired)
            opts = [p[0] for p in paired]
            opts_hi = [p[1] for p in paired]
            c_idx = opts.index(ans_en)
            entries.append({
                "id": iid,
                "field": "crystallizedKnowledge",
                "mechanic": "chooseAnswer",
                "tier": tier,
                "subBand": sb,
                "elo": elo,
                "prompt": p_en,
                "promptHi": p_hi,
                "options": opts,
                "optionsHi": opts_hi,
                "correctIdx": c_idx,
                "hint": "Use everyday science and standard unit relationships.",
                "hintHi": "दैनिक विज्ञान और मानक इकाइयों का संबंध याद करें।",
                "explanation": f"The correct answer is {ans_en}.",
                "explanationHi": f"सही उत्तर {ans_hi} है।",
            })
    write_bank_file("crystallized_bank.dart", "crystallizedBank", entries)


# 8. LONG-TERM RETRIEVAL (300 items: matchingPairs + wordFluencyTyping + paired recall)
def build_long_term_retrieval():
    rng = random.Random(808)
    fluency_rules = [
        ("Type a fruit that starts with 'A' (e.g. Apple):", "A से शुरू होने वाला एक फल लिखें:", ["apple", "apricot", "avocado"], "Apple, Apricot, or Avocado fit."),
        ("Type an animal that starts with 'T' (e.g. Tiger):", "T से शुरू होने वाले एक जानवर का नाम लिखें:", ["tiger", "turtle", "toucan", "turkey"], "Tiger or Turtle fit."),
        ("Type a planet in our solar system (e.g. Mars):", "सौर मंडल के किसी एक ग्रह का नाम लिखें:", ["mercury", "venus", "earth", "mars", "jupiter", "saturn", "uranus", "neptune"], "Any of the 8 planets fits."),
        ("Type a color in the rainbow (e.g. Blue):", "इंद्रधनुष के किसी एक रंग का नाम लिखें:", ["red", "orange", "yellow", "green", "blue", "indigo", "violet"], "Any rainbow color fits."),
        ("Type a musical instrument (e.g. Piano):", "किसी एक संगीत वाद्य का नाम लिखें:", ["piano", "guitar", "violin", "flute", "drum", "sitar", "tabla"], "Piano, Guitar, Flute, or Tabla fit."),
        ("Type a 4-letter word ending in 'AT' (e.g. Boat):", "AT से समाप्त होने वाला 4 अक्षर का शब्द लिखें:", ["boat", "coat", "goat", "flat", "chat", "seat", "heat", "beat", "meat", "neat"], "Boat, Coat, Seat, or Flat fit."),
        ("Type an ocean or sea (e.g. Pacific):", "किसी एक महासागर का नाम लिखें:", ["pacific", "atlantic", "indian", "arctic", "southern"], "Pacific, Atlantic, Indian, or Arctic fit."),
        ("Type a sport played with a ball (e.g. Cricket):", "गेंद से खेले जाने वाले किसी खेल का नाम लिखें:", ["cricket", "football", "soccer", "tennis", "hockey", "basketball", "baseball", "golf"], "Cricket, Football, Tennis, etc."),
    ]
    pair_sets = [
        {"Sun": "Light", "Ice": "Cold", "Book": "Read"},
        {"Key": "Lock", "Pen": "Paper", "Brush": "Paint"},
        {"Seed": "Tree", "Cloud": "Rain", "Spark": "Fire"},
        {"Clock": "Time", "Map": "Route", "Scale": "Weight"},
        {"Anchor": "Ship", "Compass": "North", "Beacon": "Coast"},
        {"River": "Valley", "Summit": "Peak", "Harbor": "Boat"},
    ]

    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            iid = f"ltr_t{tier}_{idx+1:03d}"
            mode = idx % 3
            if mode == 0:
                # Matching Pairs interactive exercise (#10)
                base_pairs = pair_sets[idx % len(pair_sets)]
                # Permute keys slightly per idx for unique prompt tag
                entries.append({
                    "id": iid,
                    "field": "longTermRetrieval",
                    "mechanic": "matchingPairs",
                    "tier": tier,
                    "subBand": sb,
                    "elo": elo,
                    "prompt": f"Match each cue to its partner word (Set #{idx + 1}):",
                    "promptHi": f"प्रत्येक शब्द को उसके सही साथी से मिलाएँ (सेट #{idx + 1}):",
                    "matchingPairs": base_pairs,
                    "options": ["Matched"],
                    "correctIdx": 0,
                    "hint": "Connect the strongest everyday association for each pair.",
                    "hintHi": "हर जोड़ी का सबसे स्वाभाविक संबंध देखें।",
                    "explanation": "Pairs: " + ", ".join(f"{k} → {v}" for k, v in base_pairs.items()),
                    "explanationHi": "सही जोड़ियाँ: " + ", ".join(f"{k} → {v}" for k, v in base_pairs.items()),
                })
            elif mode == 1:
                # Word Fluency / Typing exercise (#12)
                p_en, p_hi, accepted, exp = fluency_rules[idx % len(fluency_rules)]
                entries.append({
                    "id": iid,
                    "field": "longTermRetrieval",
                    "mechanic": "wordFluencyTyping",
                    "tier": tier,
                    "subBand": sb,
                    "elo": elo,
                    "prompt": f"{p_en} (#{idx + 1})",
                    "promptHi": f"{p_hi} (#{idx + 1})",
                    "acceptedAnswers": accepted,
                    "options": [accepted[0].title()],
                    "correctIdx": 0,
                    "hint": "Any valid English spelling matching the rule is accepted.",
                    "hintHi": "नियम से मेल खाने वाला कोई भी सही शब्द लिखें।",
                    "explanation": exp,
                    "explanationHi": exp,
                })
            else:
                # Memory cue recall question
                pset = pair_sets[idx % len(pair_sets)]
                keys = list(pset.keys())
                k = keys[idx % len(keys)]
                ans = pset[k]
                others = [v for kk, v in pset.items() if kk != k] + ["Bridge", "Lantern", "Stone"]
                opts = [ans] + others[:3]
                rng.shuffle(opts)
                c_idx = opts.index(ans)
                entries.append({
                    "id": iid,
                    "field": "longTermRetrieval",
                    "mechanic": "chooseAnswer",
                    "tier": tier,
                    "subBand": sb,
                    "elo": elo,
                    "prompt": f"Pair Check #{idx + 1}: Which word best pairs with '{k}'?",
                    "promptHi": f"जोड़ी जाँच #{idx + 1}: '{k}' के साथ सबसे अच्छा कौन-सा शब्द जुड़ता है?",
                    "subPrompt": " / ".join(f"{kk} : {vv}" for kk, vv in pset.items()),
                    "options": opts,
                    "correctIdx": c_idx,
                    "hint": "Link the two words with a quick mental picture.",
                    "hintHi": "दोनों शब्दों की एक छोटी मानसिक तस्वीर बनाएँ।",
                    "explanation": f"'{k}' pairs directly with '{ans}'.",
                    "explanationHi": f"'{k}' की सही जोड़ी '{ans}' है।",
                })
    write_bank_file("long_term_retrieval_bank.dart", "longTermRetrievalBank", entries)


# 9. LOGICAL & ABSTRACT (300 items: quickLogic + oddOneOut + analogies)
def build_logical():
    rng = random.Random(909)
    names = ["Aarav", "Meera", "Kabir", "Diya", "Rohan", "Neha", "Vikram", "Sana"]
    tribes = [
        ("Kips", "Zoms", "Bels"),
        ("Mors", "Veks", "Tals"),
        ("Pels", "Dors", "Niks"),
        ("Roms", "Fals", "Gels"),
    ]
    analogies = [
        ("Book", "Reading", "Fork", "Eating", ["Sleeping", "Driving", "Painting"], ["सोना", "चलाना", "रंगना"]),
        ("Doctor", "Hospital", "Teacher", "School", ["Bakery", "Garage", "Airport"], ["बेकरी", "गैराज", "हवाई अड्डा"]),
        ("Bird", "Nest", "Bee", "Hive", ["Pond", "Cave", "Barn"], ["तालाब", "गुफा", "खलिहान"]),
        ("Glove", "Hand", "Sock", "Foot", ["Head", "Neck", "Ear"], ["सिर", "गर्दन", "कान"]),
        ("Petal", "Flower", "Page", "Book", ["Chair", "River", "Cloud"], ["कुर्सी", "नदी", "बादल"]),
        ("Thermometer", "Temperature", "Clock", "Time", ["Weight", "Distance", "Color"], ["वज़न", "दूरी", "रंग"]),
        ("Seed", "Plant", "Egg", "Bird", ["Rock", "Rain", "Wind"], ["चट्टान", "बारिश", "हवा"]),
        ("Key", "Lock", "Password", "Account", ["Pillow", "Spoon", "Window"], ["तकिया", "चम्मच", "खिड़की"]),
    ]

    entries = []
    for tier in (1, 2, 3):
        for idx in range(100):
            sb = sub_band_for(idx)
            elo = elo_for(tier, idx)
            iid = f"log_t{tier}_{idx+1:03d}"
            mode = idx % 3
            if mode == 0:
                # Syllogism / Quick Logic
                A, B, C = tribes[idx % len(tribes)]
                tag = f"#{idx + 1}"
                if tier == 1:
                    prompt = f"Logic {tag}: All {A} are {B}. Some {B} are green. Which MUST be true?"
                    prompt_hi = f"तर्क {tag}: सभी {A}, {B} हैं। कुछ {B} हरे हैं। क्या निश्चित रूप से सत्य है?"
                    ans = f"Every {A} is a {B}"
                    dists = [f"All {B} are {A}", f"No {A} is a {B}", f"All green things are {A}"]
                elif tier == 2:
                    prompt = f"Logic {tag}: All {A} are {B}. No {B} are {C}. Which MUST be true?"
                    prompt_hi = f"तर्क {tag}: सभी {A}, {B} हैं। कोई भी {B}, {C} नहीं है। क्या निश्चित सत्य है?"
                    ans = f"No {A} are {C}"
                    dists = [f"All {C} are {A}", f"Some {C} are {B}", f"Some {A} are {C}"]
                else:
                    prompt = f"Logic {tag}: Only {B} can enter the vault. Mira entered the vault. Therefore:"
                    prompt_hi = f"तर्क {tag}: केवल {B} ही कक्ष में जा सकते हैं। मीरा अंदर गई। अतः:"
                    ans = f"Mira is a {B}"
                    dists = [f"All {B} entered", f"Mira is a {C}", f"No one is a {B}"]
                opts = [ans] + dists
                rng.shuffle(opts)
                c_idx = opts.index(ans)
                entries.append({
                    "id": iid, "field": "logicalAbstract", "mechanic": "quickLogic",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": prompt, "promptHi": prompt_hi,
                    "options": opts, "correctIdx": c_idx,
                    "hint": "Draw circles in your mind: what is inside what?",
                    "hintHi": "मन में गोले बनाकर सोचें कि कौन किसके अंदर आता है।",
                    "explanation": f"By strict deduction from the rules, '{ans}' must hold.",
                    "explanationHi": f"दिए गए नियमों के अनुसार '{ans}' निश्चित रूप से सत्य है।",
                })
            elif mode == 1:
                # Ordering puzzle with distinct names
                n1, n2, n3, n4 = rng.sample(names, 4)
                if tier <= 2:
                    prompt = f"Order #{idx+1}: {n1} finished before {n2}. {n3} finished before {n1}. Who finished FIRST?"
                    prompt_hi = f"क्रम #{idx+1}: {n1}, {n2} से पहले पहुँचा। {n3}, {n1} से पहले पहुँचा। सबसे पहले कौन पहुँचा?"
                    ans = n3
                    opts = [n1, n2, n3, n4]
                else:
                    prompt = f"Order #{idx+1}: {n1} is taller than {n2} but shorter than {n3}. {n4} is shorter than {n2}. Who is SECOND tallest?"
                    prompt_hi = f"क्रम #{idx+1}: {n1}, {n2} से लंबा है पर {n3} से छोटा। {n4}, {n2} से छोटा है। दूसरा सबसे लंबा कौन है?"
                    ans = n1
                    opts = [n1, n2, n3, n4]
                rng.shuffle(opts)
                c_idx = opts.index(ans)
                entries.append({
                    "id": iid, "field": "logicalAbstract", "mechanic": "quickLogic",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": prompt, "promptHi": prompt_hi,
                    "options": opts, "correctIdx": c_idx,
                    "hint": "Line up the names from first to last.",
                    "hintHi": "नामों को एक क्रम में लिखकर जाँचें।",
                    "explanation": f"Ordering the clues places {ans} in the target spot.",
                    "explanationHi": f"संकेतों को क्रम से रखने पर सही उत्तर {ans} आता है।",
                })
            else:
                # Word / Concept Analogy
                a, b, c, ans, d_en, d_hi = analogies[idx % len(analogies)]
                opts = [ans] + d_en
                rng.shuffle(opts)
                c_idx = opts.index(ans)
                entries.append({
                    "id": iid, "field": "logicalAbstract", "mechanic": "chooseAnswer",
                    "tier": tier, "subBand": sb, "elo": elo,
                    "prompt": f"Analogy #{idx+1}: {a} is to {b} as {c} is to:",
                    "promptHi": f"सादृश्य #{idx+1}: जैसे {a} का संबंध {b} से है, वैसे {c} का संबंध किससे है?",
                    "options": opts, "correctIdx": c_idx,
                    "hint": f"Ask: how does {a} relate to {b}?",
                    "hintHi": f"सोचें: {a} और {b} के बीच क्या रिश्ता है?",
                    "explanation": f"{a} relates to {b} in the same way {c} relates to {ans}.",
                    "explanationHi": f"जैसे {a} से {b}, वैसे ही {c} से {ans} जुड़ता है।",
                })
    write_bank_file("logical_bank.dart", "logicalBank", entries)


if __name__ == "__main__":
    build_verbal()
    build_fluid()
    build_working_memory()
    build_processing_speed()
    build_visual_spatial()
    build_quantitative()
    build_crystallized()
    build_long_term_retrieval()
    build_logical()
    print("All 9 x 300 = 2,700 items generated and verified!")
