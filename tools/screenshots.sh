#!/usr/bin/env bash
# Renders every chapter at 1920x1080 into docs/screenshots and rewrites the gallery in README.md.
# Usage: tools/screenshots.sh [path/to/nova] [chapter ...]     needs python3 with Pillow
set -euo pipefail
cd "$(dirname "$0")/.."
nova=${1:-build/nova}; shift || true
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
frames() {   # simulations look best after they have run for a while
  case $1 in 37) echo 620;; 39|48) echo 330;; 41|46) echo 460;; 50) echo 420;; 51) echo 260;; 52) echo 300;; 53) echo 640;; *) echo 150;; esac
}
[ $# -gt 0 ] || set -- $(seq 1 "$(grep -cE '^\| *[0-9]+ ' docs/SCENE_STORYBOARD.md)")
for n in "$@"; do "$nova" --capture "$tmp" --chapter "$n" --frames "$(frames "$n")" --size 1920x1080 >/dev/null; echo "chapter $n"; done
python3 - "$tmp" <<'PY'
import glob, os, re, sys
from PIL import Image
out = 'docs/screenshots'; os.makedirs(out + '/thumbs', exist_ok=True)
for f in sorted(glob.glob(sys.argv[1] + '/*.ppm')):
    name = os.path.basename(f)[:-4].lower().replace('_', '-') + '.jpg'
    im = Image.open(f).convert('RGB')
    im.save(f'{out}/{name}', quality=88, progressive=True)
    im.resize((640, 360), Image.LANCZOS).save(f'{out}/thumbs/{name}', quality=84, progressive=True)
rows = {int(m[1]): (m[2].strip(), m[3].strip()) for m in re.finditer(r'^\| *(\d+) *\| *([^|]+)\|([^|\n]+)', open('docs/SCENE_STORYBOARD.md').read(), re.M)}
files = {int(os.path.basename(f)[:2]): os.path.basename(f) for f in glob.glob(out + '/*.jpg')}
cells = [f'<a href="{out}/{files[n]}"><img src="{out}/thumbs/{files[n]}" width="270" alt="{rows[n][0]}"></a><br><b>{n}. {rows[n][0]}</b><br><sub>{rows[n][1]}</sub>' for n in sorted(files)]
table = '<table>\n' + ''.join('<tr>\n' + ''.join(f'<td width="33%" valign="top">{c}</td>\n' for c in cells[i:i + 3]) + '</tr>\n' for i in range(0, len(cells), 3)) + '</table>'
s = open('README.md').read()
block = f'<!-- gallery -->\n## The effects\n\nClick a picture for the full 1920x1080 frame.\n\n{table}\n<!-- /gallery -->\n'
if '<!-- gallery -->' in s: s = re.sub(r'<!-- gallery -->.*?<!-- /gallery -->\n', lambda _: block, s, flags=re.S)
else: s = s.replace('## More\n', block + '\n## More\n', 1)
open('README.md', 'w').write(s)
PY
