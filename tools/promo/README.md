# The film in the README

Films the real app: `film.txt` is played with real keys and mouse moves, the window is recorded, and captions, cards and the pointer are added afterwards. Not part of the app, so it lives on this branch only.

```sh
git merge main                       # film the newest app
tools/promo/setup.sh                 # builds the demo app, gets the notes and tools
tools/promo/film.sh rehearsal        # stills only, in out/rehearsal
tools/promo/film.sh take1 record
python3 tools/promo/cut.py take1      # writes out/take1.mp4
```

Everything lands in `/private/tmp/barkdown-promo`, or in `$PROMO_DIR` (a path without links). macOS clears `/tmp`, so copy the film out.

Filming waits until the Mac is idle for 15 seconds, needs it for about a minute and a half, and stops when somebody touches it. The demo app has its own notes and settings. The terminal needs the Accessibility and Screen Recording permissions, and the display at least 1920×1240 points.

| File | |
|---|---|
| `film.txt` | What happens, line by line. `cap` starts a caption, `shot` saves a still. Places are points in a 1120×700 window |
| `captions.swift` | The texts below the window, and both cards |
| `notes/`, `rfcs.py` | The files in the film. The long one is all Rust RFCs, downloaded by `setup.sh` |
| `bigger.patch` | Makes the demo app draw 1.714 times bigger, so the film is sharp without a Retina display |
| `rec.swift`, `cut.py` | The recorder, and what puts it all together with ffmpeg |

Good to know:

- After a change in the app rehearse first: a click may land elsewhere.
- macOS puts a sharing badge over the window buttons while it records, so `cut.py` covers it with a picture of the real ones.
- GitHub plays a video only from its own uploads: drop the film into a comment box of an issue, copy the link, and put it alone on a line in the README. The limit is 10 MB on a free plan.
