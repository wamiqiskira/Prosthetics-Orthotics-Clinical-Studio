# Development Status — P&O Clinical Studio

_Last updated: 2026-12-29 (**`v1.7.0-beta.1` — Auto-Update with SHA-256 Verification, Exact Spinal Brace Sheet, Redesigned Orthotic Foot & 664-Structure Offline 3D Anatomy Atlas**)_

## Completed Phases & Milestones
- **Phase 0–13 (`v1.0.0-rc.1`, `49ca577`):** Full 39-table Drift SQLite + PostgreSQL DDL/RLS/Storage/RPC backend, Patient Management, Cases & Device Library (11 categories, 91 devices), Measurement Engine & 25 `DRAFT` templates, Clinical Docs, Photography & 11-tool Vector Annotation, 3D Anatomy Studio, Auth, 9-step Sync Engine, AI Voice Assistant, Fabrication & Fitting (6 tabs), Offline PDF Reports (13 templates).
- **SIWC Update (`v1.0.0-rc.2`, `69b64b5`):** Bring Your Own ChatGPT (`Sign in with ChatGPT`) OAuth 2.0 + PKCE (`S256`) token sharing.
- **UX Redesign (`v1.1.0-beta.1`–`beta.3`):** Notes-style Home, Unified Single-Page Record, anatomical 1-inch circumferential + longitudinal diagrams (all 5 P&O families), 4-sheet rough clinic paper diagram notebook, 3D Wireframe + active 1-inch ruler, printable PDF 1-inch chart + multi-sheet vector sketches, 7 SQLite indexes.
- **Supabase Cloud Live & Production Signing (`v1.1.0-beta.4`–`beta.5`):** 41 RLS tables, 89 public policies, 4 storage policies, 3 private buckets, `on_auth_user_created` bootstrap trigger, gitignored `android/key.properties` signing (`upload` keystore).
- **Theme Revamp, Diagram Fix & Inline Examination (`v1.2.0-beta.1`):** Fixed collapsed `0px` phone longitudinal diagram, bundled offline **Uncut Sans** (SIL OFL) font and revamped light/dark theme, added inline **Examination dropdowns** (`General` 11, `Prosthetic` 8, `Orthotic` 8), sticky **`Examination`** jump chip, **`Add examination`** / **`Add clinical history`** buttons, and expanded inline Clinical History persistence.
- **Open-Source SIWC Dynamic Registration (`v1.2.0-beta.2`):** Removed placeholder custom scheme; added `http://127.0.0.1:<port>/auth/callback` loopback server, `dynamic_agent_client` + persistent `ext_agent_host_id`, loopback-only Android `network_security_config.xml`, `/v1/models` auto-discovery, and streaming `POST /v1/responses` (`store: false`, `stream: true`).
- **First-Open Sign in with Google & Welcome Gate (`v1.3.0-beta.1`):** Extracted reusable `OAuthLoopbackServer`, added Supabase Google OAuth PKCE (`s256`), MindOverMeter-styled `/welcome` onboarding gate (with email sign-in & offline continue), and `Continue with Google` on `Settings → Account & Cloud Access`.
- **Resilient OAuth, Native Google Branding, Natural Bones & Vendor-Neutral Naming (`v1.4.0-beta.1`):**
  - Added RFC 8484 DoH fallback (`DohResolver` / `ResilientHttpClient`) + transient connection retry backoff + strict TLS SNI verification across Supabase Auth, Sync, and ChatGPT SIWC.
  - Added `ensureAppForegroundForOAuth` (Chrome Custom Tabs auto-dismiss + foreground resume wait) and high-contrast dark-mode error banners.
  - Added `google_sign_in` (`6.3.0`), `GOOGLE_WEB_CLIENT_ID` support, and `signInWithGoogleIdToken` (`grant_type=id_token`).
  - Built shared `anatomical_bone_renderer.dart` and upgraded all 5 2D diagram families + all 8 3D Anatomy Studio models with anisotropic contours, sculpted osteological bones, cartilage accents, and 3-way view selector (`Tissue + Bones` / `Skeleton` / `Wireframe`).
  - Removed all third-party company-name references across `lib/` and `test/` (`0` hits).

