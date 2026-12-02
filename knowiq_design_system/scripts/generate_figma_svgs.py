#!/usr/bin/env python3
"""Generate tailored, screen-specific Figma-importable editable SVG artboards for all 12 Pages & 109+ Screens."""
import os
import html

BASE = "/Users/pc/Documents/iqbrain/knowiq_design_system/figma_import_svg"

PAGES = [
    ("01_brand_identity", [
        ("01_primary_logo", "01 · Primary Logo & Lockups", "Brand Identity · Light / Dark / Compact / Mono", "wide"),
        ("02_app_icon", "02 · Adaptive App Icon", "Brand Identity · 1024px Store & Adaptive Masks", "wide"),
        ("03_mascot_expressions", "03 · Quo Mascot (8 Expressions)", "Brand Identity · Welcome, Thinking, Happy, Celebrating, Encouraging, Surprised, Explaining, Resting", "wide"),
    ]),
    ("02_foundations", [
        ("fnd_colors", "Foundations · Color System", "Electric Violet #7055E8 · Fresh Lime #C7F36B · Warm Coral #FF806B · Warm Cream #FAF9F5 · Deep Ink #171725", "wide"),
        ("fnd_typography_spacing", "Foundations · Typography, 4pt Grid & Motion", "12 Type Roles · 4pt Spacing · Safe Areas · Elevation · Motion Rules", "wide"),
        ("fnd_iconography", "Foundations · 40+ Unified Icons", "24x24 Grid · 2px Stroke · 10 Cognitive Field Icons + Core Navigation", "wide"),
    ]),
    ("03_components", [
        ("cmp_primitives", "Components · Buttons, Inputs & Controls", "6 Buttons · 4 Inputs · Checkbox/Radio/Toggle/Slider · Progress & Dual Identity", "wide"),
        ("cmp_cards_overlays", "Components · Cards, Nav, Modals & Toasts", "6 Card Types · Top/Bottom Nav · Tabs · Modal · Tooltip · Toast · Celebration", "wide"),
    ]),
    ("04_variants", [
        ("var_states", "Variants · Interactive States & Theme Parity", "Default, Hover, Pressed, Focus, Disabled, Selected, Error, Loading", "wide"),
        ("var_age_adaptive", "Variants · 7 Age-Adaptive Modes", "Ages 3-4, 5-7, 8-12, 13-17, 18-35, 36-60, 60+", "wide"),
    ]),
    ("05_onboarding", [
        ("04_splash", "04 · Splash", "Onboarding · Brand Intro", "splash"),
        ("05_welcome", "05 · Welcome", "Your mind has more to explore.", "splash"),
        ("06_product_intro", "06 · Product Introduction", "Small challenges. Visible progress.", "list"),
        ("07_age_selection", "07 · Age Selection", "7 Adaptive Bands + Parent Notice", "list"),
        ("08_interests", "08 · Interests", "Visual Curiosity Cards", "grid"),
        ("09_daily_goal", "09 · Daily Goal", "Healthy 1-3 Minute Default", "list"),
        ("10_learning_preference", "10 · Learning Preference", "Visual, Number, Word, Memory, Mixed", "list"),
        ("11_account_creation", "11 · Account Creation", "Email, Apple, Google, Guest + Consent", "form"),
        ("12_login", "12 · Sign In", "Returning Account Login", "form"),
        ("13_password_recovery", "13 · Password Recovery", "Calm One-Tap Reset", "form"),
        ("14_avatar_creation", "14 · Avatar Creation", "9 Customisable Avatar Traits", "identity"),
        ("15_photo_selection", "15 · Photo Selection", "Camera/Gallery + Crop + Privacy", "identity"),
        ("16_baseline_intro", "16 · Starting Snapshot Intro", "Honest Non-Clinical Check-In", "splash"),
        ("17_baseline_question", "17 · Baseline Question", "Visual Pattern Check-In", "challenge"),
        ("18_baseline_results", "18 · Baseline Results", "Practice Strengths (Not IQ Score)", "chart"),
        ("19_notification_permission", "19 · Notification Permission", "Value-First Gentle Reminder", "splash"),
        ("19b_dashboard_intro", "19b · Personal Dashboard Intro", "Tour of Home, Skills & Progress", "list"),
        ("20_onboarding_complete", "20 · Onboarding Complete", "Welcome XP & First Mission", "splash"),
    ]),
    ("06_main_app", [
        ("21_home_new", "21 · Home New User", "First-Visit Guided Dashboard", "home"),
        ("22_home_returning", "22 · Home Returning", "Primary 2-Second Hierarchy Hub", "home"),
        ("23_daily_mission", "23 · Daily Mission", "Today's 3-Skill Mix Breakdown", "list"),
        ("24_home_incomplete", "24 · Home Unfinished Workout", "Gentle Resume Prompt", "home"),
        ("25_home_completed", "25 · Home Goal Complete", "Calm Rest & Bonus Option", "home"),
        ("25b_home_no_recent", "25b · Home No Recent Activity", "Zero-Guilt Welcome Back", "home"),
        ("26_skills_overview", "26 · Skills Overview", "All 10 Cognitive Practice Fields", "grid"),
        ("27_skill_logical", "27 · Logical Reasoning", "Field 01 · Deductive Logic", "skill"),
        ("28_skill_numerical", "28 · Numerical Reasoning", "Field 02 · Quantitative Sequences", "skill"),
        ("29_skill_pattern", "29 · Pattern Recognition", "Field 03 · Visual Matrix", "skill"),
        ("30_skill_memory", "30 · Working Memory", "Field 04 · Active Span Grid", "skill"),
        ("31_skill_spatial", "31 · Spatial Reasoning", "Field 05 · Mental Rotation", "skill"),
        ("32_skill_verbal", "32 · Verbal Reasoning", "Field 06 · Analogies & Links", "skill"),
        ("33_skill_speed", "33 · Processing Speed", "Field 07 · Calm Visual Scan", "skill"),
        ("34_skill_abstract", "34 · Abstract Reasoning", "Field 08 · Concept Rules", "skill"),
        ("35_skill_auditory", "35 · Auditory Processing", "Field 09 · Tone & Rhythm Recall", "skill"),
        ("36_skill_retrieval", "36 · Long-Term Retrieval", "Field 10 · Semantic Recall", "skill"),
        ("36b_skill_intro", "36b · Skill Introduction", "Concept Guide & Honest Framing", "splash"),
        ("36c_skill_challenges", "36c · Skill Challenge Selection", "Easy, Balanced & Deep Sets", "list"),
        ("37_skill_history", "37 · Skill History", "Exposure-Aware Anti-Repeat Log", "list"),
        ("38_recommended_challenge", "38 · Recommended Challenge", "Adaptive Difficulty Match", "skill"),
        ("38b_skill_improvement", "38b · Skill Improvement Summary", "Self-Compared Accuracy Trend", "chart"),
        ("49_progress_overview", "49 · Progress Overview", "Honest Practice Accuracy & Trends", "chart"),
        ("50_weekly_progress", "50 · Weekly Progress", "7-Day Practice Breakdown", "chart"),
        ("51_monthly_progress", "51 · Monthly Progress", "30-Day Consistency Calendar", "grid"),
        ("52_skill_comparison", "52 · Skill Comparison Radar", "10-Field Practice Coverage", "chart"),
        ("53_activity_history", "53 · Activity History", "Chronological Session Log", "list"),
        ("54_personal_milestones", "54 · Personal Milestones", "Self-Compared Growth Markers", "list"),
        ("55_rewards_overview", "55 · Rewards Overview", "XP, Level & Calm Streaks", "grid"),
        ("56_achievement_details", "56 · Achievement Details", "Pattern Explorer Badge", "splash"),
        ("57_xp_celebration", "57 · XP Celebration", "+65 XP Earned", "splash"),
        ("58_level_up", "58 · Level Up", "Reached Level 8", "splash"),
        ("59_streak_milestone", "59 · Streak Milestone", "7-Day Calm Streak", "splash"),
        ("60_weekly_goal_complete", "60 · Weekly Goal Complete", "5/5 Sessions Logged", "splash"),
        ("61_profile_overview", "61 · Profile Overview", "Avatar/Photo & Personal Stats", "identity"),
        ("62_edit_profile", "62 · Edit Profile", "Name, Handle & Identity", "form"),
        ("63_avatar_editor", "63 · Avatar Editor", "9 Customisable Avatar Traits", "identity"),
        ("64_photo_editor", "64 · Photo Editor", "Crop, Replace, Remove & Privacy", "identity"),
        ("65_personal_goals", "65 · Personal Goals", "Daily & Weekly Targets", "list"),
        ("66_learning_preferences", "66 · Learning Preferences", "Modalities & Untimed Pacing", "list"),
    ]),
    ("07_challenges", [
        ("39_workout_intro", "39 · Workout Introduction", "3 Activities · ~2 Minutes", "list"),
        ("40_challenge_screen", "40 · Challenge Screen", "Multi-Modal Question Canvas", "challenge"),
        ("41_answer_selected", "41 · Answer Selected", "Pre-Check Confirmation", "challenge"),
        ("42_correct_answer", "42 · Correct Answer", "Supportive Positive Feedback", "challenge"),
        ("43_incorrect_answer", "43 · Incorrect Answer", "Non-Shaming Learning Moment", "challenge"),
        ("44_hint", "44 · Helpful Clue (Hint)", "Guided Hint Without Spoiling", "splash"),
        ("45_explanation", "45 · Solution Breakdown", "Step-by-Step Reasoning", "list"),
        ("46_workout_complete", "46 · Workout Completion", "Accuracy, Solved & XP Summary", "chart"),
        ("47_personal_best", "47 · Personal Best", "Self-Compared New Record", "splash"),
        ("48_pause_exit", "48 · Challenge Pause & Exit", "Non-Punitive Save & Exit", "splash"),
        ("tpl_interaction_mechanics", "TPL · 10 Skill-Mechanic Templates", "Tap, Sequence, Matrix, Memory, Rotation & Audio", "wide"),
    ]),
    ("08_sharing", [
        ("67_share_achievement", "67 · Share Achievement Hub", "10 Templates + Child Privacy Lock", "grid"),
        ("68_share_preview", "68 · Share Preview", "Privacy-Safe Card Preview", "share"),
        ("69_story_9_16", "69 · 9:16 Story Template", "Independent Vertical Story Layout", "share"),
        ("70_square_1_1", "70 · 1:1 Square Template", "Independent Square Feed Layout", "share"),
        ("71_portrait_4_5", "71 · 4:5 Portrait Template", "Independent Portrait Feed Layout", "share"),
        ("72_weekly_report", "72 · Weekly Report", "Weekly Consistency Summary", "chart"),
        ("73_monthly_report", "73 · Monthly Report", "Monthly Practice Recap", "chart"),
    ]),
    ("09_settings_family", [
        ("74_settings_overview", "74 · Settings Overview", "Complete Architecture (A-K)", "list"),
        ("75_appearance", "75 · Appearance", "Light Warm Cream vs Dark Deep Ink", "grid"),
        ("76_dark_mode", "76 · Dark Mode Showcase", "Elevated #202033 Surfaces", "home"),
        ("77_language", "77 · Language", "Multi-Language Selector", "list"),
        ("78_notifications", "78 · Notifications & Reminders", "Quiet Hours & Guilt-Free Nudges", "list"),
        ("79_accessibility", "79 · Accessibility", "Text Size, Contrast, Motion, Audio", "list"),
        ("80_privacy", "80 · Privacy", "Local-First & Child Safe", "list"),
        ("81_security", "81 · Security", "2FA & Passkey Controls", "list"),
        ("82_help", "82 · Help & Support", "Guides & Contact", "list"),
        ("83_about", "83 · About KnowIQ?", "Honest Non-Clinical Mission", "list"),
        ("84_parent_dashboard", "84 · Parent Dashboard", "Family & Screen-Time Hub", "list"),
        ("85_child_profile", "85 · Child Profile", "Private-by-Default Child Mode", "identity"),
        ("86_parent_consent", "86 · Parent Consent Gate", "Math Gate Verification", "form"),
        ("87_family_settings", "87 · Family Settings", "Time Caps & Social Lock", "list"),
        ("88_child_summary", "88 · Child Progress Summary", "Gentle Weekly Recap", "chart"),
    ]),
    ("10_premium_coach", [
        ("89_free_vs_premium", "89 · Free vs Premium", "Transparent Plan Comparison", "list"),
        ("90_upgrade", "90 · Upgrade Checkout", "Clear Annual & Monthly Terms", "form"),
        ("91_subscription_confirmed", "91 · Subscription Confirmed", "Honest Receipt & Welcome", "splash"),
        ("92_manage_subscription", "92 · Manage Subscription", "1-Tap Cancel Anytime", "list"),
        ("93_coach_intro", "93 · AI Brain Coach Intro", "Non-Diagnostic Learning Guide", "splash"),
        ("94_coach_conversation", "94 · Coach Conversation", "Interactive Reasoning Q&A", "chat"),
        ("95_coach_explanation", "95 · Coach Explanation", "Simpler Analogy Breakdown", "chat"),
        ("96_coach_practice", "96 · Recommended Practice", "Targeted Follow-Up Set", "list"),
    ]),
    ("11_system_states", [
        ("97_loading", "97 · Loading State", "Preparing Unseen Challenges", "splash"),
        ("98_empty", "98 · Empty State", "First Workout Prompt", "splash"),
        ("99_error", "99 · Error State", "Calm Retry & Data Safety", "splash"),
        ("100_offline", "100 · Offline State", "Cached Offline Pack Ready", "splash"),
        ("101_success", "101 · Success State", "Saved & Shared Confirmation", "splash"),
        ("102_confirm_dialog", "102 · Confirmation Dialog", "Clear Destructive Safeguard", "splash"),
        ("103_permission_denied", "103 · Permission Denied", "Visual Fallback Available", "splash"),
        ("104_session_interrupted", "104 · Session Interrupted", "Progress Safely Preserved", "splash"),
    ]),
    ("12_prototype_flows", [
        ("sitemap_modules", "Application Sitemap (Modules A-P)", "Complete Information Architecture", "wide"),
        ("flows_a_to_j", "Connected Prototype Flows (A-J)", "End-to-End Interactive Journeys", "wide"),
    ]),
]

