# Working notes

Run everything here from `src/`. The player has no command-line options; any key quits.

| File | What it is |
|---|---|
| `tl.glsl` | timeline, cameras and flight paths, evaluated by the GPU into a 24x14 float texture |
| `tiny.cpp`, `synth_d.inc` | player and synth |
| `score.txt`, `score.py`, `layout.json` | the music, its instruments and encoder, and the table order that packs best |
| `gen.py`, `names.json` | shader minifier and the variable names that pack best |
| `minify.py`, `font.bin` | GLSL comment and whitespace stripper; the 5x8 font |
| `build.sh`, `link.ld` | compile, hash the imports, cut every symbol table off |
| `cm.cpp`, `cm.par` | context-mixing packer (`./all.sh 500 7` searches its parameters for 500 steps, seed 7) |
| `stub.asm` | unpacker |
| `wav.cpp` | writes the soundtrack to a WAV file |
| `web/render.html` | page that renders the video on a GPU |

Size searches: `ren.cpp` and `applyren.py` (names), `trnames.py` and `trfuncs.py` (carry names over a shader edit), `layout.py` (table order).

## Rendering the video

`shim2.c` is an LD_PRELOAD library that steps the player's clock and saves the frames.

    gcc -O2 -shared -fPIC shim2.c -o shim2.so -ldl; g++ -O2 chk.cpp -o chk -lGL -lX11; g++ -O2 dirdump.cpp -o dirdump -lGL -lX11
    python3 render.py status                      # which frames would be drawn again
    python3 render.py run                         # draw them
    python3 render.py assemble audio.wav out.mp4
    ./pv.sh 480 "1500 1741 1900" 3 sheet.jpg      # quick look, about 30x faster

Every frame is cached under a hash of the uniforms and shader source it depends on, so an edit redraws only what it changes.

Needs OpenGL 4.3 or newer with a compatibility profile. Exact size depends on the compiler version (GCC 13.3 here).

## Rendering on a GPU, in a browser

The README has the steps for using `web/render.html`. `python3 mkweb.py` rebuilds the worker it uses, `web/pelican_web.js`, after a shader change (build first). To drive the worker yourself, post it `{cmd:'init'}`, then `{cmd:'still',f:900}` or `{cmd:'run',a:675,b:1013}` for an H.264 stream of those frames. On an M1 Pro all 2,475 frames take roughly 15 minutes, most of it the space scenes.
`web/h1.json` holds the original renderer's random values, because GPUs round `sin` differently and would move the palm trees.
