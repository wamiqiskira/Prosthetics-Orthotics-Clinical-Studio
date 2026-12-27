# P&O Clinical Studio — `v1.6.0-beta.1` Release Notes

**Production-signed, Supabase cloud-connected release overhauling clinical measurement diagrams to 31 exact technical reference-sheet models (fixing AE single-humerus, HD, KD, Syme's, Partial Foot, Finger/Hand, Upper/Lower Orthotics, and Spinal Orthotics), enforcing strict level-specific 3D bone truncation, and adding a searchable type-ahead Device Bar with custom brace closest-model selection.**

## Download & Integrity
- **APK:** `po-clinical-studio-v1.6.0-beta.1-signed-cloud-release.apk`
- **Size:** `72.95 MB` (`76,498,523` bytes)
- **APK SHA-256:** `2e03a16298c80d13d623498eeb680e6daa0aa31c6ee0f423e4ee1d93eaa4428f`
- **Application ID:** `org.poclinicalstudio.app` (`minSdk = 24`, Android 7.0+)
- **Signature Schemes Verified:** **v1 (JAR `META-INF/CERT.RSA`) + v2 + v3**
- **Signer Cert SHA-256:** `c917dcd7579f59e73a7ea03b327ce67d8325d2f08b7d4652c7dc80a42f748f86` *(updates in-place over earlier signed `v1.x` builds!)*

> **Install tip:** Wait for the full **72.95 MB** download to finish cleanly (or install directly via `adb install -r` over USB if mobile data corrupts any chunk).

## What's New in `v1.6.0-beta.1`
- **31 Exact Clinical Reference-Sheet Models (`ClinicalSheetDiagramPainter`):**
  - **Lower Limb Prosthetics (6):** Hip Disarticulation (HD — pelvis + bony ring + sound leg only), AK, KD, BK, Syme's, Partial Foot.
  - **Upper Limb Prosthetics (7):** Shoulder Disarticulation (SD), **Above Elbow (AE — single humerus only, zero radius/ulna/elbow!)**, Elbow Disarticulation (ED), Below Elbow (BE), Wrist Disarticulation (WD), Partial Hand, Finger / Thumb.
  - **Lower Limb Orthotics (8):** HKAFO, KAFO, Caliper, KO, AFO, SMO, Foot Insoles (FO / UCBL), CTEV Boots & Bar (Denis Browne).
  - **Upper Limb Orthotics (5):** SO / SEWHO, Humeral (HO / Sarmiento), EO / EWHO, WHO / WO, Hand / Finger / Thumb Spica.
  - **Spinal Orthotics (5):** CO (Cervical), CTO, TLSO / Scoliosis (with live Cobb angle + transverse axial view), LSO / SIO (with bony pelvis + transverse axial view), Halo-Vest.
- **Technical Reference-Sheet Visual Style:** Clean high-contrast line-art outlines, dashed-oval **Circumference (Tape)** loops, straight double-ended **Height / Length** arrows, **M-L / A-P Caliper** width arrows, and a built-in **Measurement Key**.
- **Strict 3D Level Truncation:** The 3D Anatomy Studio automatically selects the matching anatomical model and hides absent distal bones/segments (no radius/ulna/hand in AE/ED, no tibia/fibula/foot in AK/KD, no foot in BK/Syme's).
- **Searchable Type-Ahead Device Bar + Custom Brace Picker:** Type to narrow all **99** catalog devices instantly (added Caliper, CTEV Boots & Bar, SIO, Halo-Vest, Humeral/Sarmiento, SEWHO, EWHO, WO). Enter any custom brace name and choose the closest diagram & 3D model from all 31 supported models (persisted offline in `designJson["diagram_family"]`).

## Verification Summary
- **Secret Audit:** PASS (`SECRET_HITS=0`, `OTTOBOCK_LIB_TEST_HITS=0`)
- **Static Analysis (`flutter analyze`):** PASS (`No issues found!`)
- **Automated Tests:** PASS (**`97 passed, 0 failed`**)
- **`zipalign -P 16` & `apksigner`:** PASS (`v1=true, v2=true, v3=true`)
- **Release APK Build:** PASS (`72.95 MB`)