def render_body_layers(kind, primary, secondary, accent, surface, border, ink, sub, t, s):
    if kind == "home":
        return f'''  <g id="Home_Header" transform="translate(20,56)">
    <circle cx="22" cy="22" r="22" fill="{primary}" fill-opacity="0.18"/>
    <circle cx="22" cy="18" r="7" fill="{primary}"/>
    <path d="M10 36C12 29 32 29 34 36" fill="{primary}"/>
    <text x="54" y="18" font-family="Inter, sans-serif" font-size="11" fill="{sub}">Level 7 · Maya</text>
    <text x="54" y="37" font-family="Plus Jakarta Sans, sans-serif" font-size="17" font-weight="800" fill="{ink}">{t}</text>
    <rect x="276" y="8" width="74" height="28" rx="14" fill="{accent}" fill-opacity="0.18"/>
    <text x="313" y="26" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="{accent}">6d Streak</text>
  </g>
  <g id="Daily_Mission_Hero" transform="translate(20,122)">
    <rect width="350" height="176" rx="22" fill="{primary}"/>
    <rect x="18" y="18" width="136" height="24" rx="12" fill="{secondary}"/>
    <text x="30" y="34" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="#171725">Daily Mission · 2m</text>
    <text x="18" y="72" font-family="Plus Jakarta Sans, sans-serif" font-size="20" font-weight="800" fill="#FFFFFF">Today’s 3-Skill Mix</text>
    <text x="18" y="96" font-family="Inter, sans-serif" font-size="12" fill="#EAE5FF">{s}</text>
    <rect x="18" y="114" width="314" height="44" rx="14" fill="{secondary}"/>
    <text x="175" y="141" text-anchor="middle" font-family="Inter, sans-serif" font-size="14" font-weight="800" fill="#171725">Start Daily Workout</text>
  </g>
  <g id="KPI_Row" transform="translate(20,316)">
    <rect width="168" height="92" rx="16" fill="{surface}" stroke="{border}"/>
    <text x="14" y="28" font-family="Inter, sans-serif" font-size="11" fill="{sub}">Experience</text>
    <text x="14" y="58" font-family="Plus Jakarta Sans, sans-serif" font-size="22" font-weight="800" fill="{primary}">1,240 XP</text>
    <text x="14" y="78" font-family="Inter, sans-serif" font-size="11" fill="{sub}">260 XP to Level 8</text>
    <rect x="182" y="0" width="168" height="92" rx="16" fill="{surface}" stroke="{border}"/>
    <text x="196" y="28" font-family="Inter, sans-serif" font-size="11" fill="{sub}">Weekly Goal</text>
    <text x="196" y="58" font-family="Plus Jakarta Sans, sans-serif" font-size="22" font-weight="800" fill="{ink}">5 / 7 days</text>
    <text x="196" y="78" font-family="Inter, sans-serif" font-size="11" fill="{sub}">82% avg accuracy</text>
  </g>
  <g id="Recommended_Skills" transform="translate(20,426)">
    <rect width="350" height="220" rx="18" fill="{surface}" stroke="{border}"/>
    <text x="16" y="30" font-family="Inter, sans-serif" font-size="13" font-weight="800" fill="{ink}">Recommended Cognitive Fields</text>
    <rect x="16" y="48" width="318" height="46" rx="12" fill="{primary}" fill-opacity="0.08"/>
    <text x="30" y="75" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="{ink}">01 · Logical Reasoning (74%)</text>
    <rect x="16" y="104" width="318" height="46" rx="12" fill="{secondary}" fill-opacity="0.22"/>
    <text x="30" y="131" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="{ink}">03 · Pattern Recognition (81%)</text>
    <rect x="16" y="160" width="318" height="46" rx="12" fill="{accent}" fill-opacity="0.12"/>
    <text x="30" y="187" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="{ink}">04 · Working Memory (62%)</text>
  </g>'''
    if kind == "challenge":
        return f'''  <g id="Progress_Header" transform="translate(20,56)">
    <rect width="350" height="8" rx="4" fill="{border}"/>
    <rect width="230" height="8" rx="4" fill="{primary}"/>
    <text x="0" y="38" font-family="Inter, sans-serif" font-size="12" font-weight="800" fill="{primary}">QUESTION 2 OF 3 · UNTIMED</text>
    <text x="0" y="72" font-family="Plus Jakarta Sans, sans-serif" font-size="20" font-weight="800" fill="{ink}">{t}</text>
    <text x="0" y="96" font-family="Inter, sans-serif" font-size="12" fill="{sub}">{s}</text>
  </g>
  <g id="Answer_Options" transform="translate(20,178)">
    <rect y="0" width="350" height="62" rx="15" fill="{primary}" fill-opacity="0.14" stroke="{primary}" stroke-width="2"/>
    <text x="18" y="36" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">A. Selected Option (Interactive)</text>
    <rect y="74" width="350" height="62" rx="15" fill="{surface}" stroke="{border}"/>
    <text x="18" y="110" font-family="Inter, sans-serif" font-size="14" font-weight="600" fill="{ink}">B. Alternative Choice</text>
    <rect y="148" width="350" height="62" rx="15" fill="{surface}" stroke="{border}"/>
    <text x="18" y="184" font-family="Inter, sans-serif" font-size="14" font-weight="600" fill="{ink}">C. Alternative Choice</text>
    <rect y="222" width="350" height="62" rx="15" fill="{surface}" stroke="{border}"/>
    <text x="18" y="258" font-family="Inter, sans-serif" font-size="14" font-weight="600" fill="{ink}">D. Alternative Choice</text>
    <rect y="310" width="350" height="48" rx="15" fill="{primary}"/>
    <text x="175" y="339" text-anchor="middle" font-family="Inter, sans-serif" font-size="14" font-weight="800" fill="#FFFFFF">Check Answer</text>
  </g>'''
    if kind == "chart":
        return f'''  <g id="Chart_Header" transform="translate(20,56)">
    <text x="0" y="28" font-family="Plus Jakarta Sans, sans-serif" font-size="22" font-weight="800" fill="{ink}">{t}</text>
    <text x="0" y="52" font-family="Inter, sans-serif" font-size="12" fill="{sub}">{s} · Sample Data</text>
  </g>
  <g id="Weekly_Bars" transform="translate(20,130)">
    <rect width="350" height="210" rx="18" fill="{surface}" stroke="{border}"/>
    <rect x="26" y="110" width="28" height="72" rx="8" fill="{border}"/>
    <rect x="70" y="76" width="28" height="106" rx="8" fill="{primary}"/>
    <rect x="114" y="92" width="28" height="90" rx="8" fill="{border}"/>
    <rect x="158" y="64" width="28" height="118" rx="8" fill="{primary}"/>
    <rect x="202" y="54" width="28" height="128" rx="8" fill="{primary}"/>
    <rect x="246" y="40" width="28" height="142" rx="8" fill="{secondary}"/>
    <rect x="290" y="68" width="28" height="114" rx="8" fill="{accent}"/>
  </g>
  <g id="Honest_Note" transform="translate(20,358)">
    <rect width="350" height="86" rx="16" fill="{surface}" stroke="{border}"/>
    <text x="16" y="32" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="{ink}">Self-Compared Progress Only</text>
    <text x="16" y="56" font-family="Inter, sans-serif" font-size="11.5" fill="{sub}">Compares practice accuracy with your own past.</text>
  </g>'''
    if kind == "share":
        return f'''  <g id="Share_Card" transform="translate(20,76)">
    <rect width="350" height="460" rx="24" fill="{primary}"/>
    <rect x="24" y="24" width="120" height="28" rx="14" fill="{secondary}"/>
    <text x="38" y="42" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="#171725">KnowIQ? Share</text>
    <text x="24" y="110" font-family="Plus Jakarta Sans, sans-serif" font-size="24" font-weight="800" fill="#FFFFFF">{t}</text>
    <text x="24" y="138" font-family="Inter, sans-serif" font-size="13" fill="#EAE5FF">{s}</text>
    <rect x="24" y="370" width="302" height="58" rx="16" fill="#FFFFFF" fill-opacity="0.14"/>
    <text x="42" y="404" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="#FFFFFF">Maya Lin · Sample Milestone</text>
  </g>'''
    if kind in ("splash", "identity"):
        return f'''  <g id="Mascot_Or_Avatar" transform="translate(135,120)">
    <rect width="120" height="120" rx="44" fill="{primary}"/>
    <rect x="22" y="34" width="76" height="48" rx="22" fill="#171725"/>
    <circle cx="46" cy="58" r="6" fill="#FAF9F5"/>
    <circle cx="74" cy="58" r="6" fill="#FAF9F5"/>
    <circle cx="60" cy="-8" r="7" fill="{secondary}"/>
  </g>
  <g id="Copy_Group" transform="translate(24,274)">
    <text x="171" y="28" text-anchor="middle" font-family="Plus Jakarta Sans, sans-serif" font-size="23" font-weight="800" fill="{ink}">{t}</text>
    <text x="171" y="56" text-anchor="middle" font-family="Inter, sans-serif" font-size="13" fill="{sub}">{s}</text>
    <rect x="0" y="140" width="342" height="50" rx="15" fill="{primary}"/>
    <text x="171" y="170" text-anchor="middle" font-family="Inter, sans-serif" font-size="15" font-weight="800" fill="#FFFFFF">Continue</text>
  </g>'''
    # list / grid / form / chat / skill
    return f'''  <g id="Screen_Header" transform="translate(20,60)">
    <text x="0" y="30" font-family="Plus Jakarta Sans, sans-serif" font-size="22" font-weight="800" fill="{ink}">{t}</text>
    <text x="0" y="54" font-family="Inter, sans-serif" font-size="12" fill="{sub}">{s}</text>
  </g>
  <g id="Content_Rows" transform="translate(20,136)">
    <rect y="0" width="350" height="72" rx="16" fill="{surface}" stroke="{border}"/>
    <rect x="14" y="16" width="40" height="40" rx="12" fill="{primary}" fill-opacity="0.16"/>
    <text x="66" y="34" font-family="Inter, sans-serif" font-size="13.5" font-weight="700" fill="{ink}">Primary Module Item</text>
    <text x="66" y="53" font-family="Inter, sans-serif" font-size="11.5" fill="{sub}">Age-adaptive &amp; accessible</text>
    <rect y="84" width="350" height="72" rx="16" fill="{surface}" stroke="{border}"/>
    <rect x="14" y="100" width="40" height="40" rx="12" fill="{secondary}" fill-opacity="0.45"/>
    <text x="66" y="118" font-family="Inter, sans-serif" font-size="13.5" font-weight="700" fill="{ink}">Secondary Configuration</text>
    <text x="66" y="137" font-family="Inter, sans-serif" font-size="11.5" fill="{sub}">Editable Figma vector group</text>
    <rect y="168" width="350" height="72" rx="16" fill="{surface}" stroke="{border}"/>
    <rect x="14" y="184" width="40" height="40" rx="12" fill="{accent}" fill-opacity="0.22"/>
    <text x="66" y="202" font-family="Inter, sans-serif" font-size="13.5" font-weight="700" fill="{ink}">Honest Non-Clinical Guidance</text>
    <text x="66" y="221" font-family="Inter, sans-serif" font-size="11.5" fill="{sub}">Clear contrast &amp; 48dp+ touch targets</text>
    <rect y="264" width="350" height="48" rx="15" fill="{primary}"/>
    <text x="175" y="293" text-anchor="middle" font-family="Inter, sans-serif" font-size="14" font-weight="800" fill="#FFFFFF">Confirm Action</text>
  </g>'''

