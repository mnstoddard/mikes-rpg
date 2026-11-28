"""Lifelike Emberfall creatures (version 0.26): real animal proportions and colouring,
small realistic eyes, hair and feather streaks, still a touch stylised to sit next to the
Lifelike Heroes. Same kit, rig and motion names as creatures.py / creatures2.py, so the app
needs no changes. These replace the round, cute versions of the same creatures.
python3 creatures3.py OUT_DIR [names...]"""
import sys, math, os
import numpy as np
from creaturekit import *
from creatures import quad_bones, quad_anims, ease, bump, S, C, TAU, DEF_SINK

E = lambda *a, **k: Ellipsoid(*a, **k)
Cn = lambda *a, **k: Cone(*a, **k)
def mirror(fn): return fn(1, 'L') + fn(-1, 'R')
def side_eyes(bone, frm, dir_, r, fwd=0.15, sink=0.6, glow=False):
    return [{'bone': bone, 'from': (frm[0] * x, frm[1], frm[2]), 'dir': (dir_[0] * x, dir_[1], dir_[2]), 'r': r, 'forward': fwd, 'sink': sink, 'glow': glow} for x in (1, -1)]
def near(p, c, r):  # 1 at c, fading to 0 at radius r (per axis)
    return np.clip(1 - np.sqrt(sum(((p[..., i] - c[i]) / r[i]) ** 2 for i in range(3))), 0, 1)


# ---------------- Chicken: a brown farmyard hen ----------------
def chicken():
    P = {'feather': ('#8a4f26', 0.85), 'hackle': ('#b7772f', 0.8), 'tail': ('#1f211c', 0.45), 'primary': ('#4a2c18', 0.8),
         'comb': ('#c2302a', 0.55), 'beak': ('#d9a24a', 0.4), 'leg': ('#d9a83e', 0.5), 'breast': ('#9a5a2c', 0.85), 'face': ('#d2463a', 0.55)}
    bones = [('root', None, (0, 0.2, 0)), ('body', 'root', (0, 0.26, 0)), ('head', 'body', (0, 0.36, 0.07)), ('tail', 'body', (0, 0.3, -0.14)),
             ('wing_L', 'body', (0.1, 0.31, 0.02)), ('wing_R', 'body', (-0.1, 0.31, 0.02)),
             ('leg_L', 'body', (0.045, 0.17, 0.0)), ('foot_L', 'leg_L', (0.045, 0.03, 0.01)), ('leg_R', 'body', (-0.045, 0.17, 0.0)), ('foot_R', 'leg_R', (-0.045, 0.03, 0.01))]
    sh = [E((0, 0.27, -0.04), (0.105, 0.11, 0.2), 'body', 'feather', rot=rotX(-0.22)),
          E((0, 0.25, 0.06), (0.1, 0.11, 0.09), 'body', 'breast', k=0.06),
          E((0, 0.2, -0.04), (0.085, 0.07, 0.12), 'body', 'breast', k=0.06),
          Cn((0, 0.32, 0.075), (0, 0.44, 0.115), 0.05, 0.03, 'head', 'hackle', k=0.04),
          E((0, 0.465, 0.125), (0.036, 0.04, 0.046), 'head', 'hackle', k=0.03),
          Cn((0, 0.465, 0.16), (0, 0.452, 0.2), 0.016, 0.003, 'head', 'beak', k=0.006),
          E((0, 0.445, 0.168), (0.012, 0.02, 0.01), 'head', 'face', k=0.006)]
    for i, (z, y, r) in enumerate(((0.155, 0.5, 0.011), (0.14, 0.512, 0.013), (0.122, 0.518, 0.014), (0.104, 0.514, 0.013), (0.088, 0.502, 0.011))):
        sh.append(E((0, y, z), (0.006, r, r * 0.8), 'head', 'comb', k=0.008))
    for i, a in enumerate((-0.5, -0.25, 0.0, 0.25, 0.5)):  # tail: separate feathers fanned up and back
        sh.append(E((0.045 * math.sin(a), 0.36 + 0.015 * math.cos(a), -0.19 - 0.01 * math.cos(a)), (0.006, 0.075, 0.028), 'tail', 'tail', k=0.006, rot=rotZ(a * 0.9) @ rotX(-0.75)))
    for x in (1, -1):
        s = 'L' if x > 0 else 'R'
        sh += [E((0.095 * x, 0.285, -0.05), (0.028, 0.075, 0.14), f'wing_{s}', 'feather', k=0.025, rot=rotX(-0.25)),
               E((0.098 * x, 0.26, -0.15), (0.02, 0.04, 0.07), f'wing_{s}', 'primary', k=0.02, rot=rotX(-0.2)),
               E((0.045 * x, 0.17, 0.0), (0.035, 0.05, 0.045), f'leg_{s}', 'breast', k=0.04),
               Cn((0.045 * x, 0.14, 0.0), (0.045 * x, 0.022, 0.012), 0.011, 0.009, f'leg_{s}', 'leg', k=0.008),
               E((0.03 * x, 0.452, 0.135), (0.004, 0.007, 0.006), 'head', 'face', k=0.003)]
        for a, ln in ((-0.45, 0.05), (0, 0.058), (0.45, 0.05), (math.pi, 0.03)):
            sh.append(Cn((0.045 * x, 0.012, 0.012), (0.045 * x + ln * math.sin(a), 0.008, 0.012 + ln * math.cos(a)), 0.0075, 0.004, f'foot_{s}', 'leg', k=0.005))
    # scaly legs: little bands along the shank
    rules = [('primary', lambda p, n: np.clip((np.abs(p[..., 0]) - 0.105) / 0.008, 0, 1) * (p[..., 2] < -0.05) * (p[..., 1] > 0.2))]
    eyes = side_eyes('head', (0.0, 0.472, 0.128), (1, 0.1, 0.35), (0.0095, 0.0095, 0.005))
    def idle(t):
        w = t / 2.4 * TAU; peck = bump(t % 2.4, 1.3, 1.75); look = 0.5 * S(w / 2) * (abs(S(w / 2)) > 0.6)
        return {'@root': (0, 0.003 * S(w), 0), 'head': (0.85 * peck, look, 0.05 * S(w)), 'body': (0.25 * peck, 0, 0), 'tail': (0.05 * S(w * 2), 0, 0),
                'wing_L': (0, 0, 0.02 * S(w)), 'wing_R': (0, 0, -0.02 * S(w))}
    def walk(t):  # the head bobs: holds still in space, then jerks forward with each step
        w = t / 0.55 * TAU; bob = ((t / 0.275) % 1)
        return {'@root': (0, 0.008 * abs(S(w)), 0), 'body': (0.05, 0, 0.06 * S(w)), 'head': (0.1 - 0.25 * bob, 0, -0.05 * S(w)), 'leg_L': (-0.55 * S(w), 0, 0), 'leg_R': (0.55 * S(w), 0, 0),
                'foot_L': (0.6 * max(0, C(w)), 0, 0), 'foot_R': (0.6 * max(0, -C(w)), 0, 0), 'tail': (0, 0.08 * S(w), 0)}
    def run(t):
        w = t / 0.34 * TAU; f = 0.5 + 0.5 * S(w * 2)
        return {'@root': (0, 0.02 * abs(S(w)), 0), 'body': (0.45, 0, 0.06 * S(w)), 'head': (-0.4, 0, 0), 'leg_L': (-0.9 * S(w), 0, 0), 'leg_R': (0.9 * S(w), 0, 0),
                'foot_L': (0.8 * max(0, C(w)), 0, 0), 'foot_R': (0.8 * max(0, -C(w)), 0, 0), 'wing_L': (0, 0, 0.5 * f), 'wing_R': (0, 0, -0.5 * f), 'tail': (-0.25, 0, 0)}
    def attack(t):
        c = ease(t / 0.3) * (1 - ease((t - 0.4) / 0.1)); p = bump(t, 0.38, 0.6); f = bump(t, 0.1, 0.8)
        return {'@root': (0, 0.07 * f, 0.08 * p), 'body': (-0.35 * c + 0.4 * p, 0, 0), 'head': (-0.3 * c + 1.0 * p, 0, 0),
                'wing_L': (0, 0, 1.2 * f * (0.7 + 0.3 * S(t * 40))), 'wing_R': (0, 0, -1.2 * f * (0.7 + 0.3 * S(t * 40))), 'leg_L': (-0.5 * f, 0, 0), 'leg_R': (-0.3 * f, 0, 0)}
    def hit(t):
        k = bump(t, 0, 0.5); return {'@root': (0, 0.03 * k, -0.06 * k), 'body': (-0.3 * k, 0, 0), 'head': (-0.4 * k, 0.3 * k, 0), 'wing_L': (0, 0, 0.9 * k), 'wing_R': (0, 0, -0.9 * k)}
    def defeat(t):
        k = ease(t / 0.6)
        return {'root': (0, 0, 1.4 * k), '@root': (0, -0.08 * k, 0), 'head': (0.4 * k, 0, 0.3 * k), 'leg_L': (-0.6 * k, 0, 0), 'leg_R': (-0.6 * k, 0, 0), 'wing_L': (0, 0, 0.35 * k)}
    def happy(t):  # a dust-bath shake: fluff up and shiver
        k = bump(t, 0.05, 0.95); sh_ = S(t * 45) * k
        return {'@root': (0, 0.01 * k, 0), 'body': (0, 0.12 * sh_, 0.06 * sh_), 'wing_L': (0, 0, 0.35 * k), 'wing_R': (0, 0, -0.35 * k), 'head': (0, -0.15 * sh_, 0), 'tail': (-0.2 * k, 0, 0)}
    anims = {'idle_loop': (2.4, idle), 'walk_loop': (0.55, walk), 'run_loop': (0.34, run), 'attack': (0.9, attack), 'hit': (0.5, hit), 'defeat': (1.4, defeat), 'happy': (1.0, happy)}
    return Creature('Chicken', bones, sh, P, eyes, anims, cell=0.0035, tris=10000, rules=rules, fur=0.06, strands=(170, 0.22, 2)), ('#c9761f', 'round')


