"""Lengthens the painted sea map downwards (assets/ui/map.png -> assets/ui/map_long.png), so that the islands can be shown
beside the details panel on every screen shape. Only sea is added: the slow colours of the lowest rows + the waves of an empty corner."""
import numpy as np
from PIL import Image, ImageFilter
im = Image.open("assets/ui/map.png").convert("RGB"); W, H = im.size; NEW = 1500
a = np.asarray(im, float); low = np.asarray(im.filter(ImageFilter.GaussianBlur(40)), float)
patch = (a - low)[600:848, 880:1264]; ph, pw = patch.shape[:2]; F = 48
def ramp(n): r = np.ones(n); r[:F] = np.linspace(0, 1, F); r[-F:] = np.linspace(1, 0, F); return r
mask = (ramp(ph)[:, None] * ramp(pw)[None, :])[..., None]
base = np.asarray(Image.fromarray(low[H - 14:H].mean(0, keepdims=True).astype("uint8")).resize((W, 1)).filter(ImageFilter.GaussianBlur(30)), float)[0]
rows = NEW - H + F; fade = np.linspace(0, 1, rows)[:, None, None]
sea = base[None] * (1 - 0.16 * fade); wave = np.zeros((rows, W, 3)); y = 0; n = 0
while y < rows:
    x = -(n % 2) * 150
    while x < W:
        p = patch[:, ::-1] if (n + x // 7) % 2 else patch; x0, x1, y1 = max(x, 0), min(x + pw, W), min(y + ph, rows)
        if x1 > x0: wave[y:y1, x0:x1] += (p * mask)[:y1 - y, x0 - x:x1 - x]
        x += pw - F
    y += ph - F; n += 1
sea = np.clip(sea + wave, 0, 255); out = np.zeros((NEW, W, 3)); out[:H] = a; t = np.linspace(0, 1, F)[:, None, None]
out[H - F:H] = a[H - F:] * (1 - t) + sea[:F] * t; out[H:] = sea[F:]
Image.fromarray(out.astype("uint8")).save("assets/ui/map_long.png")