def make_svg(slug, title, subtitle, kind, theme="light"):
    is_wide = kind == "wide"
    w = 1120 if is_wide else 390
    h = 680 if is_wide else 844
    dark = theme == "dark"
    bg = "#171725" if dark else "#FAF9F5"
    surface = "#202033" if dark else "#FFFFFF"
    border = "#343452" if dark else "#E4E1D6"
    ink = "#F7F6F2" if dark else "#171725"
    sub = "#B8B7CC" if dark else "#52526B"
    primary = "#8D75FF" if dark else "#7055E8"
    secondary = "#C7F36B"
    accent = "#FF806B"
    t = html.escape(title)
    s = html.escape(subtitle)
    if is_wide:
        return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" fill="none" id="{slug}_{theme}">
  <rect id="Canvas_Background" width="{w}" height="{h}" rx="20" fill="{bg}" stroke="{border}"/>
  <g id="Board_Header" transform="translate(40,44)">
    <rect x="0" y="0" width="164" height="26" rx="13" fill="{primary}" fill-opacity="0.16"/>
    <text x="14" y="17" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="{primary}">KNOWIQ? DESIGN SYSTEM</text>
    <text id="Title" x="0" y="64" font-family="Plus Jakarta Sans, Inter, sans-serif" font-size="28" font-weight="800" fill="{ink}">{t}</text>
    <text id="Subtitle" x="0" y="92" font-family="Inter, sans-serif" font-size="14" fill="{sub}">{s}</text>
  </g>
  <g id="Token_Preview_Grid" transform="translate(40,168)">
    <rect x="0" y="0" width="320" height="170" rx="18" fill="{surface}" stroke="{border}"/>
    <rect x="18" y="18" width="284" height="72" rx="12" fill="{primary}"/>
    <text x="18" y="118" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">Electric Violet · {primary}</text>
    <rect x="350" y="0" width="320" height="170" rx="18" fill="{surface}" stroke="{border}"/>
    <rect x="368" y="18" width="284" height="72" rx="12" fill="{secondary}"/>
    <text x="368" y="118" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">Fresh Lime · {secondary}</text>
    <rect x="700" y="0" width="320" height="170" rx="18" fill="{surface}" stroke="{border}"/>
    <rect x="718" y="18" width="284" height="72" rx="12" fill="{accent}"/>
    <text x="718" y="118" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">Warm Coral · {accent}</text>
  </g>
