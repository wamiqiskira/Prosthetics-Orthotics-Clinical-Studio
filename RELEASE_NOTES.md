# P&O Clinical Studio — `v1.7.0-beta.1` Release Notes

**Production-signed, Supabase cloud-connected release introducing in-app SHA-256 verified auto-updates, the exact Clinical Spinal Brace Measurement Sheet with all 24 articulated vertebrae, a completely redesigned intact 90° plantigrade orthotic foot for AFO/KAFO/HKAFO/Caliper, and a real 100% offline 664-structure 3D Human Anatomy Atlas (`Charleeh/ecorche` + P&O Ligaments & Tendons) with interactive layer show/hide controls.**

## Download & Integrity
- **APK:** `po-clinical-studio-v1.7.0-beta.1-signed-cloud-release.apk`
- **Size:** `78.23 MB` (`82,034,085` bytes)
- **APK SHA-256:** `cacfb70b5a6ad25f684150781e83d16ac78cfd40714642e2c00f08cccd39c769`
- **Application ID:** `org.poclinicalstudio.app` (`minSdk = 24`, Android 7.0+)
- **Signature Schemes Verified:** **v1 (JAR `META-INF/CERT.RSA`) + v2 + v3**
- **Signer Cert SHA-256:** `c917dcd7579f59e73a7ea03b327ce67d8325d2f08b7d4652c7dc80a42f748f86` *(updates in-place over earlier signed `v1.x` builds!)*

## What's New in `v1.7.0-beta.1`
- **Auto-Check for Updates + SHA-256 Verified In-App Installer:**
  - Silently checks GitHub Releases once per launch when online (and manually via **Settings → Software updates**).
  - Downloads the latest signed APK with live progress, verifies exact byte count and **SHA-256 digest** before launching Android's package installer (automatically deleting corrupted downloads so mobile chunk corruption can never cause `INSTALL_PARSE_FAILED_NO_CERTIFICATES`), and prompts for "Install unknown apps" permission if needed.
- **Exact Clinical Spinal Brace Measurement Sheet (All 24 Articulated Vertebrae):**
  - Replaces the top dissected axial view on TLSO/Scoliosis and LSO/SIO cases with a clean vendor-neutral clinical spinal brace measurement sheet featuring:
    - **Circle (`○`) Circumference | Triangle (`△`) Width | Square (`□`) Height** visual key and **Lordosis `0°` / `15°`** selector.
    - **Anterior Coronal View** with all 24 articulated vertebrae (`C7`, `T1–T12`, `L1–L5`, `Sacrum`, `Coccyx`) and 7 horizontal `○`/`△` levels (`Axilla`, `Nipple Line`, `Xiphoid`, `L. Rib`, `Waist`, `A.S.I.S.`, `Trochanter`).
    - **Lateral Sagittal View** with full S-curve vertebral column, scapula, pelvis/ASIS/pubis/trochanter, gluteal fold, and 11 `□` vertical height tracks referenced to Waist (`Sup. Scapula`, `Inf. Scapula`, `Coccyx`, `Gluteal Fold`, `Sternal Notch`, `Axilla`, `Nipple Line`, `Xiphoid`, `A.S.I.S.`, `Pubis`, `Trochanter`).
    - Live Cobb-angle scoliosis inputs + optional collapsible Transverse Axial Cross-Section.
- **Redesigned Intact 90° Plantigrade Orthotic Foot (AFO / KAFO / HKAFO / Caliper):**
  - Replaced the awkward boxed foot with a seamless L-shaped lateral leg + 90° plantigrade foot contour featuring sculpted heel pad, medial arch, dorsal instep, toes, articulated **talus, calcaneus, tarsals, metatarsals, and phalanges**, cylindrical wireframe stopping cleanly at the ankle mortise, and authentic diagonal **`Heel-instep`** and **`Forefoot (MTH)`** orthotic wraps.
- **Real 664-Structure Offline 3D Human Anatomy Atlas (`Charleeh/ecorche` + Ligaments & Tendons):**
  - Bundles **634 individually named BodyParts3D + Z-Anatomy meshes** (`198` bones, `42` cartilage, `203` superficial muscles, `159` deep muscles) plus **30 bone-anchored P&O clinical Ligaments & Tendons** (`ACL/PCL/MCL/LCL`, `Patellar tendon`, `Achilles tendon`, `ATFL`, `Deltoid`, `Plantar fascia`, `Iliofemoral`, `ALL`, `Supraspinous`, `Glenohumeral`, `UCL/RCL`) rendered **100% offline** via Three.js `v0.186.1`.
  - Tap chips to show/hide **Bones**, **Superficial Muscles**, **Deep Muscles**, **Cartilage**, and **Ligaments & Tendons**; slide **Muscle X-Ray Opacity**; search any structure; tap directly on the 3D body to **Hide / Isolate / Show All**; or switch to **Vector & Pins** mode for quick landmark placement.
  - Full CC BY-SA 4.0 / CC BY 4.0 / MIT attributions documented in `THIRD_PARTY_LICENSES.md` and `Settings → Application & licensing`.

## Verification Summary
- **Secret & Brand Audit:** PASS (`SECRET_HITS=0`, `OTTOBOCK=0`, `BEAGLE=0`, `BADCERT=0`)
- **Static Analysis (`flutter analyze`):** PASS (`No issues found!`)
- **Automated Tests:** PASS (**`102 passed, 0 failed`**)
- **`zipalign -P 16` & `apksigner`:** PASS (`v1=true, v2=true, v3=true`)
- **Release APK Build:** PASS (`78.23 MB`)