# ---------------- Rat: a big brown sewer rat ----------------
def rat():
    P = {'fur': ('#5e5044', 0.85), 'belly': ('#a8998a', 0.85), 'pink': ('#b88a86', 0.55), 'nose': ('#9a5a5c', 0.4), 'ear': ('#8a6a68', 0.6), 'claw': ('#2a2220', 0.5)}
    bones = quad_bones(hip=(0, 0.085, -0.07), chest=(0, 0.08, 0.05), neck=(0, 0.09, 0.1), head=(0, 0.095, 0.13),
                       legs={'front': (0.035, 0.06, 0.07), 'back': (0.042, 0.06, -0.09)}, tail=((0, 0.06, -0.17), (0, 0.025, -0.32)), ears=(0.03, 0.125, 0.115))
    sh = [E((0, 0.085, -0.07), (0.065, 0.068, 0.11), 'hips', 'fur'), E((0, 0.08, 0.04), (0.05, 0.056, 0.08), 'chest', 'fur', k=0.04),
          E((0, 0.06, -0.01), (0.045, 0.035, 0.11), 'chest', 'belly', k=0.03),
          E((0, 0.095, 0.112), (0.036, 0.036, 0.042), 'head', 'fur', k=0.03),
          Cn((0, 0.092, 0.13), (0, 0.074, 0.205), 0.03, 0.009, 'head', 'fur', k=0.02),
          E((0, 0.074, 0.207), (0.007, 0.006, 0.005), 'head', 'nose', k=0.003)]
    sh += mirror(lambda x, s: [E((0.03 * x, 0.126, 0.098), (0.014, 0.015, 0.004), f'ear_{s}', 'ear', k=0.008, rot=rotY(0.6 * x) @ rotX(-0.2)),
                               Cn((0.035 * x, 0.06, 0.07), (0.035 * x, 0.008, 0.085), 0.011, 0.006, f'front_upper_{s}', 'fur', k=0.015),
                               E((0.035 * x, 0.004, 0.092), (0.008, 0.005, 0.013), f'front_lower_{s}', 'pink', k=0.006),
                               E((0.045 * x, 0.075, -0.09), (0.03, 0.045, 0.05), f'back_upper_{s}', 'fur', k=0.03),
                               Cn((0.045 * x, 0.05, -0.1), (0.042 * x, 0.008, -0.08), 0.011, 0.006, f'back_upper_{s}', 'fur', k=0.015),
                               E((0.042 * x, 0.004, -0.06), (0.008, 0.005, 0.022), f'back_lower_{s}', 'pink', k=0.006)])
    sh += [Cn((0, 0.07, -0.17), (0, 0.035, -0.3), 0.011, 0.007, 'tail1', 'pink', k=0.012), Cn((0, 0.035, -0.3), (0, 0.025, -0.47), 0.007, 0.002, 'tail2', 'pink', k=0.006)]
    rules = [('pink', lambda p, n: (p[..., 2] < -0.165) * 1.0)]  # bare tail
    eyes = side_eyes('head', (0.0, 0.102, 0.13), (0.85, 0.35, 0.6), (0.0075, 0.0075, 0.0045), fwd=0.2)
    DEF_SINK[0] = 0.05
    return Creature('Rat', bones, sh, P, eyes, quad_anims(stride=0.6, bounce=0.008, T_walk=0.4, wag=0.15), cell=0.0022, tris=9000,
                    rules=rules, fur=0.08, strands=(320, 0.25, 2), scale=1.35), ('#0d0907', 'round')


