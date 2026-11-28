// ---------- more motions: the rest of the game's skills ----------
// helpers: a hand reaching for a point (wrist), with the pole saying which way the elbow goes
const hR = (t, o = {}) => ({ w: 1, t, pole: [-1, -0.6, -0.3], grip: 0, reach: 0, ...o });
const hL = (t, o = {}) => ({ w: 1, t, pole: [1, -0.6, -0.3], grip: 0, reach: 0, ...o });
const R1 = (prop, t, dir, o = {}) => S({ ...o, prop, ikR: hR(t, o.poleR ? { pole: o.poleR } : {}), toolDir: dir, gripR: 1 });

GROUP = 'Combat';
{ // archery: turn side-on, push the bow out, draw to the jaw, loose, the arrow flies
  const side = { hip: [0, -0.4, 0], chest: [0, -0.3, 0], head: [0, 0.65, 0], legL: leg(0.25, 1, 0.12), legR: leg(-0.15, -1, 0.12), shinR: leg(-0.2, -1) };
  const B = (l, r, o = {}) => S({ ...side, ...o, propL: 'bow', toolDirL: dv(0.05, 1, 0.1), ikL: hL(l), ikR: hR(r, { pole: [-1, 0.25, -0.5] }), gripL: 1, gripR: 0.8, nock: 1 });
  const aimL = [0.08, 1.44, 0.62], jaw = [-0.09, 1.5, 0.1];
  const K = [[0, S({ propL: 'bow', toolDirL: dv(0, 1, 0.3), gripL: 1 })],
    [0.14, B([0.12, 1.12, 0.4], [0.02, 1.12, 0.3], { nock: 1, draw: 0 })],
    [0.32, B(aimL, [-0.02, 1.42, 0.34], { draw: 0.2 })], [0.5, B(aimL, jaw, { draw: 1 })], [0.6, B(aimL, jaw, { draw: 1, head: [0.02, 0.65, 0] })], [0.601, B(aimL, jaw, { draw: 1, nock: 0, fly: 0.01, head: [0.02, 0.65, 0] })],
    [0.62, B(aimL, [-0.13, 1.52, 0.04], { draw: 0, nock: 0, fly: 0.3 })], [0.8, B(aimL, [-0.15, 1.5, 0.02], { draw: 0, nock: 0, fly: 9 })],
    [0.81, B(aimL, [-0.15, 1.5, 0.02], { draw: 0, nock: 0, fly: 0 })],
    [0.92, S({ propL: 'bow', toolDirL: dv(0, 1, 0.3), gripL: 1 })], [1, S({ propL: 'bow', toolDirL: dv(0, 1, 0.3), gripL: 1 })]];
  M('archery', 'Bow shot', 'Draw, aim and loose', 3.2, (t) => kf(t / 3.2, K), { propL: 'bow', proj: 'arrow', relPh: 0.6, cam: [[0, 1.2, 1.2], [4.2, 1.7, 3.2]] }); }
{ // darts: draw back by the ear, step and throw
  const st = { legL: leg(0.15, 1, 0.1), legR: leg(-0.1, -1, 0.1) }, step = { legL: leg(0.5, 1, 0.1), shinL: leg(0.05, 1), legR: leg(-0.3, -1, 0.1), shinR: leg(-0.5, -1) };
  const D = (t, dir, o = {}) => R1('dart', t, dir, { ...o, gripR: 0.9 });
  const K = [[0, D([-0.25, 1.05, 0.25], dv(0, 0.4, 1), st)],
    [0.35, D([-0.24, 1.58, -0.08], dv(0, 0.6, 1), { ...st, chest: [-0.05, -0.4, 0], hip: [0, -0.2, 0], armL: dv(0.3, -0.1, 1), foreL: dv(0.1, 0.1, 1) })],
    [0.45, D([-0.14, 1.45, 0.45], dv(0, 0.12, 1), { ...step, chest: [0.15, 0.2, 0], spine: [0.15, 0, 0], armL: dv(0.5, -0.8, 0.2) })], [0.451, D([-0.14, 1.45, 0.45], dv(0, 0.12, 1), { ...step, chest: [0.15, 0.2, 0], spine: [0.15, 0, 0], armL: dv(0.5, -0.8, 0.2), fly: 0.01 })],
    [0.6, D([-0.04, 1.15, 0.5], dv(0, -0.4, 1), { ...step, chest: [0.2, 0.3, 0], spine: [0.2, 0, 0], armL: dv(0.5, -0.8, 0.2), fly: 6 })],
    [0.61, D([-0.04, 1.15, 0.5], dv(0, -0.4, 1), { ...step, chest: [0.2, 0.3, 0], spine: [0.2, 0, 0], armL: dv(0.5, -0.8, 0.2), fly: 0 })],
    [0.9, D([-0.25, 1.05, 0.25], dv(0, 0.4, 1), st)], [1, D([-0.25, 1.05, 0.25], dv(0, 0.4, 1), st)]];
  M('throw', 'Throw darts', 'Wind up and throw', 1.8, (t) => kf(t / 1.8, K), { prop: 'dart', proj: 'dart', relPh: 0.45, cam: [[0, 1.1, 1.0], [4.0, 1.7, 3.4]] }); }
{ // staff: raise it, light gathers in the crystal, point it and the bolt flies
  const st = { legL: leg(0.2, 1, 0.1), legR: leg(-0.12, -1, 0.1) };
  const ST = (t, dir, o = {}) => R1('staff', t, dir, { ...st, ...o });
  const rest = ST([-0.3, 1.02, 0.2], dv(0.03, 1, 0.08));
  const K = [[0, rest], [0.3, ST([-0.22, 1.5, 0.22], dv(0.02, 1, 0.1), { orb: 0.7, head: [-0.1, 0, 0], armL: dv(0.45, -0.3, 0.85), foreL: dv(0.2, 0.4, 1), palmL: dv(-0.4, 0.2, 1), palmLw: 1, gripL: 0 })],
    [0.45, ST([-0.15, 1.38, 0.48], dv(0, 0.45, 1), { orb: 1.1, spine: [0.1, 0, 0], legL: leg(0.4, 1, 0.1), shinL: leg(0.05, 1), legR: leg(-0.25, -1, 0.1), shinR: leg(-0.4, -1), armL: dv(0.5, -0.5, 0.5), gripL: 0.3 })],
    [0.6, ST([-0.15, 1.38, 0.5], dv(0, 0.45, 1), { orb: 0.9, orbZ: 3, spine: [0.1, 0, 0], legL: leg(0.4, 1, 0.1), shinL: leg(0.05, 1), legR: leg(-0.25, -1, 0.1), shinR: leg(-0.4, -1), armL: dv(0.5, -0.5, 0.5), gripL: 0.3 })],
    [0.61, ST([-0.15, 1.38, 0.5], dv(0, 0.45, 1), { orb: 0, spine: [0.1, 0, 0], legL: leg(0.4, 1, 0.1), shinL: leg(0.05, 1), legR: leg(-0.25, -1, 0.1), shinR: leg(-0.4, -1), armL: dv(0.5, -0.5, 0.5), gripL: 0.3 })],
    [0.9, rest], [1, rest]];
  M('staff', 'Staff bolt', 'Charge the crystal and fire', 2.8, (t) => kf(t / 2.8, K), { prop: 'staff', orb: true, orbAt: 'tip', tipLen: 1.1, orbSize: 0.2, cam: [[0, 1.1, 0.8], [3.4, 1.7, 4.4]] }); }
{ // dagger: low and quick, two stabs
  const low = { legL: leg(0.45, 1, 0.12), shinL: leg(-0.15, 1), legR: leg(-0.2, -1, 0.12), shinR: leg(-0.6, -1), spine: [0.2, 0, 0], head: [-0.1, 0, 0], armL: dv(0.5, -0.4, 0.75), foreL: dv(0.1, 0.5, 1), palmL: dv(0, 0, 1), palmLw: 0.6, gripL: 0.3 };
  const DG = (t, dir, o = {}) => R1('dagger', t, dir, { ...low, ...o });
  const ready = DG([-0.2, 1.02, 0.3], dv(0, 0.55, 1));
  const K = [[0, ready], [0.22, DG([-0.08, 1.12, 0.62], dv(0.05, 0.1, 1), { chest: [0.1, 0.25, 0] })], [0.36, ready],
    [0.5, DG([-0.04, 1.25, 0.6], dv(0.15, 0.25, 1), { chest: [0.1, 0.3, 0], spine: [0.25, 0, 0] })], [0.7, ready], [1, ready]];
  M('dagger', 'Dagger', 'Two quick stabs', 1.4, (t) => kf(t / 1.4, K), { prop: 'dagger' }); }
{ // spear: back hand at the hip, front hand along the shaft, step and drive it forward
  const st = { legL: leg(0.3, 1, 0.1), shinL: leg(0, 1), legR: leg(-0.2, -1, 0.12), shinR: leg(-0.35, -1), hip: [0, -0.3, 0], chest: [0, 0.1, 0], head: [0, 0.2, 0] };
  const SP = (t, dir, o = {}) => S({ ...st, ...o, prop: 'spear', ikR: hR(t), ...TWO(0.3, [1, -0.8, 0]), toolDir: dir, gripR: 1 });
  const ready = SP([-0.2, 1.0, 0.05], dv(0.05, 0.12, 1));
  const K = [[0, ready], [0.25, SP([-0.24, 1.02, -0.08], dv(0.05, 0.12, 1), { chest: [0, -0.1, 0] })],
    [0.42, SP([-0.08, 1.15, 0.42], dv(0.02, 0.05, 1), { ...lunge, hip: [0, -0.15, 0], spine: [0.15, 0, 0], chest: [0.1, 0.1, 0] })],
    [0.55, SP([-0.08, 1.15, 0.42], dv(0.02, 0.05, 1), { ...lunge, hip: [0, -0.15, 0], spine: [0.15, 0, 0], chest: [0.1, 0.1, 0] })], [0.88, ready], [1, ready]];
  M('spear', 'Spear', 'Step in and drive it home', 1.6, (t) => kf(t / 1.6, K), { prop: 'spear', cam: [[0, 1.0, 0.9], [3.8, 1.6, 4.2]] }); }
{ // mace: up over the shoulder, down at an angle
  const MC = (t, dir, o = {}) => R1('mace', t, dir, { ...stance, ...o });
  const ready = MC([-0.22, 1.05, 0.28], dv(0.05, 0.9, 0.35));
  const K = [[0, ready], [0.32, MC([-0.32, 1.72, -0.06], dv(-0.15, 0.4, -1), { chest: [-0.05, -0.35, 0], spine: [-0.08, 0, 0] })],
    [0.46, MC([-0.02, 1.05, 0.5], dv(0.35, -0.45, 1), { ...lunge, chest: [0.15, 0.3, 0], spine: [0.2, 0, 0] })],
    [0.6, MC([0.05, 0.98, 0.44], dv(0.45, -0.6, 0.8), { ...lunge, chest: [0.15, 0.35, 0], spine: [0.22, 0, 0] })], [0.88, ready], [1, ready]];
  M('mace', 'Mace', 'Overhead smash', 1.5, (t) => kf(t / 1.5, K), { prop: 'mace' }); }
{ // two-handed sword: a wide flat sweep from right to left
  const G = (t, dir, o = {}) => S({ ...stance, ...o, prop: 'greatsword', ikR: hR(t), ...TWO(-0.12), toolDir: dir, gripR: 1 });
  const ready = G([-0.08, 1.0, 0.34], dv(0.05, 0.8, 0.6));
  const K = [[0, ready], [0.3, G([-0.34, 1.42, 0.12], dv(-0.35, 0.85, -0.4), { chest: [0, -0.7, 0], hip: [0, -0.4, 0], spine: [0.05, -0.1, 0] })],
    [0.4, G([-0.32, 1.2, 0.36], dv(-0.95, 0.15, 0.25), { chest: [0, -0.45, 0], hip: [0, -0.3, 0], spine: [0.05, 0, 0] })],
    [0.47, G([-0.04, 1.12, 0.62], dv(0.2, 0.02, 1), { ...lunge, chest: [0.1, 0.1, 0], spine: [0.15, 0, 0] })],
    [0.62, G([0.3, 1.12, 0.42], dv(1, 0.05, -0.15), { ...lunge, chest: [0.1, 0.65, 0], hip: [0, 0.25, 0], spine: [0.15, 0, 0] })], [0.9, ready], [1, ready]];
  M('greatsword', 'Two-handed sword', 'Wide sweeping cut', 1.8, (t) => { const P = kf(t / 1.8, K); P.toolAxis = (t / 1.8) % 1 > 0.32 && (t / 1.8) % 1 < 0.75 ? V(0, 1, 0) : V(1, 0, 0); return P; }, { prop: 'greatsword', cam: [[0, 1.0, 0.6], [3.2, 1.7, 4.8]] }); }
{ // shield: raise it to take a blow, sword ready at the side
  const SH = (l, o = {}) => S({ ...stance, ...o, prop: 'sword', ikR: hR([-0.26, 1.08, 0.22]), toolDir: dv(0.1, 0.85, 0.4), gripR: 1, propL: 'shield', toolDirL: dv(0.1, 1, 0), ikL: hL(l, { pole: [1, -0.4, -0.6] }), gripL: 1 });
  const low = SH([0.2, 1.1, 0.32]), up = SH([0.08, 1.32, 0.38], { spine: [0.08, 0, 0], head: [0.15, 0.1, 0] });
  const K = [[0, low], [0.2, up], [0.3, SH([0.08, 1.3, 0.33], { spine: [-0.08, 0, 0], head: [0.05, 0.1, 0], shinR: leg(-0.55, -1) })], [0.4, up], [0.75, up], [0.92, low], [1, low]];
  M('shield', 'Shield block', 'Raise the shield, take the hit', 2.2, (t) => kf(t / 2.2, K), { prop: 'sword', propL: 'shield' }); }

