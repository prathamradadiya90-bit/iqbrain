#!/usr/bin/env python3
"""Generate standalone Figma-importable editable SVG artboards for all 12 Pages & 104+ Screens."""
import os
import json
import html

BASE = "/Users/pc/Documents/iqbrain/knowiq_design_system/figma_import_svg"

PAGES = [
    ("01_brand_identity", [
        ("01_primary_logo", "01 · Primary Logo & Lockups", "Brand Identity · Light / Dark / Compact / Mono", True),
        ("02_app_icon", "02 · Adaptive App Icon", "Brand Identity · 1024px Store & Adaptive Masks", True),
        ("03_mascot_expressions", "03 · Quo Mascot (8 Expressions)", "Brand Identity · Welcome, Thinking, Happy, Celebrating, Encouraging, Surprised, Explaining, Resting", True),
    ]),
    ("02_foundations", [
        ("fnd_colors", "Foundations · Color System", "Electric Violet #7055E8 · Fresh Lime #C7F36B · Warm Coral #FF806B · Warm Cream #FAF9F5 · Deep Ink #171725", True),
        ("fnd_typography_spacing", "Foundations · Typography & 4pt Grid", "Plus Jakarta Sans + Inter · 12 Type Roles · 4pt Spacing · Radii & Accessibility", True),
        ("fnd_iconography", "Foundations · 40+ Unified Icons", "24x24 Grid · 2px Stroke · 10 Cognitive Field Icons + Core Navigation", True),
    ]),
    ("03_components", [
        ("cmp_primitives", "Components · Buttons, Inputs & Controls", "Primary, Lime, Secondary, Tertiary, Destructive, FAB, Inputs, Toggles, Rings", True),
        ("cmp_cards_overlays", "Components · Cards, Nav, Modals & Toasts", "Hero Mission Card, Skill Card, Bottom Nav, Toast, Confirmation Dialog", True),
    ]),
    ("04_variants", [
        ("var_states", "Variants · Interactive States Matrix", "Default, Hover, Pressed, Focus, Selected, Disabled, Error, Loading", True),
        ("var_age_adaptive", "Variants · 7 Age-Adaptive Modes", "Ages 3-4, 5-7, 8-12, 13-17, 18-35, 36-60, 60+", True),
    ]),
    ("05_onboarding", [
        ("04_splash", "04 · Splash", "Onboarding · Brand Intro", False),
        ("05_welcome", "05 · Welcome", "Your mind has more to explore.", False),
        ("06_product_intro", "06 · Product Introduction", "Small challenges. Visible progress.", False),
        ("07_age_selection", "07 · Age Selection", "7 Adaptive Bands + Parent Notice", False),
        ("08_interests", "08 · Interests", "Visual Curiosity Cards", False),
        ("09_daily_goal", "09 · Daily Goal", "Healthy 1-3 Minute Default", False),
        ("10_learning_preference", "10 · Learning Preference", "Visual, Number, Word, Memory, Mixed", False),
        ("11_account_creation", "11 · Account Creation", "Email, Apple, Google, Guest + Consent", False),
        ("12_login", "12 · Sign In", "Returning Account Login", False),
        ("13_password_recovery", "13 · Password Recovery", "Calm One-Tap Reset", False),
        ("14_avatar_creation", "14 · Avatar Creation", "Customisable Cartoon Avatar", False),
        ("15_photo_selection", "15 · Photo Selection", "Camera/Gallery + Crop + Privacy", False),
        ("16_baseline_intro", "16 · Starting Snapshot Intro", "Honest Non-Clinical Check-In", False),
        ("17_baseline_question", "17 · Baseline Question", "Visual Pattern Check-In", False),
        ("18_baseline_results", "18 · Baseline Results", "Practice Strengths (Not IQ Score)", False),
        ("19_notification_permission", "19 · Notification Permission", "Value-First Gentle Reminder", False),
        ("20_onboarding_complete", "20 · Onboarding Complete", "Welcome XP & First Mission", False),
    ]),
    ("06_main_app", [
        ("21_home_new", "21 · Home New User", "First-Visit Guided Dashboard", False),
        ("22_home_returning", "22 · Home Returning", "Primary 2-Second Hierarchy Hub", False),
        ("23_daily_mission", "23 · Daily Mission", "Today's 3-Skill Mix Breakdown", False),
        ("24_home_incomplete", "24 · Home Unfinished Workout", "Gentle Resume Prompt", False),
        ("25_home_completed", "25 · Home Goal Complete", "Calm Rest & Bonus Option", False),
        ("26_skills_overview", "26 · Skills Overview", "All 10 Cognitive Practice Fields", False),
        ("27_skill_logical", "27 · Logical Reasoning", "Field 01 · Deductive Logic", False),
        ("28_skill_numerical", "28 · Numerical Reasoning", "Field 02 · Quantitative Sequences", False),
        ("29_skill_pattern", "29 · Pattern Recognition", "Field 03 · Visual Matrix", False),
        ("30_skill_memory", "30 · Working Memory", "Field 04 · Active Span Grid", False),
        ("31_skill_spatial", "31 · Spatial Reasoning", "Field 05 · Mental Rotation", False),
        ("32_skill_verbal", "32 · Verbal Reasoning", "Field 06 · Analogies & Links", False),
        ("33_skill_speed", "33 · Processing Speed", "Field 07 · Calm Visual Scan", False),
        ("34_skill_abstract", "34 · Abstract Reasoning", "Field 08 · Concept Rules", False),
        ("35_skill_auditory", "35 · Auditory Processing", "Field 09 · Tone & Rhythm Recall", False),
        ("36_skill_retrieval", "36 · Long-Term Retrieval", "Field 10 · Semantic Recall", False),
        ("37_skill_history", "37 · Skill History", "Exposure-Aware Anti-Repeat Log", False),
        ("38_recommended_challenge", "38 · Recommended Challenge", "Adaptive Difficulty Match", False),
        ("49_progress_overview", "49 · Progress Overview", "Honest Practice Accuracy & Trends", False),
        ("50_weekly_progress", "50 · Weekly Progress", "7-Day Practice Breakdown", False),
        ("51_monthly_progress", "51 · Monthly Progress", "30-Day Consistency Calendar", False),
        ("52_skill_comparison", "52 · Skill Comparison Radar", "10-Field Practice Coverage", False),
        ("53_activity_history", "53 · Activity History", "Chronological Session Log", False),
        ("54_personal_milestones", "54 · Personal Milestones", "Self-Compared Growth Markers", False),
        ("55_rewards_overview", "55 · Rewards Overview", "XP, Level & Calm Streaks", False),
        ("56_achievement_details", "56 · Achievement Details", "Pattern Explorer Badge", False),
        ("57_xp_celebration", "57 · XP Celebration", "+65 XP Earned", False),
        ("58_level_up", "58 · Level Up", "Reached Level 8", False),
        ("59_streak_milestone", "59 · Streak Milestone", "7-Day Calm Streak", False),
        ("60_weekly_goal_complete", "60 · Weekly Goal Complete", "5/5 Sessions Logged", False),
        ("61_profile_overview", "61 · Profile Overview", "Avatar/Photo & Personal Stats", False),
        ("62_edit_profile", "62 · Edit Profile", "Name, Handle & Identity", False),
        ("63_avatar_editor", "63 · Avatar Editor", "Customisable Cartoon Avatar", False),
        ("64_photo_editor", "64 · Photo Editor", "Crop, Replace, Remove & Privacy", False),
        ("65_personal_goals", "65 · Personal Goals", "Daily & Weekly Targets", False),
        ("66_learning_preferences", "66 · Learning Preferences", "Modalities & Untimed Pacing", False),
    ]),
    ("07_challenges", [
        ("39_workout_intro", "39 · Workout Introduction", "3 Activities · ~2 Minutes", False),
        ("40_challenge_screen", "40 · Challenge Screen", "Clear Prompt & Accessible Choices", False),
        ("41_answer_selected", "41 · Answer Selected", "Pre-Check Confirmation", False),
        ("42_correct_answer", "42 · Correct Answer", "Supportive Positive Feedback", False),
        ("43_incorrect_answer", "43 · Incorrect Answer", "Non-Shaming Learning Moment", False),
        ("44_hint", "44 · Helpful Clue (Hint)", "Guided Hint Without Spoiling", False),
        ("45_explanation", "45 · Solution Breakdown", "Step-by-Step Reasoning", False),
        ("46_workout_complete", "46 · Workout Completion", "Accuracy, Solved & XP Summary", False),
        ("47_personal_best", "47 · Personal Best", "Self-Compared New Record", False),
        ("48_pause_exit", "48 · Challenge Pause & Exit", "Non-Punitive Save & Exit", False),
        ("tpl_interaction_mechanics", "TPL · Matrix, Memory, Rotation & Audio", "Multi-Modal Challenge Library", True),
    ]),
    ("08_sharing", [
        ("67_share_achievement", "67 · Share Achievement Hub", "WhatsApp, IG, FB, LinkedIn, X + Child Lock", False),
        ("68_share_preview", "68 · Share Preview", "Privacy-Safe Card Preview", False),
        ("69_story_9_16", "69 · 9:16 Story Template", "Independent Vertical Story Layout", False),
        ("70_square_1_1", "70 · 1:1 Square Template", "Independent Square Feed Layout", False),
        ("71_portrait_4_5", "71 · 4:5 Portrait Template", "Independent Portrait Feed Layout", False),
        ("72_weekly_report", "72 · Weekly Report", "Weekly Consistency Summary", False),
        ("73_monthly_report", "73 · Monthly Report", "Monthly Practice Recap", False),
    ]),
    ("09_settings_family", [
        ("74_settings_overview", "74 · Settings Overview", "Complete Architecture (A-K)", False),
        ("75_appearance", "75 · Appearance", "Light Warm Cream vs Dark Deep Ink", False),
        ("76_dark_mode", "76 · Dark Mode Showcase", "Elevated #202033 Surfaces", False),
        ("77_language", "77 · Language", "Multi-Language Selector", False),
        ("78_notifications", "78 · Notifications & Reminders", "Quiet Hours & Guilt-Free Nudges", False),
        ("79_accessibility", "79 · Accessibility", "Text Size, Contrast, Motion, Audio", False),
        ("80_privacy", "80 · Privacy", "Local-First & Child Safe", False),
        ("81_security", "81 · Security", "2FA & Passkey Controls", False),
        ("82_help", "82 · Help & Support", "Guides & Contact", False),
        ("83_about", "83 · About KnowIQ?", "Honest Non-Clinical Mission", False),
        ("84_parent_dashboard", "84 · Parent Dashboard", "Family & Screen-Time Hub", False),
        ("85_child_profile", "85 · Child Profile", "Private-by-Default Child Mode", False),
        ("86_parent_consent", "86 · Parent Consent Gate", "Math Gate Verification", False),
        ("87_family_settings", "87 · Family Settings", "Time Caps & Social Lock", False),
        ("88_child_summary", "88 · Child Progress Summary", "Gentle Weekly Recap", False),
    ]),
    ("10_premium_coach", [
        ("89_free_vs_premium", "89 · Free vs Premium", "Transparent Plan Comparison", False),
        ("90_upgrade", "90 · Upgrade Checkout", "Clear Annual & Monthly Terms", False),
        ("91_subscription_confirmed", "91 · Subscription Confirmed", "Honest Receipt & Welcome", False),
        ("92_manage_subscription", "92 · Manage Subscription", "1-Tap Cancel Anytime", False),
        ("93_coach_intro", "93 · AI Brain Coach Intro", "Non-Diagnostic Learning Guide", False),
        ("94_coach_conversation", "94 · Coach Conversation", "Interactive Reasoning Q&A", False),
        ("95_coach_explanation", "95 · Coach Explanation", "Simpler Analogy Breakdown", False),
        ("96_coach_practice", "96 · Recommended Practice", "Targeted Follow-Up Set", False),
    ]),
    ("11_system_states", [
        ("97_loading", "97 · Loading State", "Preparing Unseen Challenges", False),
        ("98_empty", "98 · Empty State", "First Workout Prompt", False),
        ("99_error", "99 · Error State", "Calm Retry & Data Safety", False),
        ("100_offline", "100 · Offline State", "Cached Offline Pack Ready", False),
        ("101_success", "101 · Success State", "Saved & Shared Confirmation", False),
        ("102_confirm_dialog", "102 · Confirmation Dialog", "Clear Destructive Safeguard", False),
        ("103_permission_denied", "103 · Permission Denied", "Visual Fallback Available", False),
        ("104_session_interrupted", "104 · Session Interrupted", "Progress Safely Preserved", False),
    ]),
    ("12_prototype_flows", [
        ("sitemap_modules", "Application Sitemap (Modules A-P)", "Complete Information Architecture", True),
        ("flows_a_to_j", "Connected Prototype Flows (A-J)", "End-to-End Interactive Journeys", True),
    ]),
]

