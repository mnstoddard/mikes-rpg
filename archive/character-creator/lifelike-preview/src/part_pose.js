// ---------- posing ----------
// A pose says which way each limb points (in the body's own frame: x = the hero's left, y = up, z = forward),
// or where a hand or foot should reach. The body is then lowered until its lowest part touches the ground,
// so crouches, kneels and falls stay planted.
const arm = (fwd, out, sx) => dv(sx * Math.sin(out), -Math.cos(fwd) * Math.cos(out), Math.sin(fwd) * Math.cos(out));
const leg = (a, sx, spread = 0.04) => dv(sx * spread, -Math.cos(a), Math.sin(a));
const off = (w = 0) => ({ w, t: [0, 1, 0], pole: [0, -1, -1], grip: 0, reach: 0 });
const stand = () => ({ hip: [0, 0, 0], shift: [0, 0], drop: 0, spine: [0, 0, 0], chest: [0, 0, 0], neck: [0, 0, 0], head: [0, 0, 0], clavL: 0, clavR: 0,
  armL: arm(0.02, 0.2, 1), armR: arm(0.02, 0.2, -1), foreL: arm(0.2, 0.1, 1), foreR: arm(0.2, 0.1, -1), handL: [0, 0, 0], handR: [0, 0, 0],
  twAL: 0, twAR: 0, twFL: 0, twFR: 0, legL: leg(0, 1), legR: leg(0, -1), shinL: leg(0, 1, 0.02), shinR: leg(0, -1, 0.02), footL: 0, footR: 0, legRoot: 0,
  ikL: { ...off(), pole: [1, -1, -1] }, ikR: { ...off(), pole: [-1, -1, -1] }, ikFL: { w: 0, t: [0.1, 0.08, 0.02] }, ikFR: { w: 0, t: [-0.1, 0.08, 0.02] },
  gripL: 0.15, gripR: 0.15, palmL: dv(0, 0, 1), palmR: dv(0, 0, 1), palmLw: 0, palmRw: 0, toolDir: dv(0, 1, 0),
  lift: 0, orb: 0, orbZ: 0, hold: 0, bend: 0.05, prop: '', propL: '', toolDirL: dv(0, 1, 0), draw: 0, fly: 0, nock: 0 });
const S = (o) => Object.assign(stand(), o);
function lerpAny(a, b, k) {
  if (a === undefined || a === null) return b; if (b === undefined || b === null) return a;
  if (typeof a === 'number') return a + (b - a) * k;
  if (a.isVector3) { const v = a.clone().lerp(b, k); return v.lengthSq() > 1e-6 ? v.normalize() : a.clone(); }
  if (Array.isArray(a)) return a.map((x, i) => x + (b[i] - x) * k);
  if (typeof a === 'object') { const o = {}; for (const kk of new Set([...Object.keys(a), ...Object.keys(b)])) o[kk] = lerpAny(a[kk], b[kk], k); return o; }
  return k < 0.5 ? a : b;
}
function kf(ph, keys) { // keyframes: [[time 0..1, pose], ...]
  ph = ((ph % 1) + 1) % 1;
  for (let i = 0; i < keys.length - 1; i++) { const [t0, A] = keys[i], [t1, B] = keys[i + 1];
    if (ph >= t0 && ph <= t1) return lerpAny(A, B, smooth(0, 1, (ph - t0) / Math.max(1e-6, t1 - t0))); }
  return lerpAny(keys[keys.length - 1][1], keys[0][1], 0);
}
const breathe = (P, t) => { const b = Math.sin(t * 1.7); P.spine[0] += 0.015 * b; P.chest[0] += 0.012 * b; return P; };