# ---------------- Wolves: a grey timber wolf and its kin ----------------
def wolf(variant='wolf'):
    pal = {'wolf': ('#7a7266', '#d6ccba', '#3e3934'), 'hollow': ('#8e928e', '#c4c7c2', '#565a57'),
           'alpha': ('#a9adb0', '#eeeae2', '#6a6e72'), 'dire': ('#4a433d', '#7d7266', '#25211e')}[variant]
    P = {'fur': (pal[0], 0.85), 'cream': (pal[1], 0.85), 'dark': (pal[2], 0.85), 'nose': ('#181412', 0.35), 'pad': ('#2a2420', 0.6),
         'inner': ('#8a6a62', 0.7), 'lip': ('#1e1816', 0.5), 'glow': ('#7fffd0', 0.6, 1.0), 'fang': ('#efe6d2', 0.4)}
    bones = quad_bones(hip=(0, 0.68, -0.36), chest=(0, 0.72, 0.2), neck=(0, 0.82, 0.4), head=(0, 0.9, 0.55),
                       legs={'front': (0.1, 0.62, 0.27), 'back': (0.1, 0.62, -0.4)}, tail=((0, 0.74, -0.56), (0, 0.55, -0.72)), ears=(0.06, 1.0, 0.54))
    sh = [E((0, 0.7, 0.1), (0.15, 0.235, 0.28), 'chest', 'fur', rot=rotX(0.1)),
          E((0, 0.7, -0.3), (0.125, 0.155, 0.21), 'hips', 'fur', k=0.12),
          Cn((0, 0.76, 0.3), (0, 0.88, 0.5), 0.13, 0.085, 'neck', 'fur', k=0.07),
          E((0, 0.79, 0.36), (0.13, 0.16, 0.11), 'neck', 'fur', k=0.07),  # throat ruff
          E((0, 0.93, 0.55), (0.098, 0.09, 0.105), 'head', 'fur', k=0.04),
          Cn((0, 0.9, 0.6), (0, 0.872, 0.81), 0.066, 0.034, 'head', 'fur', k=0.04),
          E((0, 0.885, 0.815), (0.021, 0.017, 0.015), 'head', 'nose', k=0.008)]
    def side(x, s):
        return [E((0.07 * x, 0.9, 0.58), (0.045, 0.04, 0.065), 'head', 'fur', k=0.035),  # cheek
                Cn((0.058 * x, 0.98, 0.525), (0.08 * x, 1.1, 0.51), 0.043, 0.006, f'ear_{s}', 'fur', k=0.02),
                Cn((0.06 * x, 0.985, 0.54), (0.078 * x, 1.085, 0.525), 0.027, 0.004, f'ear_{s}', 'inner', k=0.0),
                Cn((0.1 * x, 0.72, 0.22), (0.1 * x, 0.36, 0.26), 0.072, 0.042, f'front_upper_{s}', 'fur', k=0.06),
                Cn((0.1 * x, 0.36, 0.26), (0.1 * x, 0.04, 0.28), 0.036, 0.029, f'front_lower_{s}', 'fur', k=0.02),
                E((0.1 * x, 0.025, 0.3), (0.032, 0.025, 0.045), f'front_lower_{s}', 'fur', k=0.02),
                E((0.1 * x, 0.6, -0.36), (0.08, 0.15, 0.12), f'back_upper_{s}', 'fur', k=0.06),
                Cn((0.1 * x, 0.55, -0.38), (0.1 * x, 0.32, -0.48), 0.058, 0.034, f'back_upper_{s}', 'fur', k=0.04),
                Cn((0.1 * x, 0.32, -0.48), (0.1 * x, 0.04, -0.42), 0.032, 0.028, f'back_lower_{s}', 'fur', k=0.02),
                E((0.1 * x, 0.025, -0.39), (0.032, 0.025, 0.045), f'back_lower_{s}', 'fur', k=0.02)]
    sh += mirror(side)
    sh += [Cn((0, 0.74, -0.5), (0, 0.62, -0.68), 0.045, 0.062, 'tail1', 'fur', k=0.05),
           Cn((0, 0.62, -0.68), (0, 0.42, -0.78), 0.062, 0.02, 'tail2', 'fur', k=0.03)]
    def ss(v, lo, hi): return np.clip((v - lo) / (hi - lo), 0, 1)  # soft step
    X, Y, Z = (lambda p: np.abs(p[..., 0])), (lambda p: p[..., 1]), (lambda p: p[..., 2])
    def saddle(p, n): return ss(Y(p), 0.78, 0.86) * ss(Z(p), -0.6, -0.5) * ss(-Z(p), -0.4, -0.3)
    def underside(p, n): return ss(-n[..., 1], 0.1, 0.5) * ss(-Y(p), -0.82, -0.74)
    def muzzle_under(p, n): return ss(-Y(p), -0.885, -0.865) * ss(Z(p), 0.55, 0.62)
    def throat(p, n): return ss(n[..., 2], 0.1, 0.6) * ss(-Y(p), -0.88, -0.82) * ss(Z(p), 0.18, 0.3) * ss(Y(p), 0.5, 0.6) * ss(-X(p), -0.12, -0.06)
    def cheeks(p, n): return ss(X(p), 0.055, 0.08) * ss(-np.abs(Y(p) - 0.885), -0.045, -0.025) * ss(Z(p), 0.5, 0.56) * ss(-Z(p), -0.72, -0.66)
    def tail_tip(p, n): return ss(-Z(p), 0.7, 0.76)
    def lips(p, n): return ss(-np.abs(Y(p) - (0.868 - 0.25 * np.clip(0.8 - Z(p), 0, 1) ** 2 * 3)), -0.003, -0.0015) * ss(Z(p), 0.66, 0.68) * ss(-Z(p), -0.8, -0.78)
    rules = [('cream', underside), ('cream', muzzle_under), ('cream', throat), ('cream', cheeks), ('dark', saddle), ('dark', tail_tip), ('lip', lips)]
    glow = None
    if variant == 'hollow':
        rules.append(('glow', lambda p, n: np.clip(1 - np.abs(vnoise(p, 14, 7) - 0.5) / 0.012, 0, 1) * (vnoise(p, 5, 9) > 0.55) * (p[..., 1] > 0.3)))
        glow = '#7fffd0'
    if variant == 'dire':
        for i in range(8):  # a shaggy dark mane over the shoulders
            z = 0.42 - i * 0.09; y = 0.93 - i * 0.025
            sh.append(Cn((0, y - 0.08, z), (0, y + 0.05, z - 0.12), 0.07, 0.015, 'neck' if i < 3 else 'chest', 'dark', k=0.05))
        sh += mirror(lambda x, s: [Cn((0.024 * x, 0.86, 0.75), (0.026 * x, 0.83, 0.755), 0.007, 0.002, 'head', 'fang', k=0.002)])
    if variant == 'alpha':
        sh += [E((0, 0.82, 0.34), (0.16, 0.17, 0.12), 'neck', 'cream', k=0.07)]
    eyes = side_eyes('head', (0.0, 0.95, 0.585), (0.62, 0.12, 0.8), (0.014, 0.011, 0.007), fwd=0.3, glow=variant == 'hollow')
    name = {'wolf': 'Wolf', 'hollow': 'HollowWolf', 'alpha': 'AlphaWolf', 'dire': 'DireWolf'}[variant]
    iris = {'wolf': '#c08a2e', 'hollow': '#9ff5e0', 'alpha': '#a8c8e0', 'dire': '#d0601e'}[variant]
    return Creature(name, bones, sh, P, eyes, quad_anims(stride=0.45, bounce=0.015, T_walk=0.9, wag=0.12), cell=0.009, tris=14000, rules=rules,
                    fur=0.1, strands=(110, 0.28, 2), glow=glow, scale={'wolf': 1.0, 'hollow': 1.0, 'alpha': 1.2, 'dire': 1.5}[variant]), (iris, 'round')