GROUP = 'Gathering';
const kneel2 = { legL: leg(1.65, 1, 0.14), shinL: leg(0.3, 1), footL: 0, legR: leg(0.65, -1, 0.06), shinR: leg(-1.8, -1), footR: 1.1, drop: 0.5, spine: [0.85, 0, 0], chest: [0.3, 0, 0], head: [0.3, 0, 0], armL: arm(0.9, 0.35, 1), foreL: dv(0.05, -0.75, 0.65), gripL: 0.2 };
{ // planting: kneel, poke a hole, drop the seed in, pat the soil
  const at = (y, o = {}) => S({ ...kneel2, ikR: { w: 1, t: [-0.26, y, 0.42], pole: [-0.6, 0.2, -0.6], grip: 0, reach: 0.05 }, ...o });
  const K = [[0, S({ prop: 'seed', gripR: 0.6 })], [0.2, at(0.14, { prop: 'seed', gripR: 0.6 })], [0.3, at(0.03, { prop: 'seed', gripR: 0.6, hold: 1 })], [0.4, at(0.12, { prop: 'seed', gripR: 0.6, hold: 1 })],
    [0.5, at(0.1, { gripR: 0, hold: 1 })], [0.6, at(0.05, { gripR: 0, palmR: dv(0, -1, 0), palmRw: 1 })], [0.67, at(0.11, { gripR: 0, palmR: dv(0, -1, 0), palmRw: 1 })], [0.74, at(0.05, { gripR: 0, palmR: dv(0, -1, 0), palmRw: 1 })],
    [0.9, S({})], [1, S({ prop: 'seed', gripR: 0.6 })]];
  M('plant', 'Plant seeds', 'Poke, drop, pat', 4.5, (t) => kf(t / 4.5, K), { world: ['soil', 'hole'] }); }
{ // harvest: kneel, take the leaves, pull the carrot out, have a look
  const reach = { w: 1, t: [-0.26, 0.1, 0.42], pole: [-0.6, 0.2, -0.6], grip: 0, reach: 0.05 };
  const K = [[0, S({})], [0.25, S({ ...kneel2, ikR: { ...reach, w: 0.6 }, gripR: 0 })], [0.38, S({ ...kneel2, ikR: reach, gripR: 0 })], [0.45, S({ ...kneel2, ikR: reach, gripR: 0.9, hold: 1, prop: 'carrot', toolDir: V(0, 1, 0) })],
    [0.55, S({ ...kneel2, spine: [0.55, 0, 0], ikR: { ...reach, t: [-0.26, 0.42, 0.42] }, gripR: 0.9, hold: 1, prop: 'carrot', toolDir: V(0, 1, 0) })],
    [0.75, S({ hold: 1, gripR: 0.9, prop: 'carrot', toolDir: V(0, 1, 0), armR: arm(0.5, 0.3, -1), foreR: dv(0.35, 0.65, 0.65), head: [0.35, -0.2, 0] })],
    [0.88, S({ hold: 1, gripR: 0.9, prop: 'carrot', toolDir: V(0, 1, 0), armR: arm(0.5, 0.3, -1), foreR: dv(0.35, 0.65, 0.65), head: [0.3, -0.25, 0] })], [1, S({})]];
  M('harvest', 'Harvest', 'Pull a carrot from the field', 4.5, (t) => kf(t / 4.5, K), { world: ['crops', 'carrot'], held: 'carrot' }); }