const _q = new THREE.Quaternion(), _q2 = new THREE.Quaternion(), _q3 = new THREE.Quaternion(), _e = new THREE.Euler(), _v = new THREE.Vector3(), _v2 = new THREE.Vector3(), _v3 = new THREE.Vector3();
const _frame = new THREE.Quaternion(), _m1 = new THREE.Matrix4();
const SOLES = [V(0, 0, 0.15), V(0, 0, -0.05), V(0.03, 0, 0.1), V(-0.03, 0, 0.1)];
// two-bone reach: from joint S0 toward target T with bone lengths l1, l2; the middle joint bends toward pole
function reach2(S0, T, l1, l2, pole) {
  const d = T.clone().sub(S0); const len = THREE.MathUtils.clamp(d.length(), 0.05, (l1 + l2) * 0.999); d.normalize();
  const a = (l1 * l1 - l2 * l2 + len * len) / (2 * len), hh = Math.sqrt(Math.max(0, l1 * l1 - a * a));
  const p = pole.clone().addScaledVector(d, -pole.dot(d)); if (p.lengthSq() < 1e-8) p.set(0, -1, 0); p.normalize();
  const E = S0.clone().addScaledVector(d, a).addScaledVector(p, hh), Tc = S0.clone().addScaledVector(d, len);
  return [E.clone().sub(S0).normalize(), Tc.sub(E).normalize()];
}
function applyPose(h, P) {
  const { B, W, X, par, off: OFF, d0 } = h, k = h.k;
  const setW = (n, q) => { const p = par[n]; W[n].copy(q);
    if (p) { B[n].quaternion.copy(W[p]).invert().multiply(q); X[n].copy(OFF[n]).applyQuaternion(W[p]).add(X[p]); } else B[n].quaternion.copy(q); };
  const local = (n, e) => { _q.setFromEuler(_e.set(e[0], e[1], e[2], 'ZXY')); setW(n, _q2.copy(W[par[n]]).multiply(_q)); };
  const aim = (n, d, tw) => { _v.copy(d0[n]).applyQuaternion(W[par[n]]); _q.setFromUnitVectors(_v, d).multiply(W[par[n]]);
    if (tw) _q.premultiply(_q3.setFromAxisAngle(d, tw)); setW(n, _q.clone()); };
  // turn a hand so its thumb side points along g and its fingers along f; half of any twist goes into the forearm so the wrist doesn't wring
  const handTo = (s, g, f, w = 1) => {
    const H = h.hand[s], lo = 'lowerarm01.' + s, wr = 'wrist.' + s;
    _m1.makeBasis(g, _v3.crossVectors(f, g), f); const Q = new THREE.Quaternion().setFromRotationMatrix(_m1).multiply(H.q0inv);
    if (w < 1) Q.copy(W[wr].clone().slerp(Q, w));
    _q.copy(W[lo]).invert().multiply(Q); const a = d0[lo];
    let tau = 2 * Math.atan2(_q.x * a.x + _q.y * a.y + _q.z * a.z, _q.w); if (tau > Math.PI) tau -= 2 * Math.PI; if (tau < -Math.PI) tau += 2 * Math.PI;
    const F = _v2.copy(d0[lo]).applyQuaternion(W[lo]).clone(); setW(lo, _q2.setFromAxisAngle(F, tau * 0.5).multiply(W[lo]).clone()); setW(wr, Q);
  };
  const forearm = (s) => _v.copy(d0['lowerarm01.' + s]).applyQuaternion(W['lowerarm01.' + s]).clone();
  const holdTool = (s, dir) => { // fist around a handle that runs along dir
    const F = forearm(s); let Y = dir.clone().normalize(); const c = F.dot(Y);
    if (Math.abs(c) > 0.87) { const Yp = Y.clone().addScaledVector(F, -c); if (Yp.lengthSq() < 1e-6) Yp.crossVectors(F, V(0, 1, 0)); Yp.normalize(); Y = Yp.multiplyScalar(0.5).addScaledVector(F, Math.sign(c) * 0.87).normalize(); }
    const f = F.clone().addScaledVector(Y, -F.dot(Y)).normalize(); handTo(s, Y, f); return Y; };
  const openHand = (s, palm, w, fing) => { const f = fing ? fing.clone().normalize() : forearm(s), n = palm.clone().addScaledVector(f, -f.dot(palm)); if (n.lengthSq() < 1e-6) return; n.normalize();
    handTo(s, n.clone().cross(f).multiplyScalar(h.hand[s].sig).normalize(), f, w); };
  const fist = (s) => h.hand[s].grip.clone().applyQuaternion(W['wrist.' + s]).add(X['wrist.' + s]);
  // trunk
  X.root.copy(h.root0); X.root.x += P.shift[0] * k; X.root.z += P.shift[1] * k; X.root.y -= P.drop * k;
  setW('root', _q2.setFromEuler(_e.set(P.hip[0], P.hip[1], P.hip[2], 'ZXY')).clone());
  local('spine04', P.spine); local('spine02', P.chest); local('neck01', P.neck); local('head', P.head);
  local('clavicle.L', [0, 0, -0.08 - P.clavL]); local('clavicle.R', [0, 0, 0.08 + P.clavR]);
  // legs, in a frame that follows the ground (or the hips, when lying down); feet can also be pinned to a spot
  _frame.setFromEuler(_e.set(0, P.hip[1], 0, 'ZXY')).slerp(W.root, P.legRoot);
  for (const s of ['L', 'R']) { const L = s === 'L', ik = L ? P.ikFL : P.ikFR;
    const dT = (L ? P.legL : P.legR).clone().applyQuaternion(_frame).normalize(), dS = (L ? P.shinL : P.shinR).clone().applyQuaternion(_frame).normalize();
    if (ik.w > 0.001) { const [u, f] = reach2(OFF['upperleg01.' + s].clone().applyQuaternion(W[par['upperleg01.' + s]]).add(X[par['upperleg01.' + s]]), V(ik.t[0] * k, ik.t[1] * k, ik.t[2] * k), h.legL1, h.legL2, V(0, 0, 1).applyQuaternion(_frame));
      dT.lerp(u, ik.w).normalize(); dS.lerp(f, ik.w).normalize(); }
    aim('upperleg01.' + s, dT); aim('lowerleg01.' + s, dS);
    setW('foot.' + s, _q2.copy(_frame).multiply(_q.setFromEuler(_e.set(L ? P.footL : P.footR, 0, 0, 'ZXY'))).clone());
  }
  // touch the ground
  let low = Infinity;
  for (const s of ['L', 'R']) { const f = 'foot.' + s;
    for (const so of SOLES) { _v.set(so.x, -h.ankle + 0.012, so.z).applyQuaternion(W[f]).add(X[f]); low = Math.min(low, _v.y); }
    low = Math.min(low, X['lowerleg01.' + s].y - 0.055); }
  low = Math.min(low, X.root.y - 0.1, X.head.y - 0.11, X.spine02.y - 0.11);
  const dy = -low + P.lift;
  for (const n of h.names) X[n].y += dy;
  // arms: directions in the chest frame, or reach for a point, or a mix; then the hands
  h.toolOn = !!P.prop;
  for (const s of ['R', 'L']) { const L = s === 'L', ik = L ? P.ikL : P.ikR, up = 'upperarm01.' + s, lo = 'lowerarm01.' + s;
    const dU = (L ? P.armL : P.armR).clone().applyQuaternion(W.spine02), dF = (L ? P.foreL : P.foreR).clone().applyQuaternion(W.spine02);
    const target = ik.grip ? h.toolPos.clone().addScaledVector(h.toolDir, ik.grip) : V(ik.t[0] * k, ik.t[1] * k, ik.t[2] * k);
    const solve = (T) => { const [u, f] = reach2(OFF[up].clone().applyQuaternion(W[par[up]]).add(X[par[up]]), T, h.armL1, h.armL2 + (ik.reach || 0), V(...ik.pole));
      aim(up, dU.clone().lerp(u, ik.w).normalize(), L ? P.twAL : P.twAR); aim(lo, dF.clone().lerp(f, ik.w).normalize(), L ? P.twFL : P.twFR); };
    if (ik.w > 0.001) solve(target); else { aim(up, dU.normalize(), L ? P.twAL : P.twAR); aim(lo, dF.normalize(), L ? P.twFL : P.twFR); }
    local('wrist.' + s, L ? P.handL : P.handR);
    if (!L && P.prop) { h.toolDir = holdTool('R', P.toolDir); h.toolPos = fist('R'); }
    else if (L && ik.grip && ik.w > 0.5) { holdTool('L', h.toolDir); // second pass: put the fist (not the wrist) on the handle
      const err = target.clone().sub(fist('L')); solve(target.clone().add(err)); local('wrist.L', P.handL); holdTool('L', h.toolDir); }
    else if (L && P.propL) holdTool('L', P.toolDirL);
    else if ((L ? P.palmLw : P.palmRw) > 0.01) openHand(s, L ? P.palmL : P.palmR, L ? P.palmLw : P.palmRw, L ? P.fingL : P.fingR);
  }
  B.root.position.copy(X.root);
  if (h.body.morphTargetInfluences) { h.body.morphTargetInfluences[0] = P.gripL; h.body.morphTargetInfluences[1] = P.gripR; }
}

