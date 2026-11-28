# Builds the preview characters from the MakeHuman (CC0) base mesh and shape targets.
import json, os, numpy as np
from scipy.spatial import cKDTree
D = os.path.dirname(os.path.abspath(__file__))
T = os.path.join(D, 't')

# ---------- parse base.obj ----------
V = []; groups = {}; g = None
for line in open(os.path.join(D, 'base.obj')):
    if line.startswith('v '):
        V.append([float(x) for x in line.split()[1:4]])
    elif line.startswith('g '):
        g = line.split()[1]; groups.setdefault(g, [])
    elif line.startswith('f '):
        groups[g].append([int(p.split('/')[0]) - 1 for p in line.split()[1:]])
V0 = np.array(V, dtype=np.float64)
print('verts', len(V0))

def load_target(name):
    p = os.path.join(T, name + '.target')
    d = np.zeros_like(V0)
    for line in open(p):
        if line.startswith('#') or not line.strip(): continue
        a = line.split(); d[int(a[0])] += [float(a[1]), float(a[2]), float(a[3])]
    return d

def macro(sex, muscle, weight):
    # muscle, weight in 0..1 (0.5 = average). Blend MakeHuman's universal targets.
    def three(v, lo, mid, hi):
        return {lo: max(0, .5 - v) * 2, mid: 1 - abs(v - .5) * 2, hi: max(0, v - .5) * 2}
    mw = three(muscle, 'minmuscle', 'averagemuscle', 'maxmuscle')
    ww = three(weight, 'minweight', 'averageweight', 'maxweight')
    d = np.zeros_like(V0)
    for m, a in mw.items():
        for w, b in ww.items():
            if abs(a * b) > 1e-6: d += a * b * load_target(f'macrodetails_universal-{sex}-young-{m}-{w}')
    return d

def tw(pairs):
    d = np.zeros_like(V0)
    for n, w in pairs: d += w * load_target(n)
    return d

FACE_COMMON = [  # stylised face: bigger eyes, smaller nose, neater jaw
    ('eyes_l-eye-scale-incr', .85), ('eyes_r-eye-scale-incr', .85),
    ('eyes_l-eye-height2-incr', .35), ('eyes_r-eye-height2-incr', .35),
    ('nose_nose-scale-horiz-decr', .45), ('nose_nose-volume-decr', .45), ('nose_nose-nostrils-width-decr', .4),
    ('nose_nose-point-width-decr', .4), ('nose_nose-scale-vert-decr', .2),
    ('head_head-fat-decr', .4), ('cheek_l-cheek-volume-decr', .3), ('cheek_r-cheek-volume-decr', .3),
    ('cheek_l-cheek-bones-incr', .35), ('cheek_r-cheek-bones-incr', .35),
    ('neck_neck-scale-vert-incr', .45),
]
CHARS = {
    'male': lambda: macro('male', 1.0, .22) + tw(FACE_COMMON + [
        ('macrodetails_proportions_male-young-averagemuscle-averageweight-idealproportions', 1),
        ('macrodetails_height_male-young-averagemuscle-averageweight-maxheight', .3),
        ('torso_torso-vshape-incr', .55), ('torso_torso-muscle-pectoral-incr', 0), ('torso_torso-muscle-dorsi-incr', .4),
        ('stomach_stomach-tone-incr', .8), ('breast_nipple-size-decr', 1), ('breast_nipple-point-decr', 1),
        ('armslegs_l-upperarm-shoulder-muscle-incr', .9), ('armslegs_r-upperarm-shoulder-muscle-incr', .9),
        ('armslegs_l-upperarm-muscle-incr', .85), ('armslegs_r-upperarm-muscle-incr', .85), ('armslegs_l-lowerarm-muscle-incr', .6), ('armslegs_r-lowerarm-muscle-incr', .6),
        ('chin_chin-bones-incr', .45), ('chin_chin-prominent-incr', .25), ('head_head-invertedtriangular', .3),
        ('eyebrows_eyebrows-trans-down', .2), ('neck_neck-scale-horiz-decr', -.4),
    ]),
    'female': lambda: macro('female', .65, .3) + tw(FACE_COMMON + [
        ('macrodetails_proportions_female-young-averagemuscle-averageweight-idealproportions', 1),
        ('macrodetails_height_female-young-averagemuscle-averageweight-maxheight', .35),
        ('breast_female-young-averagemuscle-averageweight-maxcup-averagefirmness', .35),
        ('breast_female-young-averagemuscle-averageweight-averagecup-maxfirmness', .5),
        ('stomach_stomach-tone-incr', .6), ('hip_hip-waist-up', .3), ('breast_nipple-point-decr', .6), ('buttocks_buttocks-volume-incr', .3),
        ('eyes_l-eye-scale-incr', .25), ('eyes_r-eye-scale-incr', .25),
        ('eyes_l-eye-corner1-up', .3), ('eyes_r-eye-corner1-up', .3),
        ('chin_chin-width-decr', .5), ('chin_chin-height-decr', .2), ('head_head-oval', .5),
        ('mouth_mouth-scale-horiz-decr', .25), ('mouth_mouth-upperlip-volume-incr', .3), ('mouth_mouth-lowerlip-volume-incr', .35),
        ('mouth_mouth-cupidsbow-incr', .4), ('neck_neck-scale-horiz-decr', .35), ('eyebrows_eyebrows-angle-up', .3),
    ]),
}