# ---------------- Boar: a bristly wild boar ----------------
def boar():
    P = {'hide': ('#4e4136', 0.9), 'grey': ('#6d6258', 0.9), 'mane': ('#2a221c', 0.95), 'snout': ('#4a3a34', 0.6), 'disc': ('#2c2422', 0.45),
         'ivory': ('#e6dcc4', 0.4), 'hoof': ('#1e1a18', 0.5), 'inner': ('#6a524a', 0.7)}
    bones = quad_bones(hip=(0, 0.5, -0.3), chest=(0, 0.55, 0.15), neck=(0, 0.6, 0.32), head=(0, 0.58, 0.42),
                       legs={'front': (0.12, 0.42, 0.2), 'back': (0.11, 0.42, -0.34)}, tail=((0, 0.6, -0.52), (0, 0.45, -0.57)), ears=(0.09, 0.74, 0.4))
    sh = [E((0, 0.56, 0.05), (0.2, 0.26, 0.36), 'chest', 'hide', rot=rotX(0.12)),  # deep, heavy front end
          E((0, 0.52, -0.3), (0.16, 0.19, 0.2), 'hips', 'hide', k=0.12),
          E((0, 0.6, 0.38), (0.15, 0.17, 0.16), 'head', 'hide', k=0.08),
          Cn((0, 0.6, 0.45), (0, 0.5, 0.66), 0.115, 0.05, 'head', 'hide', k=0.05),  # a wedge of a face
          Cn((0, 0.52, 0.6), (0, 0.49, 0.67), 0.055, 0.048, 'head', 'snout', k=0.02),
          E((0, 0.49, 0.675), (0.048, 0.042, 0.012), 'head', 'disc', k=0.012)]
    def side(x, s):
        return [Cn((0.05 * x, 0.47, 0.6), (0.075 * x, 0.54, 0.62), 0.011, 0.003, 'head', 'ivory', k=0.004),
                Cn((0.08 * x, 0.7, 0.4), (0.12 * x, 0.79, 0.37), 0.035, 0.008, f'ear_{s}', 'mane', k=0.02),
                Cn((0.12 * x, 0.5, 0.19), (0.12 * x, 0.2, 0.2), 0.065, 0.032, f'front_upper_{s}', 'hide', k=0.06),
                Cn((0.12 * x, 0.2, 0.2), (0.12 * x, 0.03, 0.21), 0.028, 0.024, f'front_lower_{s}', 'hide', k=0.02),
                E((0.11 * x, 0.46, -0.34), (0.07, 0.13, 0.1), f'back_upper_{s}', 'hide', k=0.06),
                Cn((0.11 * x, 0.4, -0.36), (0.11 * x, 0.2, -0.4), 0.045, 0.028, f'back_upper_{s}', 'hide', k=0.04),
                Cn((0.11 * x, 0.2, -0.4), (0.11 * x, 0.03, -0.37), 0.026, 0.024, f'back_lower_{s}', 'hide', k=0.02)]
    sh += mirror(side)
    for i in range(10):  # a ridge of stiff bristles along the spine
        z = 0.4 - i * 0.085; y = 0.83 - 0.012 * i - (0.04 if i > 7 else 0)
        sh.append(Cn((0, y - 0.07, z), (0, y + 0.02, z - 0.07), 0.045, 0.01, 'head' if i < 2 else ('chest' if i < 6 else 'hips'), 'mane', k=0.04))
    sh += [Cn((0, 0.6, -0.5), (0, 0.45, -0.56), 0.015, 0.008, 'tail1', 'hide', k=0.01), E((0, 0.43, -0.565), (0.015, 0.03, 0.015), 'tail2', 'mane', k=0.01)]
    rules = [('hoof', lambda p, n: (p[..., 1] < 0.06) * 1.0), ('grey', lambda p, n: np.clip((vnoise(p, 6, 3) - 0.55) / 0.1, 0, 1) * np.clip((p[..., 2] - 0.25) / 0.1, 0, 1) * np.clip((p[..., 1] - 0.45) / 0.1, 0, 1))]
    eyes = side_eyes('head', (0.0, 0.64, 0.45), (0.75, 0.25, 0.65), (0.011, 0.01, 0.006), fwd=0.25)
    return Creature('Boar', bones, sh, P, eyes, quad_anims(stride=0.4, bounce=0.015, T_walk=0.8, wag=0.3, heavy=True), cell=0.008, tris=13000, rules=rules,
                    fur=0.14, strands=(140, 0.35, 2)), ('#3a2416', 'round')


