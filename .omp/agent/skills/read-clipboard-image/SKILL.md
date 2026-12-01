---
name: read-clipboard-image
description: Extract an image (screenshot, copied picture) from the macOS clipboard and read it. Use when the user says "read the image from my clipboard", "what's on my clipboard", "look at the screenshot I copied", or asks about clipboard contents that may be an image rather than text.
---

# Read an image from the macOS clipboard

`pbpaste` only returns text. To see a clipboard image, extract its PNG data with AppleScript, write it to a file, then read that file.

## 1. Detect what the clipboard holds

```bash
osascript -e 'clipboard info'
```

Output lists classes and sizes, e.g. `«class PNGf», 6825, ... JPEG picture, 5130, ...` (size is in bytes).

- Contains `«class PNGf»` → image; continue.
- Only text classes (`«class utf8»`, `«class TEXT»`) → no image on the clipboard. Report that and stop; do not write an empty file.

## 2. Write the PNG to a file

```bash
mkdir -p /tmp/clipread && osascript \
  -e 'set d to the clipboard as «class PNGf»' \
  -e 'set f to open for access (POSIX file "/tmp/clipread/clip.png") with write permission' \
  -e 'set eof f to 0' \
  -e 'write d to f' \
  -e 'close access f'
```

`set eof f to 0` truncates a file left by an earlier run.

Check the size is non-zero and matches the size `clipboard info` reported:

```bash
ls -l /tmp/clipread/clip.png
```

## 3. Read the file

Read `/tmp/clipread/clip.png` with no range selector; the read tool decodes raster images inline and reports the original dimensions.

## 4. Report

Describe what the image actually shows. If it renders the low-contrast "broken image" glyph (rectangle with dots over a bar) on a plain dark background, the clipboard holds a failed image render: say so rather than describing it as content, and ask the user to recopy.