# ---------- creator sliders: each has a "less" and a "more" shape ----------
BASE = {'male': ('male', 1.0, .22), 'female': ('female', .65, .3)}
LR = lambda n, w: [(f'{g}_l-{n}', w) for g in [n.split('|')[0]]] if False else None
def both(group, name, w=1.0): return [(f'{group}_l-{name}', w), (f'{group}_r-{name}', w)]
MORPHS = {
    'muscle':    {'-': [('MACRO', ('muscle', .3))], '+': [('MACRO', ('muscle', 1.0))]},
    'weight':    {'-': [('MACRO', ('weight', 0.0))], '+': [('MACRO', ('weight', .9))]},
    'shoulders': {'-': [('torso_torso-scale-horiz-decr', .7)], '+': [('torso_torso-scale-horiz-incr', .7)]},
    'hips':      {'-': [('hip_hip-scale-horiz-decr', .8)], '+': [('hip_hip-scale-horiz-incr', .8)]},
    'belly':     {'+': [('stomach_stomach-pregnant-incr', .3)]},
    'bust':      {'-': [('breast_female-young-averagemuscle-averageweight-mincup-averagefirmness', 1)], '+': [('breast_female-young-averagemuscle-averageweight-maxcup-averagefirmness', .8)]},
    'faceWidth': {'-': [('head_head-scale-horiz-decr', .8)], '+': [('head_head-scale-horiz-incr', .8)]},
    'jaw':       {'-': [('chin_chin-width-decr', 1)], '+': [('chin_chin-width-incr', 1), ('head_head-square', .6)]},
    'chin':      {'-': [('chin_chin-prominent-decr', 1)], '+': [('chin_chin-prominent-incr', 1)]},
    'cheeks':    {'-': both('cheek', 'cheek-bones-decr'), '+': both('cheek', 'cheek-bones-incr')},
    'nose':      {'-': [('nose_nose-scale-horiz-decr', .8), ('nose_nose-scale-vert-decr', .8), ('nose_nose-scale-depth-decr', .8)],
                  '+': [('nose_nose-scale-horiz-incr', .8), ('nose_nose-scale-vert-incr', .8), ('nose_nose-scale-depth-incr', .8)]},
    'noseBridge': {'+': [('nose_nose-hump-incr', 1)]},
    'mouth':     {'-': [('mouth_mouth-scale-horiz-decr', 1)], '+': [('mouth_mouth-scale-horiz-incr', 1)]},
    'lips':      {'-': [('mouth_mouth-upperlip-volume-decr', 1), ('mouth_mouth-lowerlip-volume-decr', 1)],
                  '+': [('mouth_mouth-upperlip-volume-incr', 1), ('mouth_mouth-lowerlip-volume-incr', 1)]},
    'eyeSize':   {'-': both('eyes', 'eye-scale-decr', .8), '+': both('eyes', 'eye-scale-incr', .5)},
    'eyeTilt':   {'-': both('eyes', 'eye-eyefold-angle-down'), '+': both('eyes', 'eye-eyefold-angle-up')},
    'browHeight': {'-': [('eyebrows_eyebrows-trans-down', 1)], '+': [('eyebrows_eyebrows-trans-up', 1)]},
    'ears':      {'-': both('ears', 'ear-scale-decr'), '+': both('ears', 'ear-scale-incr')},
    'elf':       {'+': both('ears', 'ear-shape-pointed') + both('ears', 'ear-rot-backward', .5) + both('ears', 'ear-scale-incr', .3)},
}
def morph_delta(name, items):
    sex, m0, w0 = BASE[name]
    d = np.zeros_like(V0)
    for t, w in items:
        if t == 'MACRO':
            k, v = w
            if sex == 'male' and k == 'muscle' and v >= 1.0: v = 1.45  # the man starts at full muscle, so stretch past it
            d += macro(sex, v if k == 'muscle' else m0, v if k == 'weight' else w0) - macro(sex, m0, w0)
        else: d += w * load_target(t)
    return d

