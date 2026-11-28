"""Seamless procedural texture helpers (numpy only). Every function returns arrays that tile."""
import numpy as np

def rng(seed): return np.random.default_rng(seed)

def fnoise(n, seed, scale, falloff=2.0, aniso=(1.0, 1.0)):
    """Tileable fractal noise: white noise filtered in frequency space. scale = feature size in px."""
    r = rng(seed)
    w = r.standard_normal((n, n))
    fy = np.fft.fftfreq(n)[:, None] / aniso[1]
    fx = np.fft.fftfreq(n)[None, :] / aniso[0]
    f = np.sqrt(fx * fx + fy * fy)
    f0 = 1.0 / scale
    amp = 1.0 / (1.0 + (f / f0) ** falloff)
    amp[0, 0] = 0
    out = np.real(np.fft.ifft2(np.fft.fft2(w) * amp))
    out -= out.mean(); out /= (out.std() + 1e-9)
    return out  # ~N(0,1)

def norm01(a):
    lo, hi = np.percentile(a, 1), np.percentile(a, 99)
    return np.clip((a - lo) / (hi - lo + 1e-9), 0, 1)

def blur(a, px):
    n = a.shape[0]
    fy = np.fft.fftfreq(n)[:, None]; fx = np.fft.fftfreq(n)[None, :]
    g = np.exp(-2 * (np.pi * px) ** 2 * (fx * fx + fy * fy))
    if a.ndim == 3:
        return np.stack([np.real(np.fft.ifft2(np.fft.fft2(a[..., c]) * g)) for c in range(a.shape[2])], -1)
    return np.real(np.fft.ifft2(np.fft.fft2(a) * g))

def voronoi(n, count, seed, jitter=1.0):
    """Tileable Worley noise. Returns F1, F2 (in px) and cell id per pixel."""
    r = rng(seed)
    pts = r.random((count, 2)) * n
    ys, xs = np.mgrid[0:n, 0:n].astype(np.float32)
    f1 = np.full((n, n), 1e9, np.float32); f2 = np.full((n, n), 1e9, np.float32)
    cid = np.zeros((n, n), np.int32)
    for i, (px, py) in enumerate(pts):
        dx = np.abs(xs - px); dx = np.minimum(dx, n - dx)
        dy = np.abs(ys - py); dy = np.minimum(dy, n - dy)
        d = np.sqrt(dx * dx + dy * dy)
        closer = d < f1
        f2 = np.where(closer, f1, np.minimum(f2, d))
        cid = np.where(closer, i, cid)
        f1 = np.where(closer, d, f1)
    return f1, f2, cid

def cell_values(cid, count, seed):
    return rng(seed).random(count)[cid]

def hexc(h):
    h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255.0

def ramp(t, stops):
    """t in 0..1 -> colour from [(pos, '#hex'), ...]."""
    t = np.clip(t, 0, 1)
    out = np.zeros(t.shape + (3,), np.float32)
    ps = [p for p, _ in stops]; cs = [hexc(c) for _, c in stops]
    for c in range(3):
        out[..., c] = np.interp(t, ps, [col[c] for col in cs])
    return out

def lerp(a, b, t):
    t = t[..., None] if (np.ndim(t) == 2 and np.ndim(a) == 3) else t
    return a + (b - a) * t

def shade(col, k):
    """Multiply colour by k (2D array) around 1."""
    return col * k[..., None]

def normal_from_height(h, strength):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5
    nx = -dx * strength; ny = dy * strength  # OpenGL (Y+) convention
    nz = np.ones_like(h)
    l = np.sqrt(nx * nx + ny * ny + nz * nz)
    return np.stack([nx / l, ny / l, nz / l], -1) * 0.5 + 0.5

def ao_from_height(h, radius, amount):
    d = h - blur(h, radius)
    return np.clip(1 + d * amount, 0.35, 1)

def periodic_lines(n, freq, axis=0, warp=None, sharp=1.0):
    ys, xs = np.mgrid[0:n, 0:n].astype(np.float32) / n
    c = ys if axis == 0 else xs
    if warp is not None: c = c + warp
    return 0.5 + 0.5 * np.cos(2 * np.pi * freq * c) ** 1 if sharp == 1 else (0.5 + 0.5 * np.cos(2 * np.pi * freq * c)) ** sharp