# ---------------- Cow: a black and white dairy cow ----------------
def cow():
    P = {'white': ('#ece8df', 0.85), 'black': ('#25221f', 0.85), 'muzzle': ('#c4968c', 0.55), 'horn': ('#ddd1b6', 0.45), 'hoof': ('#2e2824', 0.5),
         'udder': ('#e2a8a0', 0.6), 'tuft': ('#25221f', 0.9), 'inner': ('#c99088', 0.7), 'nose': ('#9a6a66', 0.4)}
    bones = quad_bones(hip=(0, 0.98, -0.5), chest=(0, 1.0, 0.25), neck=(0, 1.1, 0.55), head=(0, 1.18, 0.72),
                       legs={'front': (0.17, 0.8, 0.34), 'back': (0.17, 0.82, -0.55)}, tail=((0, 1.22, -0.8), (0, 0.8, -0.86)), ears=(0.13, 1.24, 0.74))
    sh = [E((0, 0.98, -0.08), (0.3, 0.34, 0.66), 'chest', 'white'),  # deep barrel
          E((0, 1.05, -0.55), (0.25, 0.22, 0.25), 'hips', 'white', k=0.12),
          E((0, 1.07, 0.35), (0.22, 0.27, 0.22), 'chest', 'white', k=0.12),  # shoulders
          Cn((0, 1.08, 0.45), (0, 1.17, 0.68), 0.17, 0.12, 'neck', 'white', k=0.08),
          E((0, 0.88, 0.5), (0.08, 0.17, 0.12), 'neck', 'white', k=0.08),  # dewlap
          E((0, 1.22, 0.72), (0.12, 0.13, 0.13), 'head', 'white', k=0.06),
          Cn((0, 1.18, 0.78), (0, 1.02, 0.98), 0.1, 0.08, 'head', 'white', k=0.05),  # long face
          E((0, 1.01, 0.99), (0.085, 0.065, 0.05), 'head', 'muzzle', k=0.04),
          E((0, 1.21, -0.72), (0.06, 0.03, 0.05), 'hips', 'white', k=0.05)]  # tail head
    def side(x, s):
        return [Cn((0.09 * x, 1.31, 0.7), (0.15 * x, 1.35, 0.72), 0.025, 0.012, 'head', 'horn', k=0.015),
                Cn((0.15 * x, 1.35, 0.72), (0.17 * x, 1.4, 0.76), 0.012, 0.005, 'head', 'horn', k=0.005),
                E((0.19 * x, 1.24, 0.72), (0.08, 0.03, 0.05), f'ear_{s}', 'white', k=0.03, rot=rotZ(0.15 * x)),
                E((0.2 * x, 1.235, 0.735), (0.055, 0.018, 0.02), f'ear_{s}', 'inner', k=0.0, rot=rotZ(0.15 * x)),
                E((0.2 * x, 1.12, -0.6), (0.06, 0.05, 0.06), 'hips', 'white', k=0.08),  # hip bones
                Cn((0.17 * x, 0.95, 0.32), (0.17 * x, 0.4, 0.36), 0.11, 0.06, f'front_upper_{s}', 'white', k=0.08),
                Cn((0.17 * x, 0.4, 0.36), (0.17 * x, 0.05, 0.37), 0.055, 0.05, f'front_lower_{s}', 'white', k=0.03),
                E((0.17 * x, 0.04, 0.38), (0.06, 0.04, 0.07), f'front_lower_{s}', 'hoof', k=0.02),
                E((0.17 * x, 0.82, -0.52), (0.12, 0.22, 0.17), f'back_upper_{s}', 'white', k=0.08),
                Cn((0.17 * x, 0.72, -0.55), (0.17 * x, 0.4, -0.66), 0.08, 0.055, f'back_upper_{s}', 'white', k=0.05),
                Cn((0.17 * x, 0.4, -0.66), (0.17 * x, 0.05, -0.6), 0.052, 0.05, f'back_lower_{s}', 'white', k=0.03),
                E((0.17 * x, 0.04, -0.59), (0.06, 0.04, 0.07), f'back_lower_{s}', 'hoof', k=0.02)]
    sh += mirror(side)
    sh += [E((0, 0.68, -0.38), (0.12, 0.09, 0.13), 'hips', 'udder', k=0.04)]
    sh += [Cn((0.035 * x, 0.6, -0.38 + dz), (0.035 * x, 0.54, -0.38 + dz), 0.014, 0.01, 'hips', 'udder', k=0.008) for x in (1, -1) for dz in (0.05, -0.05)]
    sh += [Cn((0, 1.2, -0.76), (0, 0.65, -0.86), 0.025, 0.014, 'tail1', 'white', k=0.03), E((0, 0.58, -0.87), (0.035, 0.09, 0.035), 'tail2', 'tuft', k=0.03)]
    def ss(v, lo, hi): return np.clip((v - lo) / (hi - lo), 0, 1)
    def patches(p, n):
        v = vnoise(p * V(1, 1.3, 0.9), 2.6, 4) + 0.15 * vnoise(p, 9, 5)
        return ss(v, 0.6, 0.63) * ss(p[..., 1], 0.3, 0.5) * ss(-np.abs(p[..., 2] - 0.4), -0.7, -0.1)
    def face_blaze(p, n): return ss(p[..., 2], 0.7, 0.75) * ss(np.abs(p[..., 0]), 0.05, 0.08) * ss(-np.abs(p[..., 0]), -0.14, -0.12) * ss(p[..., 1], 1.05, 1.1)
    def tail_dark(p, n): return ss(-p[..., 2], 0.78, 0.82) * ss(-p[..., 1], -1.0, -0.9)
    rules = [('black', patches), ('black', face_blaze), ('black', tail_dark), ('nose', lambda p, n: ss(p[..., 2], 1.045, 1.055) * ss(p[..., 1], 0.99, 1.01))]
    eyes = side_eyes('head', (0.0, 1.22, 0.74), (0.85, 0.2, 0.45), (0.022, 0.02, 0.012), fwd=0.15)
    return Creature('Cow', bones, sh, P, eyes, quad_anims(stride=0.32, bounce=0.012, T_walk=1.2, wag=0.4, heavy=True), cell=0.012, tris=15000,
                    rules=rules, fur=0.06, strands=(80, 0.15, 2)), ('#2a1c14', 'bar')