</svg>'''
    body = render_body_layers(kind, primary, secondary, accent, surface, border, ink, sub, t, s)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" fill="none" id="Screen_{slug}_{theme}">
  <rect id="Device_Frame" width="{w}" height="{h}" rx="34" fill="{bg}" stroke="{border}"/>
  <g id="Status_Bar">
    <text x="24" y="28" font-family="Inter, sans-serif" font-size="12" font-weight="700" fill="{ink}">9:41</text>
    <rect x="149" y="11" width="92" height="22" rx="11" fill="#0F0F18"/>
    <text x="318" y="28" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="{ink}">5G · 94%</text>
  </g>
{body}
  <g id="Bottom_Navigation" transform="translate(0,770)">
    <rect width="390" height="74" fill="{surface}" stroke="{border}"/>
    <text x="42" y="44" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="{primary}">Home</text>
    <text x="118" y="44" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="{sub}">Skills</text>
    <text x="195" y="44" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="{sub}">Progress</text>
    <text x="272" y="44" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="{sub}">Rewards</text>
    <text x="348" y="44" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="{sub}">Profile</text>
  </g>
</svg>'''

count = 0
for folder, items in PAGES:
    out_dir = os.path.join(BASE, folder)
    os.makedirs(out_dir, exist_ok=True)
    for slug, title, subtitle, kind in items:
        for theme in ("light", "dark"):
            path = os.path.join(out_dir, f"{slug}_{theme}.svg")
            with open(path, "w", encoding="utf-8") as f:
                f.write(make_svg(slug, title, subtitle, kind, theme))
            count += 1

print(f"Generated {count} tailored Figma-importable SVG artboards across {len(PAGES)} folders.")
