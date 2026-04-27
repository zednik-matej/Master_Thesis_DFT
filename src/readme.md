# Motion Blur Detection and Deblur Pipeline (MATLAB)

Tento projekt slouží k detekci snímků rozmazaných pohybem kamery, odhadu směru a velikosti pohybu a následné obnově vybraných segmentů videa pomocí dekonvoluce. Implementace je vytvořena v prostředí MATLAB a je určena především pro experimentální zpracování videí se směrovým motion blur.

Pipeline postupuje v několika krocích:

1. načtení videa a základních metadat,
2. výpočet ostrosti všech snímků pomocí variance Laplaceova operátoru,
3. detekce kandidátů na rozmazané snímky,
4. analýza směrovosti rozmazání,
5. výběr nejvhodnějších kandidátů pro odhad globálního pohybu kamery,
6. vytvoření PSF (Point Spread Function),
7. aplikace Wienerovy dekonvoluce na vybrané segmenty videa,
8. uložení výsledků do tabulek, obrázků a výstupního videa.

---

Projekt vyžaduje MATLAB s těmito toolboxy:

- Image Processing Toolbox
- Computer Vision Toolbox

Používané funkce zahrnují například:
- `VideoReader`, `VideoWriter`
- `imfilter`, `imgradientxy`, `imgradient`
- `detectORBFeatures`, `extractFeatures`, `matchFeatures`
- `estimateGeometricTransform2D`
- `fspecial`, `deconvwnr`

---


Předpokládaná struktura složek:
project/
├── final/
│   ├── main.m hlavní skript pro spuštění
│   ├── config.m konfigurační soubor (vstupní a výstupní video, PSF, K, atd.)
│   ├── comparison.m
│   ├── load_video_info.m
│   ├── extract_preview_frames.m
│   ├── compute_sharpness_laplacian.m
│   ├── detect_blur_candidates.m
│   ├── compute_directionality_score.m
│   ├── select_motion_blur_candidate.m
│   ├── estimate_global_motion_orb.m
│   ├── estimate_global_motion_from_candidates.m
│   ├── build_motion_psf.m
│   ├── apply_wiener_deblur.m
│   ├── apply_wiener_deblur_to_segment.m
│   ├── apply_rl_deblur.m
│   ├── apply_rl_deblur_to_segment.m
│   ├── save_deblurred_segment_video.m
│   ├── save_full_video_with_deblurred_segments.m
│   ├── find_segment_for_frame.m
│   └── main.asv
├── videos/
│   ├── input/
│   └── output/
├── debug/
└── out/