# ---------------- Giant bat: furry body, leathery wings on long fingers ----------------
def bat():
    P = {'fur': ('#3e2c24', 0.9), 'chest': ('#6a5040', 0.9), 'wing': ('#2e2224', 0.6), 'bone': ('#5a4440', 0.55), 'inner': ('#a8706a', 0.7),
         'fang': ('#f2ead8', 0.4), 'nose': ('#2a1a1e', 0.45), 'claw': ('#1a1414', 0.4)}
    H = 1.0
    bones = [('root', None, (0, H, 0)), ('body', 'root', (0, H, 0)), ('head', 'body', (0, H + 0.1, 0.04)),
             ('ear_L', 'head', (0.05, H + 0.2, 0.03)), ('ear_R', 'head', (-0.05, H + 0.2, 0.03)),
             ('wing1_L', 'body', (0.07, H + 0.05, 0)), ('wing2_L', 'wing1_L', (0.3, H + 0.08, -0.02)), ('wing1_R', 'body', (-0.07, H + 0.05, 0)), ('wing2_R', 'wing1_R', (-0.3, H + 0.08, -0.02)),
             ('foot_L', 'body', (0.04, H - 0.1, -0.02)), ('foot_R', 'body', (-0.04, H - 0.1, -0.02))]
    sh = [E((0, H - 0.01, -0.01), (0.075, 0.12, 0.07), 'body', 'fur'),
          E((0, H + 0.02, 0.035), (0.06, 0.08, 0.04), 'body', 'chest', k=0.04),
          E((0, H + 0.115, 0.03), (0.062, 0.058, 0.06), 'head', 'fur', k=0.04),
          Cn((0, H + 0.105, 0.06), (0, H + 0.09, 0.105), 0.035, 0.02, 'head', 'fur', k=0.02),  # snout
          E((0, H + 0.098, 0.11), (0.022, 0.016, 0.012), 'head', 'nose', k=0.01),
          Cn((0, H + 0.11, 0.115), (0, H + 0.14, 0.11), 0.012, 0.003, 'head', 'nose', k=0.006)]  # nose leaf
    def wing(x, s):
        o = [Cn((0.05 * x, H + 0.05, 0), (0.3 * x, H + 0.08, -0.02), 0.016, 0.01, f'wing1_{s}', 'bone', k=0.012),
             E((0.18 * x, H + 0.06, -0.03), (0.13, 0.003, 0.06), f'wing1_{s}', 'wing', k=0.008),  # arm membrane
             Cn((0.035 * x, H + 0.15, 0.02), (0.075 * x, H + 0.27, 0.0), 0.04, 0.008, f'ear_{s}', 'fur', k=0.02),
             Cn((0.04 * x, H + 0.155, 0.032), (0.072 * x, H + 0.25, 0.012), 0.024, 0.004, f'ear_{s}', 'inner', k=0.0),
             Cn((0.016 * x, H + 0.085, 0.1), (0.016 * x, H + 0.06, 0.1), 0.006, 0.0015, 'head', 'fang', k=0.002),
             Cn((0.035 * x, H - 0.08, -0.02), (0.04 * x, H - 0.14, -0.01), 0.012, 0.007, f'foot_{s}', 'fur', k=0.01),
             Cn((0.04 * x, H - 0.14, -0.01), (0.04 * x, H - 0.16, 0.01), 0.005, 0.002, f'foot_{s}', 'claw', k=0.003),
             Cn((0.3 * x, H + 0.08, -0.02), (0.31 * x, H + 0.11, 0.02), 0.008, 0.002, f'wing2_{s}', 'claw', k=0.003)]  # thumb claw
        tips = []
        for a, ln in ((0.35, 0.3), (-0.05, 0.34), (-0.5, 0.3), (-0.95, 0.24)):
            tip = (0.3 * x + math.cos(a) * ln * x, H + 0.08 + math.sin(a) * 0.03, -0.02 + math.sin(a) * ln * 0.7)
            tips.append(tip)
            o.append(Cn((0.3 * x, H + 0.082, -0.02), tip, 0.009, 0.004, f'wing2_{s}', 'bone', k=0.003))
        # membrane: thin panels between each pair of fingers, scalloped at the edge
        pts = tips + [(0.08 * x, H + 0.03, -0.1)]
        for a, b in zip(pts[:-1], pts[1:]):
            c = ((a[0] + b[0] + 0.3 * x) / 3, (a[1] + b[1] + H + 0.08) / 3 - 0.004, (a[2] + b[2] - 0.02) / 3)
            for t in (0.35, 0.7):
                q = tuple(c[i] + (0.5 * (a[i] + b[i]) - c[i]) * t for i in range(3))
                span = math.dist(a, b) * (0.55 - 0.2 * t); o.append(E(q, (span, 0.003, span * 0.8), f'wing2_{s}', 'wing', k=0.008,
                                                                       rot=rotY(math.atan2(b[0] - a[0], b[2] - a[2]) - math.pi / 2)))
            o.append(E(c, (0.09, 0.003, 0.07), f'wing2_{s}', 'wing', k=0.008))
        return o
    sh += mirror(wing)
    from creatures2 import bat as old_bat
    anims = old_bat()[0].anims
    eyes = side_eyes('head', (0.0, H + 0.125, 0.03), (0.55, 0.15, 0.85), (0.011, 0.011, 0.006), fwd=0.35)
    return Creature('GiantBat', bones, sh, P, eyes, anims, cell=0.0035, tris=12000, rules=[], fur=0.1, strands=(260, 0.2, 1), ground=False), ('#1a0e10', 'round')


# ---------------- Spiders: hairy, long-legged, eight eyes ----------------
SPIDER_LEGS3 = [((0.06, 0.18, 0.08), (0.22, 0.34, 0.22), (0.33, 0.0, 0.36)), ((0.07, 0.18, 0.04), (0.27, 0.34, 0.1), (0.42, 0.0, 0.14)),
                ((0.07, 0.18, -0.01), (0.27, 0.33, -0.07), (0.41, 0.0, -0.12)), ((0.06, 0.18, -0.05), (0.22, 0.32, -0.2), (0.33, 0.0, -0.36))]