# ---------- rig ----------
skel = json.load(open(os.path.join(D, 'default.mhskel')))
wts = json.load(open(os.path.join(D, 'default_weights.mhw')))['weights']
KEEP = ['root', 'spine04', 'spine02', 'neck01', 'head', 'clavicle.L', 'clavicle.R', 'upperarm01.L', 'upperarm01.R',
        'lowerarm01.L', 'lowerarm01.R', 'wrist.L', 'wrist.R', 'upperleg01.L', 'upperleg01.R', 'lowerleg01.L', 'lowerleg01.R',
        'foot.L', 'foot.R']
B = skel['bones']
def kept(n):
    while n not in KEEP: n = B[n]['parent']
    return n
bones = []
for n in KEEP:
    p = B[n]['parent']
    bones.append({'name': n, 'parent': KEEP.index(kept(p)) if p else -1})
# merge weights into kept bones
nV = len(V0); W = np.zeros((nV, len(KEEP)))
for bn, lst in wts.items():
    k = KEEP.index(kept(bn))
    for vi, w in lst: W[vi, k] += w

# ---------- mesh pieces ----------
def tri(faces):
    out = []
    for f in faces:
        out += [f[0], f[1], f[2]]
        if len(f) == 4: out += [f[0], f[2], f[3]]
    return out
body_f = groups['body']
body_v = sorted({i for f in body_f for i in f})
body_set = set(body_v)

def piece(faces, keep_face=None, P=None):
    fs = [f for f in faces if keep_face is None or keep_face(f)]
    vs = sorted({i for f in fs for i in f}); m = {v: i for i, v in enumerate(vs)}
    return vs, [m[i] for i in tri(fs)]

def top4(vs, P):
    # weights for verts; helpers without weights borrow nearest body vertex
    tree = cKDTree(P[body_v])
    idx = np.zeros((len(vs), 4), int); wt = np.zeros((len(vs), 4))
    for j, v in enumerate(vs):
        w = W[v]
        if w.sum() < 1e-6:
            w = W[body_v[tree.query(P[v])[1]]]
        o = np.argsort(-w)[:4]; ww = w[o]; ww = ww / max(ww.sum(), 1e-9)
        idx[j] = o; wt[j] = ww
    return idx.flatten().tolist(), [round(x, 3) for x in wt.flatten()]

def r4(a): return [round(float(x), 4) for x in np.asarray(a).flatten()]

def full_weights(vs, P):
    tree = cKDTree(P[body_v]); Wv = W[vs].copy()
    for j, v in enumerate(vs):
        if Wv[j].sum() < 1e-6: Wv[j] = W[body_v[tree.query(P[v])[1]]]
    return Wv / Wv.sum(1, keepdims=True)

