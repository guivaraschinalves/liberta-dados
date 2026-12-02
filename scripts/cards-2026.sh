#!/bin/bash
# Renderiza os 7 cards de "2026, até agora" (cards-2026.html) para o feed do Instagram (4:5, 1080×1350)
# e para os stories (9:16), em PNG e JPG: cards/2026/2026-N-<tamanho>.<ext>.
# Serve a página sozinho em http://127.0.0.1:8790. Precisa de um Chrome e de um Python com Pillow (PY).
set -e
CH=${CHROME:-$HOME/.cache/ms-playwright/chromium-1234/chrome-linux64/chrome}
PY=${PY:-.venv/bin/python}
cd "$(dirname "$0")/.."
mkdir -p cards/2026
python3 -m http.server 8790 --bind 127.0.0.1 >/dev/null 2>&1 &
SRV=$!
trap 'kill $SRV' EXIT
sleep 1
for t in 4x5:1080:1350 9x16:1080:1920; do
  IFS=: read nome w h <<< "$t"
  for n in 0 1 2 3 4 5 6; do
    "$CH" --headless=new --no-sandbox --hide-scrollbars --force-device-scale-factor=1 --virtual-time-budget=6000 \
      --window-size=$w,$h --screenshot="cards/2026/2026-$n-$nome.png" "http://127.0.0.1:8790/cards-2026.html?card=$n&w=$w&h=$h" 2>/dev/null
  done
done
"$PY" -c "
import glob
from PIL import Image
for f in glob.glob('cards/2026/*.png'):
    Image.open(f).convert('RGB').save(f[:-4] + '.jpg', quality=92)
"
ls cards/2026 | wc -l