def spider(kind):
    from creatures2 import bug_bones, bug_legs, bug_anims
    pal = {'cave': ('#5e4632', '#9c7e5a', '#3a2c20'), 'giant': ('#1c1a1c', '#3a3438', '#141214'), 'thornmother': ('#2e2434', '#56465e', '#1e1822')}[kind]
    P = {'body': (pal[0], 0.7), 'light': (pal[1], 0.75), 'leg': (pal[2], 0.7), 'mark': ('#c8261e', 0.45), 'fang': ('#1a1210', 0.35), 'palp': (pal[2], 0.7),
         'thorn': ('#2c3422', 0.6), 'crown': ('#3b2a1e', 0.5), 'glow': ('#7fffd0', 0.6, 1.0)}
    bones = bug_bones((0, 0.18, 0.02), (0, 0.22, -0.16), (0, 0.19, 0.11), [(l[0], l[1]) for l in SPIDER_LEGS3])
    sh = [E((0, 0.185, 0.04), (0.085, 0.055, 0.1), 'body', 'body'),  # flat cephalothorax
          E((0, 0.19, 0.12), (0.06, 0.05, 0.05), 'head', 'body', k=0.03),
          Cn((0, 0.19, -0.04), (0, 0.21, -0.08), 0.03, 0.04, 'abdomen', 'body', k=0.03),  # waist
          E((0, 0.23, -0.2), (0.12, 0.1, 0.15), 'abdomen', 'body', k=0.03)]
    sh += mirror(lambda x, s: [Cn((0.022 * x, 0.18, 0.15), (0.02 * x, 0.12, 0.17), 0.02, 0.012, 'head', 'body', k=0.008),  # chelicerae
                               Cn((0.02 * x, 0.12, 0.17), (0.012 * x, 0.1, 0.16), 0.008, 0.002, 'head', 'fang', k=0.002),
                               Cn((0.04 * x, 0.17, 0.14), (0.07 * x, 0.2, 0.2), 0.012, 0.01, 'head', 'palp', k=0.006),  # pedipalps
                               Cn((0.07 * x, 0.2, 0.2), (0.075 * x, 0.12, 0.24), 0.01, 0.009, 'head', 'palp', k=0.004)])
    sh += bug_legs(SPIDER_LEGS3, 'leg', 0.022, 0.017, 0.007, k=0.012)
    def ss(v, lo, hi): return np.clip((v - lo) / (hi - lo), 0, 1)
    def leg_bands(p, n):  # pale rings at the joints
        r = np.hypot(p[..., 0], p[..., 2]); return ss(np.sin(r * 38 + 1.0), 0.75, 0.95) * ss(-p[..., 1], -0.33, -0.3) * ss(r, 0.13, 0.16)
    rules = [('light', leg_bands)]
    if kind == 'cave':  # wolf-spider stripes
        rules += [('light', lambda p, n: ss(0.5 - np.abs(np.abs(p[..., 0]) - 0.035) / 0.012, 0, 0.5) * ss(p[..., 1], 0.2, 0.22) * ss(p[..., 2], -0.06, -0.02)),
                  ('light', lambda p, n: ss(np.sin(p[..., 2] * 55), 0.6, 0.9) * ss(-np.abs(p[..., 0]), -0.05, -0.02) * ss(-p[..., 2], 0.1, 0.14) * ss(p[..., 1], 0.27, 0.3))]
    elif kind == 'thornmother':  # a back of thorns, a crown of thorns, and glowing veins
        for i in range(12):
            a = i / 12 * TAU; z = -0.2 + 0.1 * math.cos(a); x = 0.08 * math.sin(a)
            sh.append(Cn((x, 0.3, z), (x * 1.6, 0.42 + 0.03 * (i % 2), z * 1.1 - 0.02), 0.016, 0.003, 'abdomen', 'thorn', k=0.01))
        for i in range(5):
            a = (i / 4 - 0.5) * 2.2; sh.append(Cn((0.045 * math.sin(a), 0.23, 0.11 + 0.025 * math.cos(a)), (0.06 * math.sin(a), 0.3, 0.1 + 0.025 * math.cos(a)), 0.01, 0.002, 'head', 'crown', k=0.006))
        rules.append(('glow', lambda p, n: np.clip(1 - np.abs(vnoise(p, 26, 3) - 0.5) / 0.012, 0, 1) * ss(vnoise(p, 7, 5), 0.48, 0.52) * ss(p[..., 1], 0.12, 0.14)))
    else:  # red hourglass on the back
        def hourglass(p, n):
            z = p[..., 2] + 0.2; w = 0.008 + 0.35 * np.abs(z)
            return ss(w - np.abs(p[..., 0]), 0, 0.004) * ss(0.07 - np.abs(z), 0, 0.01) * ss(p[..., 1], 0.3, 0.31)
        rules.append(('mark', hourglass))
    q = kind == 'thornmother'
    eyes = side_eyes('head', (0.0, 0.2, 0.12), (0.22, 0.25, 1), (0.012, 0.012, 0.006), fwd=0.6, glow=q)
    eyes += side_eyes('head', (0.0, 0.2, 0.12), (0.5, 0.45, 0.75), (0.007, 0.007, 0.004), fwd=0.4, glow=q)
    eyes += side_eyes('head', (0.0, 0.2, 0.1), (0.7, 0.7, 0.3), (0.008, 0.008, 0.004), fwd=0.1, glow=q)
    eyes += side_eyes('head', (0.0, 0.2, 0.12), (0.12, 0.05, 1), (0.006, 0.006, 0.003), fwd=0.6, glow=q)
    name = {'cave': 'CaveSpider', 'giant': 'GiantSpider', 'thornmother': 'Thornmother'}[kind]
    return Creature(name, bones, sh, P, eyes, bug_anims(4, T_walk=0.6, sink=0.1), cell=0.003, tris=14000, rules=rules, fur=0.12,
                    strands=(420, 0.3, 1), scale={'cave': 1.0, 'giant': 2.0, 'thornmother': 5.0}[kind], glow='#7fffd0' if q else None), ('#b8fff0' if q else '#0c0808', 'round')


# ---------------- Beetles: wing cases, a split down the back, feelers ----------------
BEETLE_LEGS3 = [((0.06, 0.09, 0.1), (0.16, 0.15, 0.16), (0.23, 0.0, 0.25)), ((0.07, 0.09, 0.02), (0.19, 0.15, 0.02), (0.28, 0.0, 0.03)),
                ((0.06, 0.09, -0.06), (0.16, 0.15, -0.14), (0.24, 0.0, -0.25))]
def beetle(kind):
    from creatures2 import bug_bones, bug_legs, bug_anims
    titan = kind == 'titan'
    P = {'shell': ('#7a1c12', 0.22) if not titan else ('#8f8a80', 0.75), 'dark': ('#1e1412', 0.3) if not titan else ('#5a564e', 0.8),
         'belly': ('#ff8a2f', 0.4, 1.0) if not titan else ('#6e6a62', 0.8), 'leg': ('#1e1412', 0.35) if not titan else ('#4e4a44', 0.8),
         'spot': ('#ffb347', 0.3, 1.0), 'glow': ('#7fffd0', 0.6, 1.0), 'horn': ('#2a1a14', 0.3) if not titan else ('#6a665e', 0.7)}
    bones = bug_bones((0, 0.12, 0.04), (0, 0.14, -0.1), (0, 0.11, 0.17), [(l[0], l[1]) for l in BEETLE_LEGS3])
    sh = [E((0, 0.13, -0.09), (0.14, 0.095, 0.19), 'abdomen', 'shell'),  # wing cases
          E((0, 0.09, -0.07), (0.12, 0.045, 0.17), 'abdomen', 'belly', k=0.02),
          E((0, 0.125, 0.09), (0.11, 0.065, 0.065), 'body', 'dark', k=0.015),  # pronotum
          E((0, 0.11, 0.17), (0.06, 0.045, 0.045), 'head', 'dark', k=0.015),
          Cn((0, 0.13, 0.2), (0, 0.22, 0.27), 0.025, 0.006, 'head', 'horn', k=0.015),
          Cn((0, 0.22, 0.27), (0, 0.25, 0.25), 0.006, 0.002, 'head', 'horn', k=0.004)]
    sh += mirror(lambda x, s: [Cn((0.03 * x, 0.1, 0.2), (0.015 * x, 0.09, 0.24), 0.012, 0.003, 'head', 'dark', k=0.004),  # mandibles
                               Cn((0.035 * x, 0.12, 0.2), (0.08 * x, 0.15, 0.26), 0.005, 0.004, 'head', 'leg', k=0.003),  # feelers
                               Cn((0.08 * x, 0.15, 0.26), (0.13 * x, 0.16, 0.3), 0.004, 0.007, 'head', 'leg', k=0.003)])
    sh += bug_legs(BEETLE_LEGS3, 'leg', 0.018, 0.014, 0.006, k=0.01)
    def ss(v, lo, hi): return np.clip((v - lo) / (hi - lo), 0, 1)
    rules = [('dark', lambda p, n: ss(-np.abs(p[..., 0]), -0.005, -0.002) * ss(p[..., 1], 0.17, 0.19) * ss(-p[..., 2], -0.04, -0.02)),  # the split
             ('dark', lambda p, n: ss(np.sin(np.abs(p[..., 0]) * 90), 0.85, 0.98) * ss(p[..., 1], 0.15, 0.18) * ss(-p[..., 2], -0.03, 0.0) * 0.5)]  # grooves
    if titan:
        sh += [E((0.07 * x, 0.2 + 0.01 * i, -0.16 + 0.08 * i), (0.035, 0.03, 0.035), 'abdomen', 'shell', k=0.03) for x in (1, -1) for i in range(3)]
        rules.append(('glow', lambda p, n: np.clip(1 - np.abs(vnoise(p, 30, 11) - 0.5) / 0.012, 0, 1) * ss(p[..., 1], 0.11, 0.13)))
    else:
        rules.append(('spot', lambda p, n: ss(vnoise(p, 45, 6), 0.7, 0.74) * ss(p[..., 1], 0.15, 0.17)))
    eyes = side_eyes('head', (0.0, 0.12, 0.17), (0.8, 0.25, 0.6), (0.014, 0.014, 0.007), fwd=0.2, glow=titan)
    return Creature('DustTitan' if titan else 'FireBeetle', bones, sh, P, eyes, bug_anims(3, T_walk=0.5, sink=0.06, lift=0.4), cell=0.0025, tris=13000, rules=rules,
                    fur=0.03, scale=10.0 if titan else 1.0, glow='#7fffd0' if titan else '#ff8a2f'), ('#b8fff0' if titan else '#1a0804', 'round')