// ---------- the motions ----------
const MOTIONS = [];
let GROUP = 'Moving';
const M = (id, label, hint, T, f, extra = {}) => MOTIONS.push({ id, label, hint, T, f, group: GROUP, ...extra });
const wrapPi = (x) => { x = (x + Math.PI) % (2 * Math.PI); if (x < 0) x += 2 * Math.PI; return x - Math.PI; };
// one leg through a stride: thigh angle, shin angle and foot tilt. The foot stays flat while it carries weight,
// rolls onto the toes just before it lifts, trails the shin while it swings, and lands heel first.
const gaitLeg = (ph, A, flexMax, base = 0) => {
  const a = base + A * Math.sin(ph), sw = Math.pow(Math.max(0, Math.cos(ph + 0.25)), 2);
  const b = a - (0.1 + flexMax * sw + 0.1 * Math.max(0, Math.sin(ph)));
  const push = Math.exp(-Math.pow(wrapPi(ph + 2.0), 2) / 0.12), heel = Math.exp(-Math.pow(wrapPi(ph - 1.4), 2) / 0.12);
  return [a, b, 0.22 * push + 0.55 * sw * Math.max(0, -(b - base * 0.5)) - 0.12 * heel]; };
function gait(t, T, A, flexMax, o = {}) {
  const w = t / T * 2 * Math.PI, s = Math.sin(w); const P = stand();
  const [aL, bL, fL] = gaitLeg(w, A, flexMax, o.base || 0), [aR, bR, fR] = gaitLeg(w + Math.PI, A, flexMax, o.base || 0);
  P.legL = leg(aL, 1, 0.05); P.shinL = leg(bL - (o.bend || 0), 1, 0.03); P.footL = fL; P.legR = leg(aR, -1, 0.05); P.shinR = leg(bR - (o.bend || 0), -1, 0.03); P.footR = fR;
  const sw = o.arms ?? 0.35; P.armL = arm(-sw * s + (o.armFwd || 0), 0.16, 1); P.armR = arm(sw * s + (o.armFwd || 0), 0.16, -1);
  P.foreL = arm(-sw * s + (o.foreFwd ?? 0.3) + 0.15 * Math.max(0, -s), 0.08, 1); P.foreR = arm(sw * s + (o.foreFwd ?? 0.3) + 0.15 * Math.max(0, s), 0.08, -1);
  P.hip = [o.lean || 0, -0.1 * s, 0.03 * Math.cos(w)]; P.spine = [0.02 + (o.lean2 || 0), 0.06 * s, 0]; P.chest = [0, 0.1 * s, -0.02 * Math.cos(w)]; P.head = [0.04 - (o.lean2 || 0) * 0.6, -0.06 * s, 0];
  P.gripL = P.gripR = o.grip ?? 0.25; P.lift = (o.hop || 0) * Math.max(0, Math.sin(2 * w + 0.6)); return P;
}
M('idle', 'Idle', 'Breathing, shifting weight', 8, (t) => { const P = breathe(stand(), t); const sw = Math.sin(t * 0.55);
  P.hip[2] = 0.035 * sw; P.chest[2] = -0.03 * sw; P.head = [0.03 * Math.sin(t * 0.6), 0.14 * Math.sin(t * 0.35) * Math.sin(t * 0.21), -0.02 * sw];
  P.armL = arm(0.02 + 0.02 * Math.sin(t * 0.9), 0.2, 1); P.armR = arm(0.02 + 0.02 * Math.sin(t * 0.9 + 1), 0.2, -1); return P; });
// walking, built from measured human gait curves (phase 0 = this heel touches down, 0.6 = toes leave the ground)
// a smooth closed curve through [phase, value] points
const loop = (keys, ph) => { ph = ((ph % 1) + 1) % 1; const n = keys.length; let i = n - 1; while (i > 0 && keys[i][0] > ph) i--;
  const at = (j) => { const k = keys[((j % n) + n) % n]; return [k[0] + Math.floor(j / n), k[1]]; };
  const [t1, p1] = at(i), [t2, p2] = at(i + 1), [t0, p0] = at(i - 1), [t3, p3] = at(i + 2), u = (ph - t1) / (t2 - t1);
  const m1 = (p2 - p0) / (t2 - t0) * (t2 - t1), m2 = (p3 - p1) / (t3 - t1) * (t2 - t1), u2 = u * u, u3 = u2 * u;
  return (2 * u3 - 3 * u2 + 1) * p1 + (u3 - 2 * u2 + u) * m1 + (-2 * u3 + 3 * u2) * p2 + (u3 - u2) * m2; };
const WALK = { // thigh forward (rad), knee bend (rad), foot pitch against the ground (+ = toes down)
  hip: [[0, 0.42], [0.15, 0.33], [0.35, 0.06], [0.5, -0.19], [0.6, -0.23], [0.72, 0.06], [0.85, 0.42], [0.95, 0.46]],
  knee: [[0, 0.04], [0.12, 0.26], [0.3, 0.1], [0.45, 0.12], [0.6, 0.62], [0.72, 1.05], [0.85, 0.55], [0.95, 0.05]],
  foot: [[0, -0.22], [0.08, 0], [0.4, 0], [0.5, 0.15], [0.6, 0.45], [0.7, 0.3], [0.85, -0.05], [0.95, -0.22]] };
