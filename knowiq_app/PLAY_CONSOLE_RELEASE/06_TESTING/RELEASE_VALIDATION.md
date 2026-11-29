# Release Build & Packaging Validation — KnowIQ?

**Validation Date:** 29 November 2026  
**Package Name:** `com.knowiq.knowiq_app`  
**Version:** `1.0.0` (`versionCode = 2`)  
**SDK Matrix:** `minSdk = 24` • `compileSdk = 36` • `targetSdk = 36` (Android 16)

---

## 1. Bundle & APK Validation Summary
| Check | Outcome | Status |
|---|---|---|
| Manifest Identity & Version (`processReleaseManifest/AndroidManifest.xml`) | `package="com.knowiq.knowiq_app"`, `android:versionCode="2"`, `android:versionName="1.0.0"`, `minSdkVersion="24"`, `targetSdkVersion="36"` | **PASS** |
| Release Code Shrinking & Resource Shrinking | `isMinifyEnabled = true`, `isShrinkResources = true`, `proguard-rules.pro` verified | **PASS** |
| Multi-ABI Native Libraries inside `.aab` | Verified `arm64-v8a`, `armeabi-v7a`, `x86_64` (`libapp.so`, `libflutter.so`, `libdartjni.so`, `libdatastore_shared_counter.so`) | **PASS** |
| Launcher Mipmap Icons inside `.aab` | Verified all 5 densities (`mdpi`..`xxxhdpi`) using brand logo asset (`neon_brainbulb_logo.png`) | **FIXED** |
| Backup & Cloud Extraction Controls | `android:allowBackup="false"`, `DELAY_APP_MEASUREMENT_INIT = true`, zero dangerous permissions | **PASS** |
| Native Debug Symbol Stripping (`bundleRelease` CLI step) | Gradle generated valid `app-release.aab` (`59,358,109` bytes), though Flutter CLI emitted `"Release app bundle failed to strip debug symbols from native libraries"` (Gradle `ndk.debugSymbolLevel` unset & NDK toolchain check) | **MANUAL ACTION REQUIRED** |
| Release Keystore Signature Verification | Inspected `.aab` `META-INF`: `ANDROIDD.SF` / `ANDROIDD.RSA` (Debug fallback certificate because `android/key.properties` does not exist on build host) | **MANUAL ACTION REQUIRED** *(Blocked for Play upload until signed with private upload `.jks`)* |
| Production AdMob ID Injection | Manifest & Dart code currently resolve Google Test IDs cleanly via fallback because `admobAppId` & `--dart-define=ADMOB_*` were omitted for safe sandbox verification | **MANUAL ACTION REQUIRED** |

---

## 2. Store Graphics Validation
| Asset | Specification Verified | Status |
|---|---|---|
| `03_GRAPHICS/app-icon-512.png` | `512 × 512` px, `RGBA` (32-bit PNG with alpha), `295,427` bytes (`<= 1 MB`) | **PASS** |
| `03_GRAPHICS/feature-graphic-1024x500.png` | `1024 × 500` px, `RGB` (24-bit PNG, zero alpha channel), `94,225` bytes | **PASS** |
| `03_GRAPHICS/screenshots/` (`01`..`06`) | 6 genuine UI captures (`540 × 960` px, `9:16` portrait PNGs, `<= 8 MB` each) from live app (`Age Gate`, `Baseline`, `Home`, `Train`, `Spatial Rotation`, `Growth`) | **PASS** |
