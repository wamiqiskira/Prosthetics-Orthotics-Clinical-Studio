# Third-Party Open-Source Licenses & Anatomical Asset Attributions

P&O Clinical Studio is released under **GNU AGPL-3.0**. It bundles the following openly licensed third-party assets and libraries for 100% offline clinical operation:

## 1. 3D Human Anatomy Model — Écorché (634 Named Meshes)
- **Bundled files:** `assets/3d/ecorche.meshopt.glb`, `assets/3d/ecorche.structures.json`
- **Source:** [Écorché](https://github.com/Charleeh/ecorche) by Charleeh
- **License:** Creative Commons Attribution-ShareAlike 4.0 International (**CC BY-SA 4.0**) — https://creativecommons.org/licenses/by-sa/4.0/
- **Upstream datasets credited per license:**
  - **BodyParts3D**, © The Database Center for Life Science (DBCLS), licensed under **CC Attribution 4.0 International (CC BY 4.0)** / **CC BY-SA 2.1 Japan** — https://dbarchive.biosciencedbc.jp/en/bodyparts3d/
  - **Z-Anatomy**, the libre 3D atlas of anatomy, by Gauthier Kervyn, licensed under **CC BY-SA 4.0** — https://www.z-anatomy.com/ (https://github.com/Z-Anatomy/The-blend)
- **Usage note:** P&O Clinical Studio renders the unmodified `ecorche.meshopt.glb` figure offline with interactive layer visibility toggles (Bones, Cartilage, Superficial Muscles, Deep Muscles, and an overlay of P&O clinical ligaments/tendons), individual structure hide/isolate controls, and clinical landmark pins. Any redistributed derivatives of the anatomical mesh files must retain attribution and CC BY-SA 4.0 share-alike terms.

## 2. Three.js & Meshoptimizer Decoder (Offline 3D WebGL Renderer)
- **Bundled files:** `assets/3d/three.module.min.js`, `assets/3d/three.core.min.js`, `assets/3d/OrbitControls.js`, `assets/3d/GLTFLoader.js`, `assets/3d/RoomEnvironment.js`, `assets/3d/BufferGeometryUtils.js`, `assets/3d/meshopt_decoder.module.js`
- **Sources:** [Three.js](https://github.com/mrdoob/three.js) (v0.186.1) & [meshoptimizer](https://github.com/zeux/meshoptimizer)
- **License:** **MIT License**

## 3. Uncut Sans Typography
- **Bundled files:** `assets/fonts/UncutSans-*.otf`
- **License:** **SIL Open Font License 1.1 (OFL-1.1)**
