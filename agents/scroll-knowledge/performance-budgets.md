# Quantitative performance budgets — the numbers

## GPU memory math
- Per-layer/texture RAM: `CSS w × CSS h × DPR² × 4 bytes` (RGBA). **DPR is squared** — full-viewport layer on a 390×844 phone: 1.3 MB @DPR1, **11.8 MB @DPR3**. Clamping 3→2 cuts 2.25×.
- 4096×4096 RGBA layer = 64 MB; mid-range mobile compositor budget ≈ **128–192 MB total**. Investigate any layer >2048×2048.
- Mipmaps add +33%. WebGL MAX_TEXTURE_SIZE: ~99% of devices do 4096; only ~50% do more → ship ≤4096, prefer ≤2048 for mobile scenes.
- Layer count: budget by memory not count; Chrome squashes overlapping layers BUT explicit will-change/translateZ(0) defeats squashing — each is a guaranteed allocation; remove will-change when the animation ends.
- Compositor bandwidth = pixels × layers × fps (1366×768@30 ≈ 240 MB/s baseline); every extra fullscreen layer re-reads it. Health: frame submit <4 ms; p95 frame <16.6 ms.

## ImageBitmap / VideoFrame footprints (the sequence killer)
- Decoded ImageBitmap = `w×h×4` REGARDLESS of WebP/AVIF wire size. 1920×1080 = 8.3 MB/frame → **148-frame full-HD sequence ≈ 1.2 GB RAM = guaranteed mobile tab kill**. 1280×720 = 3.7 MB (×148 ≈ 550 MB, still too much); 960×540 = 2.1 MB.
- Budgets for decoded sequences: **≤300 MB desktop, ≤100–150 MB mobile** (iOS jetsams tabs ~1–1.5 GB). Achieve via: decode at DISPLAY size, fewer frames, or a **sliding window** of decoded frames around scroll position.
- VideoFrame (WebCodecs): NV12 = 1.5 B/px → 1080p ≈ 3.1 MB, 4K ≈ 12.4 MB; RGBA = 4 B/px. Chromium hardware decoder pool is ~8–10 in-flight frames: **un-closed VideoFrames stall the decoder**, not just memory — bounded ring buffer + `close()` religiously; drawImage/texImage2D the frame directly (createImageBitmap(frame) copies).

## Core Web Vitals on animation-heavy pages
- **`<canvas>` is NOT an LCP candidate** (only img, video poster/first frame, CSS background-image, text). Canvas-only hero = LCP measured on some incidental element. Fix: real poster `<img>` of frame 0 (`<link rel="preload" fetchpriority="high">`), fade out after first canvas/GL frame presents. Defer sequence/texture preloading until after the poster paints.
- Thresholds (p75): LCP good ≤2.5s poor >4s · INP good ≤200ms poor >500ms (long task = 50ms; non-passive wheel/touch listeners put scroll latency on the main thread → straight into INP) · CLS good ≤0.1 poor >0.25.

## Fonts + SplitText
- Zero-CLS swap: local fallback @font-face with `size-adjust` + `ascent-override`/`descent-override`/`line-gap-override` → fallback occupies identical space. Generators: **fontaine**, next/font (Capsize) — don't hand-tune.
- **Split AFTER `document.fonts.ready`** — splitting against fallback metrics → wrong line breaks + re-wrap on swap (CLS + broken line reveals). Headline-only display fonts: `font-display: optional` is the nuclear zero-CLS option.

## Device-class reality (what "mid-range" means)
- P75 device (Alex Russell 2024): Galaxy A51-class, Geekbench 6 single-core ~350 ≈ 1/15 iPhone 15 Pro. P75 network: 7.2 Mbps down / 94 ms RTT. DevTools 4–6× CPU throttle approximates the CPU, NOT the GPU — test real hardware for fill rate.
- Wire budgets (compressed, 5s first load): JS-heavy ≈ 650 KiB JS + 650 KiB rest; global-baseline JS ceiling ~300–350 KiB.
- Animation stack costs (min+gzip): GSAP core ~24 KB, ScrollTrigger ~13 KB, SplitText ~8 KB, Lenis ~3 KB, three.js ~150–170 KB, R3F+drei +30–60 KB. A three.js hero eats ~25% of the JS budget — **tier 3 (sequence) vs tier 4 (live 3D) is also a bundle decision**.
- Mid-range Android frame budget: ≤~8 ms main-thread work per frame (compositor+raster share the SoC); fullscreen blur/filter and stacked transparent layers die first on Mali/Adreno — budget ≤2–3 fullscreen overdraw passes.

Sources: browser-rendering.com · web.dev (compositor layers, LCP, vitals) · infrequently.org Performance Inequality Gap 2024 · w3c/webcodecs#159 · debugbear/vincent.bernat.ch font CLS · Chromium GPU compositing design doc