function walkCycle(t, T) {
  const ph = t / T, P = stand(), sideL = Math.sin(ph * 2 * Math.PI);
  for (const [s, o] of [['L', 0], ['R', 0.5]]) { const q = ph + o, a = loop(WALK.hip, q), kb = loop(WALK.knee, q), sx = s === 'L' ? 1 : -1;
    P['leg' + s] = leg(a, sx, 0.025); P['shin' + s] = leg(a - kb, sx, 0.02); P['foot' + s] = loop(WALK.foot, q); }
  // the pelvis turns toward the leg that swings forward and dips a little on that side; the chest turns the other way
  P.hip = [0.03, -0.09 * Math.cos(ph * 2 * Math.PI), -0.025 * Math.sin(ph * 4 * Math.PI + 0.6) * Math.sign(Math.cos(ph * 2 * Math.PI))];
  P.hip[2] = 0.022 * Math.cos(ph * 2 * Math.PI);
  P.shift = [0.012 * Math.cos(ph * 2 * Math.PI), 0];
  P.spine = [0.03, 0.05 * Math.cos(ph * 2 * Math.PI), 0]; P.chest = [0.01, 0.07 * Math.cos(ph * 2 * Math.PI), -0.015 * Math.cos(ph * 2 * Math.PI)];
  P.head = [0.02, 0.04 * Math.cos(ph * 2 * Math.PI) * -1, 0.01 * Math.cos(ph * 2 * Math.PI)];
  // arms swing opposite the legs, from the shoulder, with the elbow bending more as the arm comes forward
  const c = Math.cos(ph * 2 * Math.PI);
  P.armL = arm(-0.32 * c, 0.12, 1); P.armR = arm(0.32 * c, 0.12, -1);
  P.foreL = arm(-0.32 * c + 0.28 + 0.22 * Math.max(0, -c), 0.06, 1); P.foreR = arm(0.32 * c + 0.28 + 0.22 * Math.max(0, c), 0.06, -1);
  P.gripL = P.gripR = 0.3; P.handL = [0.1, 0, 0]; P.handR = [0.1, 0, 0];
  return P;
}
M('walk', 'Walk', 'An easy stroll', 4, (t) => walkCycle(t, 1.05));
M('run', 'Run', 'Running hard', 3, (t) => gait(t, 0.68, 0.7, 1.6, { arms: 0.6, foreFwd: 1.5, lean: 0.1, lean2: 0.08, hop: 0.05, grip: 0.55 }));
M('sneak', 'Sneak', 'Low and quiet', 5, (t) => { const P = gait(t, 1.7, 0.32, 0.6, { base: 0.45, bend: 0.75, arms: 0.15, armFwd: 0.35, foreFwd: 1.1, lean: 0.12, lean2: 0.28 });
  P.head[0] = -0.25; return P; });
{ const crouch = { legL: leg(0.85, 1), legR: leg(0.85, -1), shinL: leg(-0.55, 1, 0.02), shinR: leg(-0.55, -1, 0.02), spine: [0.4, 0, 0], chest: [0.15, 0, 0], head: [-0.25, 0, 0], armL: arm(-0.7, 0.2, 1), armR: arm(-0.7, 0.2, -1), foreL: arm(-0.4, 0.1, 1), foreR: arm(-0.4, 0.1, -1) };
  const K = [[0, S({})], [0.18, S(crouch)], [0.3, S({ footL: 0.6, footR: 0.6, lift: 0.2, armL: arm(2.7, 0.3, 1), armR: arm(2.7, 0.3, -1), foreL: arm(2.9, 0.2, 1), foreR: arm(2.9, 0.2, -1), head: [-0.15, 0, 0] })],
    [0.45, S({ lift: 0.5, legL: leg(0.7, 1), legR: leg(0.7, -1), shinL: leg(-0.5, 1), shinR: leg(-0.5, -1), footL: 0.4, footR: 0.4, armL: arm(2.2, 0.6, 1), armR: arm(2.2, 0.6, -1), foreL: arm(2.6, 0.4, 1), foreR: arm(2.6, 0.4, -1) })],
    [0.6, S({ lift: 0.22, legL: leg(0.25, 1), legR: leg(0.25, -1), footL: 0.3, footR: 0.3, armL: arm(1.2, 0.7, 1), armR: arm(1.2, 0.7, -1) })],
    [0.68, S({ ...crouch, armL: arm(0.6, 0.35, 1), armR: arm(0.6, 0.35, -1), foreL: arm(0.9, 0.2, 1), foreR: arm(0.9, 0.2, -1) })], [0.88, S({})], [1, S({})]];
  M('jump', 'Jump', 'Crouch, leap, land', 1.7, (t) => kf(t / 1.7, K)); }
GROUP = 'Social';
M('wave', 'Wave', 'Hello there!', 4, (t) => { const P = breathe(stand(), t);
  P.armR = dv(-0.85, 0.45, 0.25); P.foreR = dv(-0.1 + 0.35 * Math.sin(t * 7), 1, 0.12); P.palmR = dv(0.15, 0, 1); P.palmRw = 1; P.gripR = 0;
  P.head = [0.05, -0.15, -0.06]; P.chest[2] = -0.04; P.hip[2] = 0.03; return P; });
{ const bow = S({ spine: [0.5, 0, 0], chest: [0.3, 0, 0], neck: [0.1, 0, 0], head: [0.2, 0, 0], armL: arm(0, 0.08, 1), armR: arm(0, 0.08, -1), foreL: arm(0.1, 0.05, 1), foreR: arm(0.1, 0.05, -1) });
  const K = [[0, S({})], [0.3, bow], [0.62, bow], [0.9, S({})], [1, S({})]];
  M('bow', 'Bow', 'A polite greeting', 3.4, (t) => kf(t / 3.4, K)); }
// talking: one hand at a time makes a loose, palm-up gesture at waist height; the other hangs; the head nods
M('talk', 'Talk', 'Chatting with hand gestures', 8, (t) => { const P = breathe(stand(), t);
  const wr = smooth(-0.3, 0.3, Math.sin(t * 0.55)), wl = smooth(-0.3, 0.3, Math.sin(t * 0.55 + 2.6)) * 0.8, g = Math.sin(t * 2.3), g2 = Math.sin(t * 1.7 + 1);
  P.armR = arm(0.02 + 0.3 * wr, 0.18 + 0.1 * wr, -1); P.foreR = arm(0.25 + wr * (1.05 + 0.18 * g), 0.1 + 0.35 * wr, -1);
  P.armL = arm(0.02 + 0.25 * wl, 0.18 + 0.1 * wl, 1); P.foreL = arm(0.25 + wl * (1.0 + 0.18 * g2), 0.1 + 0.3 * wl, 1);
  P.palmR = dv(-0.4, 1, 0.3); P.palmRw = wr; P.palmL = dv(0.4, 1, 0.3); P.palmLw = wl; P.gripR = 0.15 * (1 - wr); P.gripL = 0.15 * (1 - wl);
  P.hip[2] = 0.025 * Math.sin(t * 0.4); P.chest = [P.chest[0], 0.08 * (wr - wl), -0.02 * Math.sin(t * 0.4)];
  P.head = [0.05 * Math.sin(t * 3.1) * Math.max(0, Math.sin(t * 0.9)), 0.15 * Math.sin(t * 0.45), 0.05 * g2]; return P; });
{ const K = [[0, S({})], [0.15, S({ head: [0, 0.75, 0], chest: [0, 0.3, 0], spine: [0, 0.1, 0] })], [0.35, S({ head: [-0.05, 0.7, 0.04], chest: [0, 0.3, 0], spine: [0, 0.1, 0] })],
    [0.55, S({ head: [-0.08, -0.7, 0], chest: [0, -0.3, 0], spine: [0, -0.1, 0] })], [0.75, S({ head: [0.05, -0.65, -0.03], chest: [0, -0.28, 0], spine: [0, -0.1, 0] })], [0.92, S({})], [1, S({})]];
  M('look', 'Look around', 'Scanning the horizon', 6, (t) => breathe(kf(t / 6, K), t)); }