- **Native Android Google Sign-In Active (`v1.4.0-beta.2`):**
  - Rebuilt with build-time `--dart-define=GOOGLE_WEB_CLIENT_ID=...` (never committed to git) so Android opens the native **`P&O Clinical Studio`** account sheet directly via Supabase `grant_type=id_token`.
  - Clears cached Google session before `signIn()` so the picker always displays; surfaces Supabase auth errors directly instead of silently falling back to browser PKCE.
- **ChatGPT SIWC `invalid_grant` Fix & `@siwc/local` DevKit Alignment (`v1.4.0-beta.3`):**
  - Removed connection retries from single-use `authorization_code` POST and added DNS pre-warming for `auth.openai.com`.
  - Added loopback `state` validation (`400` without closing listener), `Cache-Control: no-store`, `Referrer-Policy: no-referrer`, and `history.replaceState(null, "", "/auth/complete")`.
  - Aligned PKCE verifier length (`32` bytes), defaulted `sendHostId: false`, saved issued `client_id` before token exchange, explicitly form-encoded bodies, omitted `text.format` on `/v1/responses` with fence stripping, added `Reset registration`, and upgraded error banners.
- **Immediate `0ms` ChatGPT SIWC Exchange & Zero-Secret Diagnostics (`v1.4.0-beta.4`):**
  - Fires the single-use `authorization_code` POST immediately upon loopback callback receipt (no Custom Tabs foreground wait blocking fresh codes); retries once after waiting for foreground ONLY on pre-connect socket/DNS failures (`response == null`).
  - Added duplicate-tap guard (`_isConnectingChatGpt`), loopback metadata (`scope`, `queryKeys`, `receivedAt`), safe zero-secret `Diag:` error summaries, and real-`HttpServer` + `ResilientHttpClient` wire-byte tests.
- **Custom Job Numbers, Intact Orthotic Diagrams, Transverse Spine & Scoliosis, Upper Limb Overhaul (`v1.5.0-beta.1`):**
  - Added optional custom clinic job number toggle on Case Form and Unified Record Sheet with clinic uniqueness validation and audit history.
  - Upgraded to 9 device-specific `DiagramFamily` profiles (intact feet/hands on orthotics, scoped spans for AFO/KO/KAFO/HKAFO/Upper Limb Orthosis, named clinical landmarks).
  - Added `TransverseSpinalDiagramPainter` (4 axial levels + AP/ML/Circ + derotation vectors), coronal Cobb-angle spine curve, scoliosis parameters (`deg`/`score` lossless storage), overhauled 2D/3D upper limb & spine models, and `AnatomyCameraPreset.transverse` with auto model selection.
  - Added `scripts/export_patients_csv.ps1` and gitignored `exports/` + `patients_export_*.csv`.

- **APK v1+v2+v3 Signing & Clinical Color Scheme Revamp (`v1.5.0-beta.2`):**
  - Enabled `enableV1Signing = true`, `enableV2Signing = true`, and `enableV3Signing = true` on `signingConfigs.release` (same `upload` keystore) — verified `v1=true` (`--min-sdk-version 21`), `v2=true`, `v3=true`, and `zipalign` clean.
  - Upgraded `AppColors` / `AppTheme` to **Crisp Alabaster & Surgical Teal (light)** / **Obsidian Slate & Luminous Teal (dark)**, added AA-contrast brightness-aware semantic helpers (`successFor`/`warningFor`/`dangerFor`/`infoFor`), migrated all 20 screens/widgets, harmonized 2D/3D anatomical diagrams + pill inputs + loopback HTML card, and added `test/theme/app_colors_contrast_test.dart`.

