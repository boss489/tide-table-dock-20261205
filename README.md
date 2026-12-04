# 조수표 부두 / Tide Table Dock

A three-day harbor scheduling puzzle made in Godot 4.7.2. Read the tide, match each boat's draft and arrival window to two berths, and keep the harbor's trust above zero. Six tide slots per day; each boat occupies one or two consecutive slots. Full on-time service yields 24 points.

## Play

Open the [Web build](docs/index.html) through a local HTTP server or GitHub Pages. On desktop, choose boats with `1`–`5`, move the berth/tide cursor with arrow keys, place with `Enter`, advance the tide with `Space`, cancel with `Backspace`, and rewind once per day with `R`. Mouse clicks and touch taps also select boats, cells, and controls; scroll or swipe the chart to reveal lower rows on narrow screens. Sound can be muted from the top-right button. The game saves the highest score, sound preference, and the next unlocked day in browser-local storage.

## Build and test

```sh
godot --headless --editor --path . --quit
godot --headless --path . -s res://tests/model_test.gd
godot --headless --path . -s res://tests/flow_test.gd
python3 tests/font_audit.py  # requires fontTools
godot --headless --path . --export-release Web docs/index.html
python3 -m http.server 8765 --directory docs
```

The optional Playwright smoke test is `NODE_PATH=/path/to/playwright/node_modules node tests/browser_smoke.js`. It defaults to a local browser session at `http://127.0.0.1:8765/`; set `TIDE_URL=https://your-pages-site/` for a live-site run. Captured screenshots go to the git-ignored `tests/evidence/` directory.

## Art and license

Nautical chart palette, hand-drawn vector hulls, buoy/tide motifs, UI, and synthesized tones are generated entirely in `main.gd`; no external images or recordings are used. Korean text uses [Gowun Dodum](https://github.com/google/fonts/tree/main/ofl/gowundodum), copyright 2021 The Gowun Dodum Project Authors, licensed under the SIL Open Font License 1.1. Its unmodified font and full license are bundled at `assets/GowunDodum-Regular.ttf` and `assets/OFL.txt`. Godot-export-generated shell/icons and engine runtime are part of the Web build.