GROUP = 'Combat';
// --- swords: the right hand follows a path and the blade is aimed; the fist closes around the grip
const stance = { legL: leg(0.3, 1, 0.08), legR: leg(-0.2, -1, 0.1), shinL: leg(0.05, 1), shinR: leg(-0.35, -1), hip: [0, -0.25, 0], chest: [0, 0.15, 0], head: [0, 0.1, 0],
  armL: arm(0.4, 0.4, 1), foreL: dv(0.2, -0.2, 1), gripL: 0.5 };
const lunge = { legL: leg(0.6, 1, 0.08), shinL: leg(0.1, 1), legR: leg(-0.35, -1, 0.1), shinR: leg(-0.6, -1) };
const TWO = (grip, pole = [1, -0.6, -0.3]) => ({ ikL: { w: 1, t: [0, 1, 0], pole, grip, reach: 0 }, gripL: 1 });
const SW = (t, dir, o = {}) => S({ ...stance, ...o, ikR: { w: 1, t, pole: [-1, -0.6, -0.3], grip: 0, reach: 0 }, toolDir: dir, prop: 'sword', gripR: 1 });
{ const ready = SW([-0.2, 1.0, 0.3], dv(0.1, 0.8, 0.55));
  const ready2 = SW([-0.06, 1.02, 0.36], dv(0.05, 0.8, 0.6), TWO(-0.085));
  const swordM = (id, label, hint, keys, axis) => M(id, label, hint, 1.5, (t) => { const P = kf(t / 1.5, keys); if (axis) P.toolAxis = axis; return P; }, { prop: 'sword' });
  swordM('sword', 'Overhead strike', 'Two hands, straight down', [[0, ready2], [0.12, SW([-0.07, 1.3, 0.38], dv(-0.05, 0.95, 0.3), { ...TWO(-0.085) })],
    [0.3, SW([-0.08, 1.7, 0.24], dv(-0.1, 0.72, -0.68), { ...TWO(-0.085), spine: [-0.1, 0, 0], chest: [-0.05, 0, 0], hip: [0, -0.1, 0] })],
    [0.45, SW([-0.02, 1.15, 0.52], dv(0, -0.2, 1), { ...TWO(-0.085), ...lunge, spine: [0.2, 0, 0], hip: [0, -0.1, 0], chest: [0.05, 0, 0] })],
    [0.6, SW([-0.02, 0.92, 0.42], dv(0, -0.65, 0.75), { ...TWO(-0.085), ...lunge, spine: [0.25, 0, 0], hip: [0, -0.1, 0], chest: [0.05, 0, 0] })], [0.88, ready2], [1, ready2]], V(1, 0, 0));
  swordM('slash', 'Side slash', 'Sweep from right to left', [[0, ready],
    [0.3, SW([-0.45, 1.25, -0.04], dv(-0.55, 0.3, -0.75), { chest: [0, -0.6, 0], hip: [0, -0.35, 0] })],
    [0.45, SW([-0.05, 1.2, 0.5], dv(0.25, 0.05, 1), { ...lunge, chest: [0.1, 0.2, 0], spine: [0.1, 0, 0] })],
    [0.6, SW([0.3, 1.15, 0.3], dv(0.95, 0.05, -0.1), { ...lunge, chest: [0.1, 0.55, 0], spine: [0.1, 0, 0] })], [0.88, ready], [1, ready]]);
  swordM('rising', 'Rising cut', 'Low left, up to the right', [[0, ready],
    [0.3, SW([0.12, 0.85, 0.3], dv(0.55, -0.6, 0.45), { chest: [0.15, 0.45, 0], spine: [0.15, 0, 0], legL: leg(0.35, 1, 0.08), shinL: leg(-0.15, 1), shinR: leg(-0.5, -1) })],
    [0.45, SW([-0.25, 1.45, 0.45], dv(-0.45, 0.75, 0.45), { ...lunge, chest: [-0.05, -0.3, 0] })],
    [0.6, SW([-0.35, 1.62, 0.2], dv(-0.5, 0.8, -0.2), { ...lunge, chest: [-0.05, -0.4, 0] })], [0.88, ready], [1, ready]]);
  swordM('thrust', 'Thrust', 'Step in and stab', [[0, ready],
    [0.3, SW([-0.25, 1.05, -0.02], dv(0.05, 0.15, 1), { chest: [0, -0.3, 0], hip: [0, -0.3, 0] })],
    [0.42, SW([-0.06, 1.22, 0.66], dv(0.05, 0.08, 1), { legL: leg(0.75, 1, 0.08), shinL: leg(0.05, 1), legR: leg(-0.45, -1, 0.1), shinR: leg(-0.7, -1), chest: [0.1, 0.15, 0], spine: [0.15, 0, 0], hip: [0, -0.1, 0], armL: arm(-0.5, 0.5, 1) })],
    [0.58, SW([-0.06, 1.22, 0.64], dv(0.05, 0.08, 1), { legL: leg(0.75, 1, 0.08), shinL: leg(0.05, 1), legR: leg(-0.45, -1, 0.1), shinR: leg(-0.7, -1), chest: [0.1, 0.15, 0], spine: [0.15, 0, 0], hip: [0, -0.1, 0], armL: arm(-0.5, 0.5, 1) })],
    [0.88, ready], [1, ready]]);
  const blockLegs = { legL: leg(0.4, 1, 0.1), shinL: leg(-0.1, 1), legR: leg(-0.25, -1, 0.12), shinR: leg(-0.6, -1) };
  const block = SW([-0.16, 1.55, 0.36], dv(0.95, 0.3, 0.05), { ...TWO(-0.085), ...blockLegs, head: [0.1, 0, 0], chest: [0, 0, 0], hip: [0, -0.1, 0] });
  const K2 = [[0, ready2], [0.22, block], [0.3, SW([-0.16, 1.52, 0.33], dv(0.95, 0.3, 0.05), { ...TWO(-0.085), ...blockLegs, spine: [-0.12, 0, 0], head: [-0.05, 0, 0], hip: [0, -0.1, 0] })], [0.4, block], [0.7, block], [0.92, ready2], [1, ready2]];
  M('block', 'Block', 'Two hands, guard raised', 2.2, (t) => kf(t / 2.2, K2), { prop: 'sword' }); }
