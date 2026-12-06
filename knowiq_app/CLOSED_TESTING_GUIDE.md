# Closed Testing Guide — KnowIQ? (`com.knowiq.knowiq_app`)

**Applicability:** Personal Google Play developer accounts created after November 13, 2023 require **at least 12 testers opted in continuously for at least 14 consecutive days** before applying for Production access. Verify exact account status in Play Console before testing.

---

## 1. Tester Installation Instructions
1. Join the closed testing track via the Google Play opt-in link shared by the developer.
2. Install **KnowIQ?** from Google Play on an Android device running **Android 7.0 (API 24) or higher** (recommended: include Android 15/16 devices).
3. Keep the app installed and test normally over the 14-day period without leaving the testing program.

## 2. Feature & Edge-Case Verification Checklist
- [ ] **Onboarding & Age Selection:** Complete onboarding and verify age-appropriate behavior (`<13` private mode, `13+` standard).
- [ ] **All Exercise Formats:** Complete exercises across Matrix Pattern, Number Series (tap + typing toggle), Reverse Sequence Builder (Undo/Reset), Matching Pairs (1-to-1 links), Symbol Hunt, Tactile Rotate, and Word Typing.
- [ ] **Session Interruption & Back Press:** Press Android Back mid-session and resume cleanly.
- [ ] **Mistake Review:** Miss a question intentionally, inspect explanation in **Growth → Review & Practice Mistakes**, and complete equivalent variations.
- [ ] **Accessibility:** Test Dark Mode, Big Text / system `200%` font scale, and TalkBack navigation.
- [ ] **Offline Mode:** Enable Airplane Mode and verify full practice works without network access.
- [ ] **Local Data Reset:** Test **Me → Reset All Data** and confirm clean reset.

## 3. Bug Report Template
- **Device Model & Android OS Version:**
- **Screen / Tab:**
- **Steps to Reproduce:**
- **Expected vs. Actual Behavior:**
- **Screenshot / Screen Recording:**