GROUP = 'Crafting';
{ // smithing: tongs hold the hot bar on the anvil, the hammer rises and falls
  const st = { legL: leg(0.2, 1, 0.12), legR: leg(-0.1, -1, 0.12), spine: [0.25, 0, 0], head: [0.25, 0, 0], propL: 'tongs', toolDirL: dv(-0.35, -0.5, 0.8), ikL: hL([0.14, 0.86, 0.26]), gripL: 1 };
  const H = (t, dir, o = {}) => R1('hammer', t, dir, { ...st, ...o });
  const hit = H([-0.16, 0.86, 0.33], dv(0.25, -0.4, 0.88)), up = H([-0.3, 1.38, 0.3], dv(-0.05, 0.95, -0.15), { chest: [-0.05, -0.12, 0] });
  M('smith', 'Smithing', 'Hammer on the anvil', 1.1, (t) => { const P = kf(t / 1.1, [[0, hit], [0.12, hit], [0.55, up], [0.85, hit], [1, hit]]); P.toolAxis = V(1, 0, 0); return P; }, { prop: 'hammer', propL: 'tongs', world: ['anvil'] }); }
{ // smelting: reach into the furnace with the tongs, draw out a glowing bar, check it, slide it back in
  const st = { legL: leg(0.25, 1, 0.1), legR: leg(-0.12, -1, 0.1), shinR: leg(-0.15, -1), armL: arm(0.25, 0.2, 1), foreL: arm(0.5, 0.15, 1), gripL: 0.3 };
  const T = (t, dir, o = {}) => R1('tongsR', t, dir, { ...st, ...o, poleR: [-1, -0.5, -0.3] });
  const rest = T([-0.22, 0.98, 0.28], dv(0, 0.3, 1)), reach = T([-0.1, 0.92, 0.3], dv(0.05, -0.38, 0.92), { spine: [0.35, 0, 0], legL: leg(0.45, 1, 0.1), shinL: leg(-0.15, 1) });
  const out = T([-0.2, 1.05, 0.25], dv(0.15, 0.35, 0.92), { hold: 1, spine: [0.05, 0, 0], head: [0.15, -0.1, 0] }), look = T([-0.18, 1.15, 0.3], dv(0.45, 0.45, 0.77), { hold: 1, head: [0.25, -0.2, 0] });
  M('smelt', 'Smelting', 'Pull a hot bar from the furnace', 5, (t) => kf(t / 5, [[0, rest], [0.18, reach], [0.26, { ...reach, hold: 1 }], [0.4, out], [0.55, look], [0.68, look], [0.8, { ...reach, hold: 1 }], [0.86, reach], [1, rest]]),
    { world: ['furnace'], cam: [[0, 0.95, 0.55], [4.0, 1.5, 1.6]] }); }
{ // cooking: stir the pot in slow circles, other hand steadies it
  M('cook', 'Cooking', 'Stir the pot on the stove', 3, (t) => { const P = breathe(stand(), t), a = t / 3 * 2 * Math.PI * 2;
    const hand = [-0.1 + 0.06 * Math.cos(a), 1.12, 0.48 + 0.05 * Math.sin(a)];
    Object.assign(P, { prop: 'spoon', ikR: hR(hand, { pole: [-1, -0.4, -0.5] }), gripR: 1, toolDir: dv(hand[0] + 0.02 - 0.07 * Math.cos(a), 0.35, hand[2] - 0.6 - 0.05 * Math.sin(a)),
      ikL: hL([0.2, 0.98, 0.5]), palmL: dv(-0.5, -1, 0), palmLw: 1, gripL: 0.4, spine: [0.18, 0, 0], head: [0.3, 0, 0], legL: leg(0.08, 1, 0.1), legR: leg(-0.05, -1, 0.1) });
    P.chest[1] = 0.04 * Math.sin(a); return P; }, { world: ['stove'], cam: [[0, 1.0, 0.4], [3.6, 1.7, 2.6]] }); }
{ // alchemy: check the green flask, pour the purple one into the bowl
  const st = { spine: [0.12, 0, 0], head: [0.2, 0, 0], legL: leg(0.08, 1, 0.1), legR: leg(-0.05, -1, 0.1), propL: 'flaskL', toolDirL: dv(0, 1, 0), gripL: 1 };
  const A = (r, rd, l, o = {}) => S({ ...st, ...o, prop: 'flask', ikR: hR(r), toolDir: rd, gripR: 1, ikL: hL(l, { pole: [1, -0.7, -0.2] }) });
  const look = A([-0.2, 1.0, 0.36], dv(0, 1, 0.1), [0.08, 1.32, 0.3], { head: [0.05, -0.1, 0], spine: [0.02, 0, 0] });
  const pour = A([-0.2, 1.08, 0.5], dv(0.85, -0.15, 0.3), [0.22, 1.0, 0.35], { head: [0.35, -0.1, 0] });
  M('alchemy', 'Alchemy', 'Mix a potion', 4.5, (t) => kf(t / 4.5, [[0, look], [0.25, look], [0.42, { ...look, ikL: hL([0.22, 1.0, 0.35]) }], [0.55, pour], [0.75, pour], [0.88, look], [1, look]]),
    { world: ['table', 'cauldron'] }); }
{ // handicraft: hold the plank down, saw back and forth
  M('saw', 'Workbench', 'Saw a plank', 1.2, (t) => { const P = breathe(stand(), t), s = Math.sin(t / 1.2 * 2 * Math.PI);
    Object.assign(P, { prop: 'saw', ikR: hR([-0.3, 1.0, 0.3 + 0.11 * s], { pole: [-0.5, -1, 0] }), toolDir: dv(0, 1, 0.15), gripR: 1,
      ikL: hL([0.02, 0.93, 0.52]), palmL: dv(0, -1, 0), palmLw: 1, gripL: 0, spine: [0.38, 0, 0], chest: [0.08, -0.05, 0], head: [0.2, -0.1, 0],
      legL: leg(0.2, 1, 0.12), legR: leg(-0.15, -1, 0.12), shinR: leg(-0.25, -1) });
    P.chest[1] -= 0.05 * s; P.shift = [0, 0.015 * s]; return P; }, { world: ['table', 'plank'] }); }
{ // enchanting: hands over the altar, light rises from the book
  M('enchant', 'Enchanting', 'Pour magic into the altar', 4, (t) => { const P = breathe(stand(), t), s = Math.sin(t * 1.6), c = Math.cos(t * 1.6);
    Object.assign(P, { ikL: hL([0.17 + 0.02 * c, 1.15 + 0.03 * s, 0.38]), ikR: hR([-0.17 - 0.02 * c, 1.15 - 0.03 * s, 0.38]), palmL: dv(-0.8, -0.6, 0.4), palmR: dv(0.8, -0.6, 0.4), palmLw: 1, palmRw: 1, gripL: 0.05, gripR: 0.05,
      head: [0.35, 0, 0], spine: [0.08, 0, 0], orb: 0.8 + 0.25 * s, legL: leg(0.08, 1, 0.1), legR: leg(-0.05, -1, 0.1) }); return P; },
    { world: ['altar'], orb: true, orbAt: [0, 1.1, 0.55], orbSize: 0.3 }); }

