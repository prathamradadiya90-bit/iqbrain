# KnowIQ? — Complete Design System & Prototype Studio

> **Small challenges. Visible progress.**

## What Is Included

1. **Interactive Figma-Style Design Studio (`studio/`)**
   - 12 Figma-style Pages (`PAGE 01 — Brand Identity` through `PAGE 12 — Prototype Flows`)
   - 119 total interactive artboards covering every screen in the 104+ screen inventory (plus `19b`, `25b`, `36b`, `36c`, `38b`), Foundations, Reusable Components, Variant Matrices, 10 Skill-Mechanic Templates, Application Sitemap, and Flows A–J
   - Live **Light Mode** (`#FAF9F5` Warm Cream) & **Dark Mode** (`#171725` Deep Ink)
   - Live **7 Age-Adaptive Modes** (`3–4`, `5–7`, `8–12`, `13–17`, `18–35`, `36–60`, `60+`)
   - Live **Dual Personal Identity** (`Custom Cartoon Avatar` with 9 editable traits + `Profile Photo` with crop zoom & privacy controls)
   - Live **Token Overrides** in the Right Inspector + **Export Editable `.svg` for Figma**
   - Live **Interactive Prototype Runner** supporting **Flows A through J**, free 5-tab navigation, interactive toggles, multi-modal challenges, and 10 switchable achievement share templates

2. **Figma-Importable Editable SVG Artboards (`figma_import_svg/`)**
   - 238 tailored standalone `.svg` files (Light & Dark variants) organized across folders `01_brand_identity/` through `12_prototype_flows/`
   - Drag any `.svg` directly onto a Figma canvas to open editable vector layers, shapes, and text nodes

3. **W3C Design Tokens & Figma Variables (`tokens/`)**
   - `tokens.json` (W3C Design Tokens Format)
   - `figma-variables.json` (Light/Dark & 7 Age-Adaptive variable collections)
   - `design-tokens.css` (CSS custom properties)

4. **Brand Vector Assets (`brand/`)**
   - Primary Light/Dark/Compact/Mono Logos, Adaptive App Icon, and 8-Expression **Quo** Mascot Sheet

5. **Native Figma Builder Plugin (`figma_plugin/`)**
   - In Figma Desktop: `Plugins → Development → Import plugin from manifest…` → select `figma_plugin/manifest.json` to instantiate native Figma Pages, Variables, Component Variants, Auto Layout Frames, and Flow Reactions directly inside a `.fig` document.

## Launching the Studio Locally

```bash
cd /Users/pc/Documents/iqbrain/knowiq_design_system
python3 -m http.server 8123
# Open http://localhost:8123/studio/
```
