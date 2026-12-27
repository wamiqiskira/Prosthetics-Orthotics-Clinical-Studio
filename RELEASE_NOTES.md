# P&O Clinical Studio — `v1.5.0-beta.2` Release Notes

**Production-signed, Supabase cloud-connected release enabling full v1+v2+v3 APK signing compatibility (fixing `"certificates missing"` install errors on strict OEM installers) and introducing a revamped Crisp Alabaster / Obsidian Slate & Surgical Teal clinical color scheme with WCAG AA contrast.**

## Download & Integrity
- **APK:** `po-clinical-studio-v1.5.0-beta.2-signed-cloud-release.apk`
- **Size:** `72.66 MB` (`76,186,739` bytes)
- **APK SHA-256:** `417a94298222dc24878c211b7197a82eadb720f774e560c56cce423a3c5471e3`
- **Application ID:** `org.poclinicalstudio.app` (`minSdk = 24`, Android 7.0+)
- **Signature Schemes Verified:** **v1 (JAR `META-INF/CERT.RSA`) + v2 + v3**
- **Signer Cert SHA-256:** `c917dcd7579f59e73a7ea03b327ce67d8325d2f08b7d4652c7dc80a42f748f86` *(updates in-place over earlier signed `v1.x` builds!)*

> **Install tip:** Wait for the full **72.66 MB** download to finish completely in Chrome/Files before tapping **Install** — an interrupted download can cause Android to report `"certificates missing"`.

## What's New in `v1.5.0-beta.2`
- **Full APK Signature Compatibility (`v1 + v2 + v3`):** Explicitly enabled `enableV1Signing`, `enableV2Signing`, and `enableV3Signing` with the same `upload` release keystore so every Android 7–16 package installer and OEM file manager verifies certificates cleanly.
- **Clinical Color Scheme Revamp:**
  - **Light Mode (Crisp Alabaster & Surgical Teal):** Clean `#F6F8FA` canvas, pure `#FFFFFF` cards, `#EDF2F7` soft pills, deep surgical teal `#0D6E6E` primary, steel blue `#1E5F8A` secondary.
  - **Dark Mode (Obsidian Slate & Luminous Teal):** Clean `#0B1118` canvas, `#131C26` cards, `#1C2836` elevated inputs/pills, luminous surgical teal `#2DD4BF` primary, sky blue `#60A5FA` secondary.
- **High-Contrast Adaptive Status Alerts:** Dedicated AA-contrast dark-mode semantic shades (`successFor`, `warningFor`, `dangerFor`, `infoFor`) across AI consent banners, allergy alerts, sync/offline pills, case badges, and templates.
- **Harmonized Diagrams & 3D Anatomy:** Measurement pill inputs now use theme surface tokens (no more clashing blue pills), dark-mode soft-tissue renders in cool clinical slate so warm ivory bones pop cleanly, and transverse/3D axis accents match surgical teal.
- **Automated WCAG AA Contrast Tests:** Added `test/theme/app_colors_contrast_test.dart` enforcing `>= 4.5:1` contrast across text, controls, and semantic states.

## Verification Summary
- **Secret Audit:** PASS (`SECRET_HITS=0`, `OTTOBOCK_LIB_TEST_HITS=0`)
- **Static Analysis (`flutter analyze`):** PASS (`No issues found!`)
- **Automated Tests:** PASS (**`96 passed, 0 failed`**)
- **`zipalign` & `apksigner`:** PASS (`v1=true` with `--min-sdk-version 21`, `v2=true`, `v3=true`)
- **Release APK Build:** PASS (`72.66 MB`)