- **31 Reference-Sheet Models, Strict 3D Truncation & Searchable Custom Device Bar (`v1.6.0-beta.1`):**
  - Expanded catalog from 91 to **99 devices** (added Caliper, CTEV Boots & Bar, SIO, Halo-Vest, Humeral/Sarmiento, SEWHO, EWHO, WO).
  - Upgraded `DiagramFamily` to **31** distinct clinical measurement models with `ClinicalSheetDiagramPainter` matching all 5 reference sheets (clean line-art, dashed circumference loops, dimension arrows, calipers, Measurement Key).
  - Fixed AE/ED/Humeral to render a **single humerus bone only** (`drawHorizontalSingleHumerus`) and added `AnatomyLevelFilter` so 3D Anatomy Studio strictly hides absent distal bones/segments (zero radius/ulna in AE/ED, zero tibia/fibula in AK/KD, zero foot in BK/Syme's).
  - Added `SearchableDeviceField` + `showClinicalModelPickerSheet` on both `ClinicalRecordSheetScreen` and `CaseFormScreen` so clinicians can search as they type or enter any custom brace name and choose the closest diagram & 3D model (`designJson["diagram_family"]`).
- **Auto-Update, Exact Spinal Brace Sheet, Redesigned Orthotic Foot & 664-Structure Offline 3D Atlas (`v1.7.0-beta.1`):**
  - Added GitHub Releases auto-update checker (`app_update_service.dart`, `MainActivity.kt`, `FileProvider`) with exact byte-size + SHA-256 verification before launching Android Package Installer, wired into `DashboardScreen` banner and `SettingsScreen`.
  - Built vendor-neutral `SpinalBraceSheetWidget` + `SpinalBraceSheetPainter` with Circle (`○`) / Triangle (`△`) / Square (`□`) key, Lordosis `0°`/`15°`, Anterior Coronal (7 levels) + Lateral Sagittal (11 Waist-referenced heights), and **all 24 individually articulated vertebrae (`C7`, `T1–T12`, `L1–L5`, `Sacrum`, `Coccyx`)**, replacing the top axial dissected view on TLSO/LSO/SIO cases.
  - Redesigned the intact 90° plantigrade orthotic foot (`anatomical_bone_renderer.dart`, `anatomical_diagram_painter.dart`) for AFO/KAFO/HKAFO/Caliper with seamless L-shaped leg+foot contour, articulated talus/calcaneus/tarsals/metatarsals/phalanges, and diagonal `Heel-instep` / `Forefoot (MTH)` wraps.
  - Vendored **`Charleeh/ecorche`** (`ecorche.meshopt.glb` 634 individual meshes, CC BY-SA 4.0) + **30 bone-anchored P&O Ligaments & Tendons** rendered 100% offline via Three.js `v0.186.1` in `webview_flutter` over `127.0.0.1` loopback (`local_anatomy_asset_server.dart`, `ecorche_3d_atlas_view.dart`, `assets/3d/viewer.html`, `THIRD_PARTY_LICENSES.md`) with interactive **Bones / Superficial Muscles / Deep Muscles / Cartilage / Ligaments & Tendons** show/hide toggles, Muscle X-Ray opacity slider, 664-structure search, and tap-to-Hide/Isolate.

## Final Verification Results (`v1.7.0-beta.1`)
| Check | Result |
| --- | --- |
| Secret & brand scan (`lib/`, `test/`, `android/app/src/`) | **PASS** — `0` secrets, `0` vendor names, `0` TLS bypasses |
| `flutter analyze` | **PASS** — `No issues found!` |
| `flutter test --timeout 30s -r expanded` | **PASS** — **`102 passed, 0 failed`** |
| `zipalign -P 16 -c -v 4` | **PASS** — `Verification successful` |
| `apksigner.bat verify --verbose --min-sdk-version 21` | **PASS** — **`v1=true, v2=true, v3=true`** (`c917dcd7...f86`) |
| `flutter build apk --release` (signed cloud + native Google + offline 3D atlas) | **PASS** — **`78.23 MB`** (`82,034,085` bytes) |
| Signed Cloud APK SHA-256 | `cacfb70b5a6ad25f684150781e83d16ac78cfd40714642e2c00f08cccd39c769` |
| Signing Cert SHA-256 (public) | `c917dcd7579f59e73a7ea03b327ce67d8325d2f08b7d4652c7dc80a42f748f86` |