// spell: hands apart, palms facing, light gathers between them; then both push forward
{ const apart = { armL: dv(0.35, -0.55, 0.75), foreL: dv(-0.3, 0.35, 0.9), armR: dv(-0.35, -0.55, 0.75), foreR: dv(0.3, 0.35, 0.9), palmL: dv(-1, 0.1, 0), palmR: dv(1, 0.1, 0), palmLw: 1, palmRw: 1, gripL: 0.05, gripR: 0.05 };
  const push = { armL: dv(0.2, 0.15, 1), foreL: dv(0.1, 0.15, 1), armR: dv(-0.2, 0.15, 1), foreR: dv(-0.1, 0.15, 1), palmL: dv(0, 0.3, 1), palmR: dv(0, 0.3, 1), palmLw: 1, palmRw: 1, gripL: 0, gripR: 0, spine: [0.15, 0, 0], legL: leg(0.35, 1), shinL: leg(0.05, 1), legR: leg(-0.25, -1), shinR: leg(-0.4, -1) };
  const K = [[0, S({})], [0.35, S({ ...apart, spine: [-0.05, 0, 0], head: [0.15, 0, 0], orb: 1, legL: leg(0.15, 1), legR: leg(-0.1, -1) })],
    [0.5, S({ ...push, head: [-0.1, 0, 0], orb: 1.3, orbZ: 1.2 })], [0.62, S({ ...push, orb: 0, orbZ: 3 })], [0.9, S({})], [1, S({})]];
  M('spell', 'Cast spell', 'Gather light and throw it', 2.6, (t) => kf(t / 2.6, K), { orb: true }); }