GROUP = 'Everyday';
{ // drinking a potion: bring it up, tip it back, lower it
  const D = (t, dir, o = {}) => R1('flask', t, dir, { ...o, gripR: 1 });
  const low = D([-0.24, 1.0, 0.28], dv(0, 1, 0.1));
  const pl = { poleR: [-0.3, -1, 0.25] };
  const K = [[0, low], [0.28, D([-0.08, 1.38, 0.3], dv(0.15, 0.5, -1), { ...pl, head: [0.05, 0, 0] })], [0.45, D([-0.03, 1.6, 0.19], dv(0.1, -0.2, -1), { ...pl, head: [-0.2, 0, 0], spine: [-0.04, 0, 0] })],
    [0.65, D([-0.02, 1.68, 0.15], dv(0.05, -0.55, -0.85), { ...pl, head: [-0.38, 0, 0], spine: [-0.08, 0, 0] })], [0.8, D([-0.18, 1.15, 0.32], dv(0.1, 1, 0.2))], [0.92, low], [1, low]];
  M('drink', 'Drink potion', 'Glug glug', 3.5, (t) => breathe(kf(t / 3.5, K), t), { prop: 'flask', cam: [[0, 1.3, 0.3], [2.2, 1.6, 2.8]] }); }
{ // eating: a bowl of soup on the open left hand, the spoon dips in and comes up to the mouth
  const bowlHand = { ikL: hL([0.06, 1.04, 0.33], { pole: [1, -0.6, -0.2] }), palmL: dv(0, 1, 0), palmLw: 1, gripL: 0.35, head: [0.15, 0, 0] };
  const E = (t, dir, o = {}) => R1('spoonS', t, dir, { ...bowlHand, ...o, gripR: 1 });
  const dip = E([0.0, 1.2, 0.3], dv(-0.35, 0.85, -0.2), { head: [0.3, 0, 0] }), lift = E([-0.08, 1.38, 0.4], dv(-0.3, 0.4, 0.85), { head: [0.15, 0, 0] });
  const mouth = E([-0.06, 1.5, 0.29], dv(-0.3, -0.15, 0.95), { poleR: [-0.4, -1, 0.2], head: [0.02, 0, 0] });
  const K = [[0, dip], [0.12, dip], [0.24, lift], [0.32, mouth], [0.4, mouth], [0.5, lift], [0.6, dip], [0.68, dip], [0.78, lift], [0.86, mouth], [0.91, mouth], [0.96, lift], [1, dip]];
  M('eat', 'Eat', 'A bowl of soup', 4.5, (t) => breathe(kf(t / 4.5, K), t), { prop: 'spoonS', bowl: true, cam: [[0, 1.3, 0.3], [2.2, 1.6, 2.8]] }); }
{ // defeat: stagger, knees give way, fall forward and stay down
  const hitP = { spine: [-0.3, 0, 0], chest: [-0.2, 0, 0.1], head: [-0.35, 0.2, 0], armL: dv(0.7, -0.2, 0.6), armR: dv(-0.7, -0.3, 0.5), foreL: dv(0.5, 0.3, 0.7), foreR: dv(-0.5, 0.2, 0.7), legR: leg(-0.35, -1, 0.08), shinR: leg(-0.5, -1), legL: leg(0.15, 1), shift: [0, -0.06] };
  const knees = { legL: leg(0.1, 1, 0.1), legR: leg(0.1, -1, 0.1), shinL: leg(-1.55, 1), shinR: leg(-1.55, -1), footL: 1.3, footR: 1.3, drop: 0.6, spine: [0.35, 0, 0], chest: [0.15, 0, 0], head: [0.45, 0, 0], armL: arm(0.05, 0.15, 1), armR: arm(0.05, 0.15, -1) };
  const tip = { hip: [1.25, 0, 0], legL: leg(-0.4, 1, 0.1), legR: leg(-0.4, -1, 0.1), shinL: leg(-1.55, 1), shinR: leg(-1.55, -1), footL: 1.3, footR: 1.3, drop: 0.7, spine: [0.15, 0, 0], head: [-0.35, 0, 0],
    ikL: hL([0.2, 0.07, 0.45], { pole: [0.3, 0, -1] }), ikR: hR([-0.2, 0.07, 0.45], { pole: [-0.3, 0, -1] }), palmL: dv(0, -1, 0), palmR: dv(0, -1, 0), fingL: dv(-0.15, 0, 1), fingR: dv(0.15, 0, 1), palmLw: 1, palmRw: 1, gripL: 0, gripR: 0 };
  const down = { hip: [1.5, 0, 0], legRoot: 1, drop: 0.8, legL: leg(0.05, 1, 0.1), legR: leg(0.1, -1, 0.12), shinL: leg(0.05, 1, 0.08), shinR: leg(0.1, -1, 0.1), footL: 1.4, footR: 1.4, spine: [0.05, 0, 0], head: [-0.3, 0.9, 0], armL: dv(0.9, 0.4, -0.02), foreL: dv(0.35, 0.93, 0.0), armR: dv(-0.25, -0.97, 0.0), foreR: dv(-0.12, -1, -0.02), gripL: 0, gripR: 0.1 };
  const K = [[0, S({})], [0.07, S(hitP)], [0.2, S(knees)], [0.3, S({ ...knees, head: [0.6, 0, 0], spine: [0.45, 0, 0] })], [0.4, S(tip)], [0.46, S(tip)], [0.51, S({ ...down, hip: [1.15, 0, 0], legL: leg(0.35, 1, 0.1), legR: leg(0.4, -1, 0.12), shinL: leg(-0.2, 1, 0.08), shinR: leg(-0.2, -1, 0.1), head: [-0.4, 0.3, 0], armL: dv(0.35, -0.2, 0.9), foreL: dv(0.1, 0.5, 0.85), armR: dv(-0.35, -0.2, 0.9), foreR: dv(-0.1, 0.5, 0.85) })], [0.56, S(down)], [0.95, S(down)], [1, S({})]];
  M('defeat', 'Defeated', 'Knees give way, falls and stays down', 5, (t) => kf(t / 5, K), { cam: [[0, 0.5, 0.5], [3.4, 1.5, 3.8]] }); }

{ const order = ['Moving', 'Social', 'Combat', 'Gathering', 'Crafting', 'Everyday']; MOTIONS.sort((a, b) => order.indexOf(a.group) - order.indexOf(b.group)); }