def catmull_clark(X, F):
    """One Catmull-Clark step on a quad mesh. X: (n, k) vertex data (positions + anything to blend), F: (m, 4)."""
    n, m = len(X), len(F)
    fp = X[F].mean(1)
    E = np.stack([F, np.roll(F, -1, 1)], 2).reshape(-1, 2)          # (4m, 2) directed edges
    Es = np.sort(E, 1)
    ue, einv = np.unique(Es, axis=0, return_inverse=True); einv = einv.ravel()
    fidx = np.repeat(np.arange(m), 4)
    ecount = np.bincount(einv, minlength=len(ue))
    efsum = np.zeros((len(ue), X.shape[1])); np.add.at(efsum, einv, fp[fidx])
    mid = (X[ue[:, 0]] + X[ue[:, 1]]) / 2
    boundary_e = ecount == 1
    ep = np.where(boundary_e[:, None], mid, (X[ue[:, 0]] + X[ue[:, 1]] + efsum) / np.maximum(1, 2 + ecount)[:, None])
    # vertex points
    vf = np.zeros((n, X.shape[1])); vfc = np.zeros(n)
    np.add.at(vf, F.ravel(), fp[fidx]); np.add.at(vfc, F.ravel(), 1)
    vr = np.zeros((n, X.shape[1])); vrc = np.zeros(n)
    for c in (0, 1): np.add.at(vr, ue[:, c], mid); np.add.at(vrc, ue[:, c], 1)
    nv = np.maximum(vfc, 1)
    Q = vf / nv[:, None]; R = vr / np.maximum(vrc, 1)[:, None]
    newV = (Q + 2 * R + (nv - 3)[:, None] * X) / nv[:, None]
    # boundary vertices: (6P + two boundary neighbours) / 8
    bsum = np.zeros((n, X.shape[1])); bcnt = np.zeros(n)
    be = ue[boundary_e]
    np.add.at(bsum, be[:, 0], X[be[:, 1]]); np.add.at(bsum, be[:, 1], X[be[:, 0]]); np.add.at(bcnt, be.ravel(), 1)
    isb = bcnt > 0
    newV[isb] = (6 * X[isb] + bsum[isb]) / (6 + bcnt[isb])[:, None]
    newV[vfc == 0] = X[vfc == 0]
    allV = np.vstack([newV, ep, fp])
    eo, fo = n, n + len(ue)
    e_of = einv.reshape(m, 4)  # edge i of face = (F[i], F[i+1])
    Fn = []
    for i in range(4):
        Fn.append(np.stack([F[:, i], eo + e_of[:, i], fo + np.arange(m), eo + e_of[:, (i - 1) % 4]], 1))
    return allV, np.vstack(Fn)

def part_out(faces, P, subdiv):
    vs = sorted({i for f in faces for i in f}); mp = {v: i for i, v in enumerate(vs)}
    F = np.array([[mp[i] for i in f] for f in faces])
    X = np.hstack([P[vs], full_weights(vs, P)])
    nrm = None
    if subdiv and F.shape[1] == 4:
        # Keep the original vertices but move them to where the smooth (subdivided) surface is, and take that
        # surface's normals: the look of a dense mesh at the cost of the light one.
        X2, F2 = catmull_clark(*catmull_clark(X, F))
        p2 = X2[:, :3]; q = F2
        fn = np.cross(p2[q[:, 1]] - p2[q[:, 0]], p2[q[:, 3]] - p2[q[:, 0]]) + np.cross(p2[q[:, 2]] - p2[q[:, 1]], p2[q[:, 0]] - p2[q[:, 1]])
        vn = np.zeros_like(p2)
        for k in range(4): np.add.at(vn, q[:, k], fn)
        vn /= np.linalg.norm(vn, axis=1, keepdims=True) + 1e-12
        X = np.hstack([X2[:len(X), :3], X[:, 3:]]); nrm = vn[:len(X)]
    pos = X[:, :3].astype(np.float32); Wx = X[:, 3:]
    o = np.argsort(-Wx, 1)[:, :4]; ww = np.take_along_axis(Wx, o, 1); ww = np.clip(ww, 0, None); ww /= np.maximum(ww.sum(1, keepdims=True), 1e-9)
    q = np.round(ww * 255).astype(int); q[:, 0] += 255 - q.sum(1)  # weights must add to exactly 1, or the skin wobbles
    if F.shape[1] == 4: tris = np.hstack([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]).reshape(-1, 3)
    else: tris = F
    if nrm is None: nrm = np.zeros_like(pos)
    return pos, tris.astype(np.uint32).ravel(), o.astype(np.uint8).ravel(), q.astype(np.uint8).ravel(), nrm.astype(np.float32).ravel()