GROUP = 'Gathering';
// --- gathering tools: right hand near the head of the tool, left hand at the end of the handle
const TOOL = (prop, t, dir, o = {}, lg = -0.13) => S({ ...o, prop, ikR: { w: 1, t, pole: [-1, -0.5, -0.4], grip: 0, reach: 0 }, ...TWO(lg, [1, -0.6, -0.3]), toolDir: dir, gripR: 1 });
{ // woodcutting: a low, level swing into the trunk from the right side
  const feet = { legL: leg(0.25, 1, 0.12), legR: leg(-0.15, -1, 0.12), shinL: leg(0.05, 1), shinR: leg(-0.3, -1) };
  const ready = TOOL('axe', [-0.12, 0.95, 0.32], dv(0.3, 0.6, 0.75), { ...feet });
  const wind = TOOL('axe', [-0.42, 1.25, -0.06], dv(-0.45, 0.55, -0.7), { ...feet, chest: [0, -0.7, 0], hip: [0, -0.3, 0], spine: [0.05, -0.1, 0], shinR: leg(-0.45, -1) });
  const hit = TOOL('axe', [-0.04, 0.95, 0.5], dv(0.3, -0.08, 1), { ...feet, legL: leg(0.35, 1, 0.12), shinL: leg(-0.05, 1), chest: [0.1, 0.2, 0], hip: [0, 0.1, 0], spine: [0.2, 0, 0] });
  const K = [[0, ready], [0.38, wind], [0.52, hit], [0.64, TOOL('axe', [-0.04, 0.94, 0.49], dv(0.3, -0.08, 1), { ...feet, legL: leg(0.35, 1, 0.12), shinL: leg(-0.05, 1), chest: [0.12, 0.2, 0], hip: [0, 0.1, 0], spine: [0.22, 0, 0] })], [0.9, ready], [1, ready]];
  M('chop', 'Chop wood', 'Low swing into a tree', 1.8, (t) => kf(t / 1.8, K), { prop: 'axe', world: ['tree'], cam: [[0, 0.9, 0.5], [-2.8, 1.5, 4.2]] }); }
{ // mining: overhead swing that passes beside the head (over the right shoulder), down onto the rock
  const feet = { legL: leg(0.2, 1, 0.1), legR: leg(-0.1, -1, 0.1), shinR: leg(-0.15, -1) };
  const bend = { legL: leg(0.6, 1, 0.12), shinL: leg(-0.4, 1), legR: leg(0.25, -1, 0.12), shinR: leg(-0.7, -1), spine: [0.6, 0, 0], chest: [0.12, 0, 0], head: [0.2, 0, 0] };
  const ready = TOOL('pickaxe', [-0.12, 0.95, 0.3], dv(0.1, 0.6, 1), feet);
  const K = [[0, ready], [0.38, TOOL('pickaxe', [-0.26, 1.72, -0.02], dv(-0.2, 0.5, -0.85), { ...feet, spine: [-0.15, 0, 0], chest: [0, -0.15, 0], head: [0.1, 0.1, 0] })],
    [0.52, TOOL('pickaxe', [-0.05, 0.74, 0.36], dv(0, -0.85, 0.5), { ...feet, ...bend })], [0.64, TOOL('pickaxe', [-0.05, 0.73, 0.35], dv(0, -0.86, 0.5), { ...feet, ...bend })], [0.9, ready], [1, ready]];
  M('mine', 'Mine', 'Pickaxe on a rock', 1.8, (t) => { const P = kf(t / 1.8, K); P.toolAxis = V(1, 0, 0); return P; }, { prop: 'pickaxe', world: ['rock'] }); }
{ // fishing: cast, wait, a bite, strike, fight with the rod bent, pull the fish out
  const base = { legL: leg(0.2, 1, 0.08), legR: leg(-0.1, -1, 0.08) };
  const R = (t, dir, o = {}) => S({ ...base, ...o, prop: 'rod', ikR: { w: 1, t, pole: [-1, -0.6, -0.2], grip: 0, reach: 0 }, ...TWO(-0.13, [1, -0.7, 0]), toolDir: dir, gripR: 1 });
  const hold = (k, b = 0.05) => R([-0.12, 1.0, 0.36], dv(-0.05, 0.5 + 0.05 * k, 1), { bend: b });
  const lean = { spine: [-0.15, 0, 0], legL: leg(0.35, 1, 0.08), shinL: leg(-0.05, 1), legR: leg(-0.05, -1, 0.08), shinR: leg(-0.35, -1) };
  const K = [[0, hold(0)], [0.07, R([-0.2, 1.4, 0.12], dv(-0.05, 0.95, -0.3), { chest: [-0.05, -0.25, 0] })],
    [0.12, R([-0.12, 1.15, 0.5], dv(-0.05, 0.2, 1), { chest: [0.1, 0.15, 0], spine: [0.08, 0, 0], legL: leg(0.3, 1, 0.08), legR: leg(-0.2, -1, 0.08) })],
    [0.2, hold(0)], [0.4, hold(1)], [0.52, hold(0, 0.15)], [0.58, hold(-0.6, 0.3)],
    [0.63, R([-0.12, 1.35, 0.2], dv(-0.05, 0.95, 0.25), { ...lean, bend: 0.95 })], [0.72, R([-0.12, 1.3, 0.24], dv(-0.05, 0.9, 0.4), { ...lean, bend: 0.85 })],
    [0.8, R([-0.15, 1.45, 0.08], dv(-0.05, 0.85, -0.35), { ...lean, spine: [-0.22, 0, 0], bend: 0.7 })],
    [0.86, R([-0.12, 1.25, 0.3], dv(-0.05, 0.85, 0.55), { bend: 0.35, head: [0.1, 0, 0] })], [0.95, R([-0.12, 1.2, 0.32], dv(-0.05, 0.8, 0.6), { bend: 0.3, head: [0.15, 0, 0] })], [1, hold(0)]];
  M('fish', 'Fish', 'Cast, wait for a bite, reel it in', 11, (t) => kf(t / 11, K), { prop: 'rod', world: ['pond'], line: true, cam: [[0, 0.85, 1.1], [3.6, 1.9, 4.8]] }); }
{ // foraging in the game means digging with a shovel: right hand low on the shaft, left hand on the top grip,
  // the top of the handle stays out in front of the body the whole time
  const lean = (a) => ({ spine: [a, 0, 0], chest: [a * 0.3, 0, 0], legL: leg(0.3 + a * 0.4, 1, 0.1), shinL: leg(-0.05 - a * 0.3, 1), legR: leg(-0.05 + a * 0.4, -1, 0.1), shinR: leg(-0.25 - a * 0.4, -1) });
  const D2 = (t, dir, o) => S({ ...o, prop: 'shovel', ikR: { w: 1, t, pole: [-1, -0.4, -0.2], grip: 0, reach: 0 }, ...TWO(0.28, [1, -0.3, -0.5]), toolDir: dir, gripR: 1, toolAxis: V(1, 0, 0) });
  const ready = D2([-0.1, 0.82, 0.45], dv(0.03, 0.97, -0.12), lean(0.25));
  const K = [[0, ready], [0.22, D2([-0.07, 0.76, 0.52], dv(0.04, 0.95, -0.3), lean(0.5))], [0.32, D2([-0.07, 0.66, 0.52], dv(0.04, 0.95, -0.3), { ...lean(0.6), footL: 0.1 })],
    [0.48, D2([-0.08, 0.7, 0.54], dv(0.05, 0.82, -0.57), lean(0.55))], [0.66, D2([-0.2, 0.9, 0.5], dv(0.35, 0.7, -0.6), { ...lean(0.3), chest: [0.05, -0.35, 0] })], [0.85, ready], [1, ready]];
  M('dig', 'Dig (forage)', 'Shovel into a dig patch', 2.4, (t) => kf(t / 2.4, K), { prop: 'shovel', world: ['dirt'] }); }
{ // pick up: kneel, reach right down to the item, take it, stand and look at it
  const kneel = { legL: leg(1.65, 1, 0.14), shinL: leg(0.3, 1), footL: 0, legR: leg(0.65, -1, 0.06), shinR: leg(-1.8, -1), footR: 1.1, drop: 0.5, spine: [0.85, 0, 0], chest: [0.3, 0, 0], head: [0.3, 0, 0], armL: arm(0.9, 0.35, 1), foreL: dv(0.05, -0.75, 0.65), gripL: 0.2 };
  const reach = { w: 1, t: [-0.26, 0.05, 0.42], pole: [-0.6, 0.2, -0.6], grip: 0, reach: 0.05 }, rest = { ...reach, w: 0 };
  const K = [[0, S({ ikR: rest })], [0.25, S({ ...kneel, ikR: { ...reach, w: 0.6 }, gripR: 0 })], [0.4, S({ ...kneel, ikR: reach, gripR: 0 })], [0.47, S({ ...kneel, ikR: reach, gripR: 0.75, hold: 1 })],
    [0.72, S({ ikR: rest, hold: 1, gripR: 0.75, prop: 'mush', toolDir: V(0, 1, 0), armR: arm(0.5, 0.3, -1), foreR: dv(0.35, 0.65, 0.65), head: [0.35, -0.2, 0] })],
    [0.86, S({ ikR: rest, hold: 1, gripR: 0.75, prop: 'mush', toolDir: V(0, 1, 0), armR: arm(0.5, 0.3, -1), foreR: dv(0.35, 0.65, 0.65), head: [0.3, -0.25, 0] })], [1, S({ ikR: rest })]];
  M('pickup', 'Pick up', 'Kneel and take it from the ground', 4.5, (t) => kf(t / 4.5, K), { world: ['mush'], held: 'mush' }); }