def make_svg(slug, title, subtitle, is_wide, theme="light"):
    w = 1120 if is_wide else 390
    h = 680 if is_wide else 844
    dark = theme == "dark"
    bg = "#171725" if dark else "#FAF9F5"
    surface = "#202033" if dark else "#FFFFFF"
    border = "#343452" if dark else "#E4E1D6"
    ink = "#F7F6F2" if dark else "#171725"
    sub = "#B8B7CC" if dark else "#52526B"
    primary = "#8D75FF" if dark else "#7055E8"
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
    <rect x="368" y="18" width="284" height="72" rx="12" fill="#C7F36B"/>
    <text x="368" y="118" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">Fresh Lime · #C7F36B</text>
    <rect x="700" y="0" width="320" height="170" rx="18" fill="{surface}" stroke="{border}"/>
    <rect x="718" y="18" width="284" height="72" rx="12" fill="#FF806B"/>
    <text x="718" y="118" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">Warm Coral · #FF806B</text>
  </g>
</svg>'''
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" fill="none" id="Screen_{slug}_{theme}">
  <rect id="Device_Frame" width="{w}" height="{h}" rx="34" fill="{bg}" stroke="{border}"/>
  <g id="Status_Bar">
    <text x="24" y="28" font-family="Inter, sans-serif" font-size="12" font-weight="700" fill="{ink}">9:41</text>
    <rect x="149" y="11" width="92" height="22" rx="11" fill="#0F0F18"/>
    <text x="318" y="28" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="{ink}">5G · 94%</text>
  </g>
  <g id="Header_Group" transform="translate(20,60)">
    <rect width="122" height="26" rx="13" fill="{primary}" fill-opacity="0.15"/>
    <text x="12" y="17" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="{primary}">KnowIQ? · {theme.upper()}</text>
    <text id="Screen_Title" x="0" y="56" font-family="Plus Jakarta Sans, Inter, sans-serif" font-size="22" font-weight="800" fill="{ink}">{t}</text>
    <text id="Screen_Meta" x="0" y="80" font-family="Inter, sans-serif" font-size="12" fill="{sub}">{s}</text>
  </g>
  <g id="Hero_Module" transform="translate(20,164)">
    <rect width="350" height="190" rx="22" fill="{primary}"/>
    <rect x="18" y="18" width="132" height="26" rx="13" fill="#C7F36B"/>
    <text x="30" y="35" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="#171725">Daily Mission · 2m</text>
    <text x="18" y="78" font-family="Plus Jakarta Sans, sans-serif" font-size="20" font-weight="800" fill="#FFFFFF">{t}</text>
    <text x="18" y="102" font-family="Inter, sans-serif" font-size="12" fill="#EAE5FF">{s}</text>
    <rect id="Primary_CTA" x="18" y="128" width="314" height="46" rx="15" fill="#C7F36B"/>
    <text x="175" y="156" text-anchor="middle" font-family="Inter, sans-serif" font-size="14" font-weight="800" fill="#171725">Continue</text>
  </g>
  <g id="Secondary_Card" transform="translate(20,374)">
    <rect width="350" height="150" rx="18" fill="{surface}" stroke="{border}"/>
    <text x="18" y="34" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="{ink}">Small challenges. Visible progress.</text>
    <text x="18" y="56" font-family="Inter, sans-serif" font-size="12" fill="{sub}">Editable layered vector artboard for Figma.</text>
    <rect x="18" y="80" width="314" height="8" rx="4" fill="{border}"/>
    <rect x="18" y="80" width="224" height="8" rx="4" fill="{primary}"/>
    <rect x="18" y="106" width="118" height="26" rx="13" fill="#FF806B" fill-opacity="0.18"/>
    <text x="32" y="123" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="#FF806B">6-Day Habit</text>
  </g>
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
    for slug, title, subtitle, is_wide in items:
        for theme in ("light", "dark"):
            path = os.path.join(out_dir, f"{slug}_{theme}.svg")
            with open(path, "w", encoding="utf-8") as f:
                f.write(make_svg(slug, title, subtitle, is_wide, theme))
            count += 1

print(f"Generated {count} Figma-importable SVG artboards across {len(PAGES)} folders.")
