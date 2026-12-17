# AI Video Studio — Reusable Style Guide Template (Hinglish Notes)

> Apne friend ke brand ya client ke hisaab se `@YOUR_HANDLE` aur accent colors edit karo, baaki technical rules (safe zones, captions, audio loudness) locked rakho.

---

## 1. Core Philosophy & Framing
- **Voice & Pacing:** Natural `1.0x` speaking speed (`speed: 1`). Tight, silence-aligned cuts: camera flips, awkward pauses, false starts, aur `"uh"`/`"um"` fillers hatao, lekin emphasis pauses preserve karo.
- **Strict Symmetry & Safe Zones (`1080x1920` Vertical Reels/Shorts):**
  - Safe Margins: `top: 220px`, `bottom: 420px`, `left: 60px`, `right: 140px`
  - Center-axis alignment (`x = 540`, content width `800px`) taaki Instagram ki right rail (Like/Comment/Share) aur bottom caption/UI overlay kuch cover na kare.
- **Wide Rounded Speaker PiP:** `860x620`, `borderRadius: 32` (`x: 110, y: 1090`) — chhote circle ki jagah wide frame taaki face aur expressions clear rahein.
- **Pure Dark Obsidian + Dot-Grid Canvas:**
  - Elevated smoky graphite-charcoal radial gradient: `#2B2A32` (center) -> `#201F26` (mid) -> `#18171D` (edge) — kabhi crushed `#000000` ya white theme mat use karo.
  - Subtle `34px` dot-matrix grid overlay + crisp Dark Liquid Glass cards.

## 2. Caption Typography & Glow System (Background-Free)
- **NO Caption Box:** Subtitles ke peeche black/colored pill box mat lagao. Sirf clean text + soft radial glow.
- **2-5 Word Clause Blocks:**
  - Base text: `#FFFFFF` crisp white
  - Punch / Metric highlight: `#FFE84D` Gold
  - Warning / Mistake / Loss words: `#FF6B6B` Coral-Red
  - Win / Pass / Profit target: `#34D399` Emerald Mint
- **Locked Font Stack:**
  - Display / UI: `Space Grotesk`, `Inter`
  - Editorial Italic Accent: `Instrument Serif`, `Playfair Display`
  - Numbers / Timestamps / Mono Badges: `JetBrains Mono`, `IBM Plex Mono`

## 3. Audio Mix & Mastering Targets
- **Integrated Loudness:** `-14.0 LUFS` (`±0.5 LU`)
- **True Peak:** `<= -1.5 dBTP` (strictly below `-1.0 dBTP`)
- **Codec:** AAC Stereo, `48000 Hz`, `192k`
- **BGM & SFX:** Vocal-free instrumental BGM ducked neatly under speech + tactile `.wav` SFX sparingly (whoosh, keycap click, pop, success spark).

## 4. Technical Rendering Guardrails (Must Follow!)
- Pre-normalize variable framerate / HEVC / H.264 B-frame clips into **All-I CFR 30fps** (`-fps_mode cfr -r 30 -g 1 -bf 0`) before Remotion `<OffthreadVideo>` rendering.
- Avoid heavy `backdrop-filter: blur()` + multi-layer `text-shadow` on every frame in headless Chromium; use lightweight linear-gradient glass + clean 2-layer glow.
- Long videos (`> 1000 frames`) ko `450-900` frame chunks mein `--concurrency=1 --timeout=180000` ke saath render karke `ffmpeg concat` + two-pass `loudnorm` karo.