GROUP = 'Everyday';
{ const K = [[0, S({})], [0.06, S({ spine: [-0.3, 0, 0], chest: [-0.2, 0, 0.1], head: [-0.35, 0.2, 0], armL: dv(0.7, -0.2, 0.6), armR: dv(-0.7, -0.3, 0.5), foreL: dv(0.5, 0.3, 0.7), foreR: dv(-0.5, 0.2, 0.7), legR: leg(-0.35, -1, 0.08), shinR: leg(-0.5, -1), legL: leg(0.15, 1), shift: [0, -0.06] })],
    [0.25, S({ spine: [0.35, 0, 0], chest: [0.15, 0, 0], head: [0.25, 0, 0], armL: dv(0.2, -0.8, 0.5), foreL: dv(-0.7, 0.5, 0.45), armR: arm(0.4, 0.2, -1), legL: leg(0.3, 1), shinL: leg(-0.2, 1), legR: leg(0.1, -1), shinR: leg(-0.35, -1), shift: [0, -0.08] })],
    [0.55, S({ spine: [0.15, 0, 0], head: [0.1, 0, 0], armL: dv(0.2, -0.8, 0.5), foreL: dv(-0.7, 0.5, 0.45), shift: [0, -0.04] })], [1, S({})]];
  M('hit', 'Get hit', 'Ouch! Stagger back', 1.8, (t) => kf(t / 1.8, K)); }
{ // knocked down, then up again the way people really do it: knees up, roll forward over the feet, one foot planted, push up
  const flail = { spine: [-0.3, 0, 0], head: [-0.3, 0, 0], armL: dv(0.7, 0.1, 0.5), armR: dv(-0.7, 0.1, 0.5) };
  const sitF = { hip: [-0.35, 0, 0], legL: leg(1.25, 1, 0.12), legR: leg(1.25, -1, 0.12), shinL: leg(1.0, 1), shinR: leg(1.0, -1), footL: -0.3, footR: -0.3, armL: dv(0.3, -0.6, -0.75), armR: dv(-0.3, -0.6, -0.75), foreL: dv(0.15, -0.9, -0.3), foreR: dv(-0.15, -0.9, -0.3), head: [0.3, 0, 0] };
  const lie = { hip: [-1.5, 0, 0], legRoot: 1, legL: leg(0.08, 1, 0.1), legR: leg(0.12, -1, 0.1), shinL: leg(0.05, 1, 0.08), shinR: leg(0.1, -1, 0.08), footL: -0.5, footR: -0.5, armL: dv(0.8, -0.4, -0.2), armR: dv(-0.8, -0.4, -0.2), foreL: dv(0.8, -0.2, 0.2), foreR: dv(-0.8, -0.2, 0.2), head: [0.12, 0.2, 0] };
  const tuck = { hip: [-0.2, 0, 0], legL: leg(2.1, 1, 0.14), legR: leg(2.0, -1, 0.14), shinL: leg(0.15, 1), shinR: leg(0.2, -1), spine: [0.45, 0, 0], chest: [0.2, 0, 0], head: [0.2, 0, 0], armL: dv(0.3, -0.75, -0.4), foreL: dv(0.1, -0.95, 0.1), armR: dv(-0.3, -0.75, -0.4), foreR: dv(-0.1, -0.95, 0.1) };
  const fold = { legL: leg(1.6, 1, 0.14), shinL: leg(0.25, 1), legR: leg(1.2, -1, 0.06), shinR: leg(-1.5, -1), footR: 1.35, spine: [0.75, 0, 0], chest: [0.2, 0, 0], head: [-0.1, 0, 0], armL: dv(0.25, -0.8, 0.55), foreL: dv(0.05, -0.9, 0.4), armR: dv(-0.3, -0.85, 0.45), foreR: dv(-0.05, -0.95, 0.3) };
  const kneel = { legL: leg(1.35, 1, 0.12), shinL: leg(0.1, 1), legR: leg(-0.05, -1, 0.06), shinR: leg(-1.45, -1), footR: 1.35, spine: [0.45, 0, 0], chest: [0.1, 0, 0], armL: dv(0.25, -0.55, 0.8), foreL: dv(0.05, -0.85, 0.5) };
  const rise = { legL: leg(0.75, 1, 0.1), shinL: leg(-0.15, 1), legR: leg(-0.45, -1, 0.08), shinR: leg(-0.75, -1), footR: 0.6, spine: [0.5, 0, 0], armL: dv(0.25, -0.65, 0.7), foreL: dv(0.05, -0.85, 0.5) };
  const K = [[0, S({})], [0.06, S(flail)], [0.15, S(sitF)], [0.24, S(lie)], [0.5, S({ ...lie, head: [0.15, -0.25, 0] })], [0.6, S(sitF)], [0.66, S(tuck)], [0.73, S(fold)], [0.8, S(kneel)], [0.88, S(rise)], [0.96, S({})], [1, S({})]];
  M('fall', 'Knocked down', 'Fall, lie still, get up', 6, (t) => breathe(kf(t / 6, K), t)); }
{ // sitting on a stool: the feet stay where they are, the hips move back and down onto the seat
  const feet = { ikFL: { w: 1, t: [0.11, 0.077, 0.06] }, ikFR: { w: 1, t: [-0.11, 0.077, 0.06] } };
  const lap = { ikL: { w: 1, t: [0.15, 0.6, 0.12], pole: [1, -0.2, -0.6], grip: 0, reach: 0 }, ikR: { w: 1, t: [-0.15, 0.6, 0.12], pole: [-1, -0.2, -0.6], grip: 0, reach: 0 }, palmL: dv(-0.2, -1, 0), palmR: dv(0.2, -1, 0), palmLw: 1, palmRw: 1, gripL: 0.25, gripR: 0.25 };
  const sit = { ...feet, ...lap, shift: [0, -0.2], drop: 0.44, spine: [0.08, 0, 0] };
  const half = { ...feet, shift: [0, -0.12], drop: 0.2, spine: [0.45, 0, 0], chest: [0.1, 0, 0], head: [-0.2, 0, 0], armL: arm(0.35, 0.2, 1), armR: arm(0.35, 0.2, -1), foreL: arm(0.6, 0.1, 1), foreR: arm(0.6, 0.1, -1) };
  const st = S({ ...feet });
  const K = [[0, st], [0.08, S(half)], [0.16, S(sit)], [0.35, S({ ...sit, head: [0.05, 0.55, 0] })], [0.55, S({ ...sit, head: [-0.05, -0.5, 0] })], [0.75, S({ ...sit, head: [0.15, 0, 0] })], [0.82, S(half)], [0.9, st], [1, st]];
  M('sit', 'Sit', 'Rest on a stool', 8, (t) => breathe(kf(t / 8, K), t), { world: ['stool'] }); }