NB = None
AO = None
def limit_pn(Pp, F):
    X2, F2 = catmull_clark(*catmull_clark(Pp, F))
    q = F2; p2 = X2
    fn = np.cross(p2[q[:, 1]] - p2[q[:, 0]], p2[q[:, 3]] - p2[q[:, 0]]) + np.cross(p2[q[:, 2]] - p2[q[:, 1]], p2[q[:, 0]] - p2[q[:, 1]])
    vn = np.zeros_like(p2)
    for k in range(4): np.add.at(vn, q[:, k], fn)
    vn /= np.linalg.norm(vn, axis=1, keepdims=True) + 1e-12
    return X2[:len(Pp)], vn[:len(Pp)]
def smooth_region(P, centers, radius, iters):
    global NB
    if NB is None:
        NB = [set() for _ in range(len(V0))]
        for f in body_f:
            for i in range(4): NB[f[i]].add(f[(i + 1) % 4]); NB[f[(i + 1) % 4]].add(f[i])
    vs = [v for v in body_v if min(np.linalg.norm(P[v] - c) for c in centers) < radius]
    w = {v: (1 - min(np.linalg.norm(P[v] - c) for c in centers) / radius) ** 0.7 for v in vs}
    for _ in range(iters):
        new = {v: P[list(NB[v])].mean(0) for v in vs}
        for v in vs: P[v] += (new[v] - P[v]) * 0.6 * w[v]

