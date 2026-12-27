# P&O Clinical Studio — `v1.5.0-beta.1` Release Notes

**Production-signed, Supabase cloud-connected release implementing major prosthetist & clinician feedback: optional custom clinic job numbers, 9 device-specific orthotic/prosthetic measurement profiles with intact feet & hands on orthotics, transverse-plane back-brace & live scoliosis Cobb-angle assessment, and overhauled 2D/3D upper limb and spine models.**

## Download & Integrity
- **APK:** `po-clinical-studio-v1.5.0-beta.1-signed-cloud-release.apk`
- **Size:** `72.63 MB` (`76,160,301` bytes)
- **APK SHA-256:** `d8ef85ae92f4801102dbf3e001a1096b080e8ccf99e6ff58a647cbb0611bbdf6`
- **Application ID:** `org.poclinicalstudio.app` (`minSdk = 24`, Android 7.0+)
- **Signer Cert SHA-256:** `c917dcd7579f59e73a7ea03b327ce67d8325d2f08b7d4652c7dc80a42f748f86` *(updates in-place over `v1.4.0-beta.4`!)*

## What's New in `v1.5.0-beta.1`
- **Custom Clinic Job Numbers (with Auto Default):** Auto-generated `PO-YYYY-NNNNNN-NN` remains default, with a one-tap **`Custom job #`** / **`Use auto`** toggle button on both the Unified Record sheet and Case Form. Validates uniqueness within the clinic and logs edits to the audit trail.
- **Intact Feet & Hands on All Orthotics + Device-Specific Spans:**
  - **AFO / FO / SMO:** Intact lower leg & plantigrade foot; span from `2cm < Fib head` to floor with named landmarks (`Max calf`, `Supramalleolar`, `Across malleoli`, `Heel-instep`, `Forefoot (MTH)`).
  - **KO (Knee):** Continuous open limb from `+6" Thigh` to `-6" Calf` centered at patella (with intact standing foot in longitudinal view).
  - **KAFO:** Intact limb from **Ischial tuberosity** down to intact foot, with **`Across ischial tuberosity ML`**, knee ML, malleoli ML, and foot length.
  - **HKAFO / Hip:** Intact pelvis + hip + full leg + intact foot from **Waist / Iliac crest** down to floor.
  - **Upper Limb Orthosis (WHO/EO/SO):** Natural arm + forearm + **intact articulated hand & fingers**.
- **Transverse-Plane Back Brace & Scoliosis Assessment:**
  - True axial (**Transverse Plane**) cross-sections across 4 levels (`Axilla / Chest`, `Xiphoid`, `Waist`, `Pelvis / Trochanter`) with AP/ML calipers, circumference ring, posterior vertebral body/spinal canal, ribs/iliac crests, and 3-point derotation vectors.
  - Live coronal spine **Cobb angle** curve visualization + scoliosis clinical metrics (`Primary/Secondary Cobb (°)`, `ATR / Scoliometer (°)`, `C7 coronal shift`, `Thoracic kyphosis (°)`, `Risser sign (0-5)`).
  - Angles (`°`) and scores now persist losslessly without unit conversion to `mm`.
- **Overhauled 2D & 3D Upper Limb & Spine Anatomy:**
  - Realistic sloped trapezius/shoulders, S-curved clavicles, scapula blade, carrying-angle arms, palm, abducted thumb, and 4 articulated fingers (replacing rectangular slabs).
  - Natural sagittal S-curve spine with 14 vertebrae + spinous processes, 10 paired curved ribs, sternum, sacrum, iliac crests, and greater trochanters.
  - New 1-tap **`Transverse`** 3D camera preset with `Ant` / `Post` / `R` / `L` axis guides and automatic 3D model selection from case type.
- **Included Repository Utility:** `scripts/export_patients_csv.ps1` exports all synced patients across clinics/users to a UTF-8 Excel-ready CSV (`exports/` gitignored).

## Verification Summary
- **Secret Audit:** PASS (`SECRET_HITS=0`, `OTTOBOCK_LIB_TEST_HITS=0`, zero client IDs in tracked files)
- **Static Analysis (`flutter analyze`):** PASS (`No issues found!`)
- **Automated Tests:** PASS (**`93 passed, 0 failed`**)
- **APK Signature (`apksigner.bat`):** PASS (`upload` keystore verified)
- **Release APK Build:** PASS (`72.63 MB`)
