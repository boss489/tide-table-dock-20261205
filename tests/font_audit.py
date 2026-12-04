from pathlib import Path
import re
from fontTools.ttLib import TTFont
root = Path(__file__).resolve().parent.parent
font = TTFont(root / 'assets/GowunDodum-Regular.ttf')
cmap = font.getBestCmap()
strings = '\n'.join(re.findall(r'"([^"\n]*)"', (root / 'main.gd').read_text() + (root / 'schedule_model.gd').read_text()))
missing = sorted({c for c in strings if ord(c) > 127 and ord(c) not in cmap})
print('family:', [n.toUnicode() for n in font['name'].names if n.nameID == 1][:2])
print('non-ASCII glyphs used:', len({c for c in strings if ord(c) > 127}))
print('missing:', ' '.join(f'U+{ord(c):04X} {c}' for c in missing) or 'none')
print('embedded license:', [n.toUnicode()[:160] for n in font['name'].names if n.nameID == 13][:2])
assert not missing, f'Missing font glyphs: {missing}'