# ---------------- stamped detail (lifelike ground, v1.3) ----------------
# These draw many small things (grass blades, pebbles, leaves, needles) onto a
# tileable canvas. Each one has a height, and a taller thing hides a lower one,
# so layers overlap like the real thing. Everything wraps at the edges.

class Canvas:
    def __init__(self, n, col, h=None):
        self.n = n
        self.col = np.array(np.broadcast_to(col, (n, n, 3)), np.float32)
        self.h = np.zeros((n, n), np.float32) if h is None else h.astype(np.float32).copy()
        self.rough = np.full((n, n), 0.92, np.float32)

    def _patch(self, cx, cy, r):
        n = self.n
        x0, y0 = int(np.floor(cx - r)), int(np.floor(cy - r))
        size = int(np.ceil(2 * r)) + 2
        ys = (np.arange(y0, y0 + size) % n)
        xs = (np.arange(x0, x0 + size) % n)
        gy, gx = np.mgrid[y0:y0 + size, x0:x0 + size].astype(np.float32)
        return np.ix_(ys, xs), gx + 0.5 - cx, gy + 0.5 - cy

    def blade(self, cx, cy, ang, length, width, base_h, tip_h, c_base, c_tip, rough=0.8):
        """A tapered stroke from (cx, cy) along ang: grass blades, needles, twigs."""
        idx, dx, dy = self._patch(cx + np.cos(ang) * length / 2, cy + np.sin(ang) * length / 2, length / 2 + width + 1)
        dx = dx + np.cos(ang) * length / 2; dy = dy + np.sin(ang) * length / 2
        ux, uy = np.cos(ang), np.sin(ang)
        t = (dx * ux + dy * uy) / length                       # 0 at root, 1 at tip
        side = np.abs(-dx * uy + dy * ux)
        w = width * (1 - np.clip(t, 0, 1) * 0.85) * 0.5 + 0.35
        cover = np.clip(w - side + 0.5, 0, 1) * ((t >= 0) & (t <= 1))
        hh = base_h + (tip_h - base_h) * np.clip(t, 0, 1) + (1 - side / np.maximum(w, 1e-3)) * 0.15
        on = (cover > 0.05) & (hh > self.h[idx])
        a = cover * on
        cc = c_base[None, None, :] + (c_tip - c_base)[None, None, :] * np.clip(t, 0, 1)[..., None]
        sub = self.col[idx]
        self.col[idx] = sub + (cc - sub) * a[..., None]
        self.h[idx] = np.where(on, hh * a + self.h[idx] * (1 - a), self.h[idx])
        self.rough[idx] = np.where(on, rough * a + self.rough[idx] * (1 - a), self.rough[idx])

    def blob(self, cx, cy, rx, ry, ang, height, col, rough=0.85, dome=1.0, edge=1.0):
        """A rounded thing seen from above: pebbles, leaves, clods."""
        r = max(rx, ry)
        idx, dx, dy = self._patch(cx, cy, r + 1.5)
        ux, uy = np.cos(ang), np.sin(ang)
        a1 = (dx * ux + dy * uy) / rx; a2 = (-dx * uy + dy * ux) / ry
        d = np.sqrt(a1 * a1 + a2 * a2)
        cover = np.clip((1 - d) * r / edge + 0.5, 0, 1)
        hh = height * np.sqrt(np.clip(1 - d * d, 0, 1)) ** dome
        on = (cover > 0.02) & (hh + 0.02 > self.h[idx])
        a = cover * on
        # light from the top-left so each stone reads as round (subtle; real light does the rest)
        lit = 1 + 0.12 * np.clip(-(a1 * ux - a2 * uy) * 0.5 - 0.0, -1, 1) - 0.18 * d ** 3
        cc = col[None, None, :] * lit[..., None]
        sub = self.col[idx]
        self.col[idx] = sub + (cc - sub) * a[..., None]
        self.h[idx] = np.where(on, np.maximum(hh, self.h[idx] * (1 - a)), self.h[idx])
        self.rough[idx] = np.where(on, rough * a + self.rough[idx] * (1 - a), self.rough[idx])

def jitter_col(r, c, amt):
    """A colour with a little random variation (each blade/stone slightly different)."""
    return np.clip(c * (1 + r.normal(0, amt, 3) * 0.15) * (1 + r.normal(0, amt)), 0, 1).astype(np.float32)