# ---------------- Magic creatures: the old shapes, made less cartoon ----------------
def _drop_rules(cr, *names): cr.rules = [r for r in cr.rules if r[0] not in names]

def slime():
    import creatures as C1
    cr, _ = C1.slime()
    _drop_rules(cr, 'cheek', 'mouth')
    cr.paints.update({'gel': ('#5fbf8e', 0.06), 'top': ('#a6e8c4', 0.05), 'bubble': ('#d8fbe8', 0.05)})
    cr.rules.append(('bubble', lambda p, n: np.clip((vnoise(p, 60, 8) - 0.8) / 0.03, 0, 1) * 0.7))
    for e in cr.eyes: e['r'] = (0.018, 0.02, 0.009); e['dir'] = (e['dir'][0] * 0.8, 0.25, 1)
    return cr, ('#1a2a20', 'round')

def wisp():
    import creatures2 as C2
    cr, _ = C2.wisp()
    _drop_rules(cr, 'mouth')
    for e in cr.eyes: e['r'] = (0.016, 0.02, 0.008)
    return cr, ('#2a4a6a', 'round')

def ghost():
    import creatures2 as C2
    cr, _ = C2.ghost(); H = 0.55
    _drop_rules(cr, 'mouth')
    cr.paints['hollow'] = ('#1a1a2a', 0.8, 0.0)
    cr.rules.append(('hollow', lambda p, n: np.clip(1 - np.hypot(p[..., 0] / 0.025, (p[..., 1] - H - 0.31) / 0.05), 0, 1) * 3 * (p[..., 2] > 0.1)))
    cr.rules.append(('shade', lambda p, n: np.clip((vnoise(p * V(1, 0.25, 1), 14, 9) - 0.5) * 3, 0, 1) * 0.5))  # folds in the shroud
    for e in cr.eyes: e['r'] = (0.02, 0.026, 0.01); e['glow'] = True
    return cr, ('#cfe0ff', 'round')

def primeval():
    import creatures2 as C2
    cr, _ = C2.primeval()
    _drop_rules(cr, 'mouth')
    for e in cr.eyes: e['r'] = (0.026, 0.026, 0.013)
    cr.fur = 0.18; cr.strands = (55, 0.4, 1)
    return cr, ('#2a1a10', 'round')

def frost_wyrm():
    import creatures2 as C2
    cr, _ = C2.frost_wyrm()
    _drop_rules(cr, 'mouth')
    cr.rules.append(('mouth', lambda p, n: (np.abs(p[..., 1] - (1.75 + 1.5 * p[..., 0] ** 2)) < 0.004) * (np.abs(p[..., 0]) < 0.11) * (p[..., 2] > 1.0) * 1.0))
    def scales(p, n):  # overlapping scale edges over the back, bands across the belly
        u = np.sin(p[..., 0] * 70) + np.sin(p[..., 2] * 70 + np.sin(p[..., 0] * 35) * 2)
        return np.clip((u - 1.4) * 3, 0, 1) * 0.5
    cr.rules.insert(0, ('dark', scales))
    cr.rules.append(('scale', lambda p, n: np.clip((np.sin(p[..., 2] * 40) - 0.8) * 4, 0, 1) * np.clip((-n[..., 1] - 0.3) * 3, 0, 1) * 0.5))
    for e in cr.eyes: e['r'] = (0.026, 0.028, 0.013)
    return cr, ('#8fe6ff', 'slit')

def deep_one():
    import creatures2 as C2
    cr, _ = C2.deep_one()
    for e in cr.eyes: e['r'] = (0.05, 0.055, 0.024)
    cr.rules.insert(0, ('fin', lambda p, n: np.clip((vnoise(p, 9, 21) - 0.6) * 6, 0, 1) * 0.6))  # mottled skin
    return cr, ('#b8fff0', 'round')


ALL = {'chicken': chicken, 'rat': rat, 'wolf': lambda: wolf(), 'hollow_wolf': lambda: wolf('hollow'), 'alpha_wolf': lambda: wolf('alpha'), 'dire_wolf': lambda: wolf('dire'), 'boar': boar, 'cow': cow, 'giant_bat': bat, 'cave_spider': lambda: spider('cave'), 'giant_spider': lambda: spider('giant'),
       'thornmother': lambda: spider('thornmother'), 'fire_beetle': lambda: beetle('fire'), 'dust_titan': lambda: beetle('titan'), 'slime': slime, 'wisp': wisp,
       'graveyard_ghost': ghost, 'primeval_beast': primeval, 'frost_wyrm': frost_wyrm, 'deep_one': deep_one}
SINK = {'rat': 0.05, 'wolf': 0.5, 'hollow_wolf': 0.5, 'alpha_wolf': 0.5, 'dire_wolf': 0.5, 'boar': 0.32, 'cow': 0.55, 'giant_bat': 0.5, 'cave_spider': 0.55, 'giant_spider': 0.55, 'thornmother': 0.55, 'primeval_beast': 0.9, 'frost_wyrm': 0.55}

if __name__ == '__main__':
    out = sys.argv[1]; names = sys.argv[2:] or list(ALL); os.makedirs(out, exist_ok=True)
    for n in names:
        DEF_SINK[0] = SINK.get(n, 0.3)
        cr, (iris, pupil) = ALL[n]()
        cr.build()
        img = eye_texture_real(iris, pupil, glow=bool(cr.eyes[0].get('glow')))
        tris, size = write_glb(cr, os.path.join(out, f'creature_{n}.glb'), img)
        print(n, tris, 'tris', f'{size / 1024:.0f} KB', flush=True)