def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def sculpt_male(P, nip):
    """Shapes the man's torso with a few smooth formulas instead of more triangles:
    a straight taper from chest to hips (no pinched waist), rounded chest muscles, light abs."""
    bv = np.array(body_v); Q = P[bv]
    tw = W[bv][:, :3].sum(1)                     # how much each vertex belongs to the torso (root/spine bones)
    torso = np.argmax(W[bv], 1) <= 2
    # --- waist: measure the half-width at each height, then widen where it dips below a straight taper
    ys = np.arange(0.9, 1.5, 0.01); cur = np.zeros_like(ys)
    for i, y in enumerate(ys):
        m = torso & (np.abs(Q[:, 1] - y) < 0.008); cur[i] = Q[m, 0].max() if m.any() else np.nan
    yH, yC = 1.035 * P[bv][:, 1].max() / 1.8, 1.30 * P[bv][:, 1].max() / 1.8
    wH, wC = np.interp(yH, ys, cur), np.interp(yC, ys, cur) * 0.9
    t = np.clip((ys - yH) / (yC - yH), 0, 1)
    target = wH + (wC - wH) * t - 0.014 * np.sin(np.pi * t)
    f = np.where((ys > yH) & (ys < yC), np.maximum(1, target / cur), 1)
    f = np.convolve(np.nan_to_num(f, nan=1), np.ones(7) / 7, 'same')
    fx = np.interp(Q[:, 1], ys, f)
    Q[:, 0] *= 1 + (fx - 1) * np.clip(tw, 0, 1)
    # side-to-side bulge is shared a little with depth so the waist reads round, not flat
    Q[:, 2] = Q[:, 2] + (Q[:, 2] - 0.02) * (fx - 1) * 0.25 * np.clip(tw, 0, 1)
    # --- chest: two rounded cups set wide and high. Each is an oval dome: a short, firm bottom edge,
    # a longer slope up into the collarbone, and a clear valley at the breastbone between them.
    ax = np.abs(Q[:, 0]); y = Q[:, 1]; front = sm(0.03, 0.09, Q[:, 2])
    ny, nx = nip[1], abs(nip[0])
    # Pectoral as artists build it: a thick box-like fan, not a mound. It starts at the breastbone and
    # under the collarbone, keeps an even thickness across its front (slightly thicker up top), ends
    # in a flat underside just below the nipple, and narrows toward the armpit where it tucks into the arm.
    cx = nx + 0.05                                            # where the outer border starts curving up
    yb = ny - 0.032 - 0.08 * np.clip(ax - 0.03, 0, 0.05) + 1.6 * np.maximum(0, ax - cx) ** 1.3 * 6
    cliff = sm(yb - 0.015, yb + 0.013, y)                    # the underside: a short, firm drop
    top = 1 - sm(ny + 0.13, ny + 0.17, y)                    # fades out under the collarbone
    medial = 0.55 + 0.45 * sm(0.0, 0.03, ax)                 # the two sides meet in a soft valley, not a line
    lateral = 1 - sm(nx + 0.085, nx + 0.135, ax)             # tucks under the shoulder
    fan = 1 - 0.35 * sm(nx + 0.02, nx + 0.11, ax)            # thinner as it converges on the arm
    crown = 0.9 + 0.1 * sm(ny - 0.01, ny + 0.07, y)          # clavicular part a touch thicker
    pec = 0.032 * cliff * top * medial * lateral * fan * crown * front
    global AO
    AO = np.ones(len(V0)); AO[bv] = 1 - 0.2 * np.exp(-((y - yb + 0.016) / 0.018) ** 2) * medial * lateral * front
    Q[:, 2] += pec; Q[:, 0] += np.sign(Q[:, 0]) * pec * 0.4 * sm(nx, nx + 0.08, ax)
    # --- abs: six rounded blocks (three rows each side), the top row widest, with soft gaps between
    def blob(u, v, ru, rv):  # a rounded pillow: flat-ish top, soft edges
        d = np.maximum(np.abs(u) / ru, np.abs(v) / rv)
        return 1 - sm(0.55, 1.0, d)
    rows = [ny - 0.075, ny - 0.13, ny - 0.185]
    absm = np.zeros(len(Q))
    for k, yr in enumerate(rows):
        absm = np.maximum(absm, blob(ax - 0.034, y - yr, 0.03 - 0.002 * k, 0.026))
    lower = blob(ax - 0.03, y - (ny - 0.255), 0.03, 0.045) * 0.6    # the long lower section
    absm = np.maximum(absm, lower)
    Q[:, 2] += 0.0065 * absm * front
    # the outer edge of the abs and the ribcage line under the chest
    Q[:, 2] -= 0.003 * np.exp(-((ax - 0.072) / 0.008) ** 2) * sm(ny - 0.3, ny - 0.26, y) * (1 - sm(ny - 0.07, ny - 0.04, y)) * front
    # --- a broader back and chest for a V shape (wider at the armpits, tapering to the waist)
    vs = sm(ny - 0.16, ny - 0.02, y) * (1 - sm(ny + 0.12, ny + 0.2, y)) * np.clip(tw, 0, 1)
    Q[:, 0] *= 1 + 0.07 * vs
    P[bv] = Q

def build(name):
    global AO
    AO = None
    P = (V0 + CHARS[name]()) * 0.1  # decimetres -> metres
    foot = P[body_v][:, 1].min(); P[:, 1] -= foot
    sc = {'male': 1.80, 'female': 1.70}[name] / P[body_v][:, 1].max(); P *= sc
    if name == 'male':
        nip = [P[skel['joints'][f'breast.{s}____tail']].mean(0) for s in 'LR']
        smooth_region(P, nip, 0.13, 90)  # wipe the old chest into a smooth barrel first
        smooth_region(P, nip, 0.03, 150)  # melt the nipple points flat before shaping the muscle
        sculpt_male(P, nip[0])
    J = {k: P[v].mean(0) for k, v in skel['joints'].items()}
    heads = [J[B[n]['head']].tolist() for n in KEEP]
    eyes = []
    for side in ('l', 'r'):
        vs = sorted({i for f in groups[f'helper-{side}-eye'] for i in f}); c = P[vs].mean(0)
        eyes.append({'c': r4(c), 'r': round(float(np.linalg.norm(P[vs] - c, axis=1).mean()), 4)})
    out = {'name': name, 'height': round(float(P[body_v][:, 1].max()), 3), 'bones': bones, 'heads': [r4(h) for h in heads], 'eyes': eyes, 'parts': {}}
    pieces = {
        'body': (body_f, 1),
        'tights': (groups['helper-tights'], 1),
        'lashes': (groups['helper-l-eyelashes-1'] + groups['helper-r-eyelashes-1'], 0),
    }
    blob = bytearray()
    for k, (fs, sd) in pieces.items():
        arrs = part_out(fs, P, sd); meta = {}
        for nm, a in zip(('pos', 'idx', 'si', 'sw', 'nrm'), arrs):
            while len(blob) % 4: blob.append(0)
            meta[nm] = [len(blob), int(a.size), str(a.dtype)]; blob += a.tobytes()
        if k == 'body':
            a = np.round(255 * (AO[sorted({i for f in fs for i in f})] if AO is not None else np.ones(len(arrs[0])))).astype(np.uint8)
            while len(blob) % 4: blob.append(0)
            meta['ao'] = [len(blob), int(a.size), 'uint8']; blob += a.tobytes()
        out['parts'][k] = meta
    # creator sliders: for each, how every point moves (only points that move are stored)
    out['morphs'] = {}
    lim = {}
    for k in ('body', 'tights'):
        fs = pieces[k][0]; vs = sorted({i for f in fs for i in f}); mp = {v: i for i, v in enumerate(vs)}
        F = np.array([[mp[i] for i in f] for f in fs]); lim[k] = (vs, F, *limit_pn(P[vs], F))
    eye_vs = [sorted({i for f in groups[f'helper-{sd}-eye'] for i in f}) for sd in 'lr']
    for mname, spec in MORPHS.items():
        if name == 'male' and mname == 'bust': continue
        ent = {}
        for sign, items in spec.items():
            d = morph_delta(name, items) * 0.1 * sc
            if np.abs(d).max() < 1e-5: continue
            Pm = P + d; e = {}
            for k, (vs, F, lp0, ln0) in lim.items():
                lp1, ln1 = limit_pn(Pm[vs], F)
                dp = lp1 - lp0; dn = ln1 - ln0
                idx = np.where(np.abs(dp).max(1) > 2e-5)[0]
                if not len(idx): continue
                arrs = {'i': idx.astype(np.uint16), 'p': np.clip(np.round(dp[idx] / 1e-5), -32767, 32767).astype(np.int16).ravel(),
                        'n': np.clip(np.round(dn[idx] * 127), -127, 127).astype(np.int8).ravel()}
                e[k] = {}
                for nm, a in arrs.items():
                    while len(blob) % 4: blob.append(0)
                    e[k][nm] = [len(blob), int(a.size), str(a.dtype)]; blob += a.tobytes()
            Jm = {kk: Pm[v].mean(0) for kk, v in skel['joints'].items()}
            e['heads'] = r4(np.array([Jm[B[n]['head']] for n in KEEP]) - np.array(heads))
            e['eyes'] = []
            for ev, e0 in zip(eye_vs, eyes):
                c = Pm[ev].mean(0); r = np.linalg.norm(Pm[ev] - c, axis=1).mean()
                e['eyes'].append(r4(list(c - np.array(e0['c'])) + [r - e0['r']]))
            ent[sign] = e
        out['morphs'][mname] = ent
    # closed hands: curl the (otherwise unused) finger bones of each hand into a fist, stored like a slider
    out['poses'] = {}; out['hands'] = {}
    def rot(axis, th):
        a = axis / np.linalg.norm(axis); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
        return np.eye(3) + np.sin(th) * K + (1 - np.cos(th)) * K @ K
    for sd in 'LR':
        hd = lambda b: J[B[b]['head']]; tl = lambda b: J[B[b]['tail']]
        Wp = hd(f'wrist.{sd}'); f0 = hd(f'finger3-1.{sd}') - Wp; f0 /= np.linalg.norm(f0)
        g0 = hd(f'finger2-1.{sd}') - hd(f'finger5-1.{sd}'); g0 -= f0 * g0.dot(f0); g0 /= np.linalg.norm(g0)
        n0 = np.cross(f0, g0); 
        if np.dot(tl(f'finger1-3.{sd}') - Wp, n0) < 0: n0 = -n0
        ang = {1: (0.35, 0.55, 0.6), 2: (1.35, 1.55, 1.0), 3: (1.4, 1.6, 1.0), 4: (1.4, 1.6, 1.0), 5: (1.35, 1.5, 1.0)}
        Tm = {}
        def T(b):
            if b in Tm: return Tm[b]
            par = B[b]['parent']
            R0, t0 = T(par) if ('finger' in par) else (np.eye(3), np.zeros(3))
            k, seg = int(b[6]), int(b[8]); d = tl(b) - hd(b); d /= np.linalg.norm(d)
            axis = np.cross(d, n0) if k > 1 else np.cross(d, n0) * 0.7 + g0 * 0.0
            R = rot(axis, ang[k][seg - 1]); h = hd(b)
            # x -> R0 (R (x - h) + h) + t0
            Tm[b] = (R0 @ R, R0 @ (h - R @ h) + t0); return Tm[b]
        Pf = P.copy()
        for b in [x for x in B if x.startswith('finger') and x.endswith('.' + sd)]:
            R, t = T(b)
            for vi, w in wts.get(b, []): Pf[vi] += w * ((R @ P[vi] + t) - P[vi])
        vs, F, lp0, ln0 = lim['body']; lp1, ln1 = limit_pn(Pf[vs], F); dp = lp1 - lp0; dn = ln1 - ln0
        idx = np.where(np.abs(dp).max(1) > 2e-5)[0]
        e = {'body': {}}
        for nm, a in {'i': idx.astype(np.uint16), 'p': np.clip(np.round(dp[idx] / 1e-5), -32767, 32767).astype(np.int16).ravel(),
                      'n': np.clip(np.round(dn[idx] * 127), -127, 127).astype(np.int8).ravel()}.items():
            while len(blob) % 4: blob.append(0)
            e['body'][nm] = [len(blob), int(a.size), str(a.dtype)]; blob += a.tobytes()
        out['poses']['fist' + sd] = e
        # where a handle sits in the closed fist: between the palm and the curled fingers
        mids = [vi for k in (2, 3, 4, 5) for vi, w in wts.get(f'finger{k}-2.{sd}', []) if w > 0.6]
        palmv = [vi for k in (1, 2, 3, 4) for vi, w in wts.get(f'metacarpal{k}.{sd}', []) if w > 0.6]
        grip = 0.5 * Pf[mids].mean(0) + 0.5 * P[palmv].mean(0)
        out['hands'][sd] = {'wrist': r4(Wp), 'f': r4(f0), 'g': r4(g0), 'n': r4(n0), 'grip': r4(grip), 'palm': r4(P[palmv].mean(0))}
    out['marks'] = {k: r4(J[k]) for k in skel['joints'] if any(s in k for s in ('oris', 'jaw', 'head____', 'neck01____head', 'eye', 'breast'))}
    return out, bytes(blob)

os.makedirs(os.path.join(D, 'out'), exist_ok=True)
for n in CHARS:
    o, blob = build(n)
    open(os.path.join(D, 'out', f'{n}.json'), 'w').write(json.dumps(o, separators=(',', ':')))
    open(os.path.join(D, 'out', f'{n}.bin'), 'wb').write(blob)
    print(n, 'bin', len(blob) // 1024, 'KB', {k: v['pos'][1] // 3 for k, v in o['parts'].items()}, {k: v['idx'][1] // 3 for k, v in o['parts'].items()})
