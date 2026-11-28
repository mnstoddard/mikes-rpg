// fishing line, float, bite, fight and the catch, driven by where the motion is in its cycle
function fishing(m, P, t) {
  const ph = window.__freeze != null ? (window.__freeze / m.T) % 1 : (mClock / m.T) % 1, sc = hero.k * (hero.scale || 1);
  // bend the rod toward the ground, more at the tip; it shudders while the fish fights
  const fight = smooth(0.62, 0.64, ph) * (1 - smooth(0.78, 0.8, ph));
  const bend = P.bend + fight * 0.12 * Math.sin(t * 13);
  // where the line ends for a given rod tip
  const land = V(0.15 * sc, 0.012, 2.15 * sc), shore = V(-0.05 * sc, 0.012, 1.55 * sc);
  const lineEnd = (tip) => { const hang = tip.clone().add(V(0, -0.35, 0)); let end, onWater = false, slack = 0;
    if (ph < 0.12) end = hang;
    else if (ph < 0.2) { const k = smooth(0.12, 0.2, ph); end = hang.clone().lerp(land, k); end.y += Math.sin(k * Math.PI) * 0.6; slack = k; }
    else if (ph < 0.62) { end = land.clone(); onWater = true; slack = 1;
      if (ph > 0.52) { const b = smooth(0.52, 0.55, ph); end.y -= b * 0.02 * Math.abs(Math.sin(t * 22)); end.x += b * 0.03 * Math.sin(t * 9); }
      else end.y += 0.006 * Math.sin(t * 3); }
    else if (ph < 0.8) { const k = smooth(0.62, 0.8, ph); end = land.clone().lerp(shore, k); end.x += 0.18 * sc * Math.sin(k * 9) * (1 - k); end.y -= 0.015; onWater = true; slack = 0.2; }
    else { const k = smooth(0.8, 0.86, ph), below = tip.clone().add(V(0, -0.3, 0)); end = shore.clone().lerp(below, k); end.y += Math.sin(k * Math.PI) * 0.3; slack = 0; }
    return { end, onWater, slack }; };
  // the rod bends toward whatever pulls on the line (the fish, or just the weight of the hook), more at the tip
  props.segs.forEach((g) => g.quaternion.identity()); hero.group.updateMatrixWorld(true);
  const tip0 = props.rodTip.getWorldPosition(new THREE.Vector3()), pull = lineEnd(tip0).end.clone().sub(tip0).normalize();
  pull.lerp(V(0, -1, 0), 0.25).normalize();
  props.rod.getWorldQuaternion(_q); _w.copy(pull).applyQuaternion(_q.invert()); _w.y = 0;
  const axis = _w.lengthSq() > 1e-6 ? V(_w.z, 0, -_w.x).normalize() : V(1, 0, 0);
  props.segs.forEach((g, i) => g.quaternion.setFromAxisAngle(axis, bend * 2 * (i + 1) / (props.segs.length * (props.segs.length + 1) / 2)));
  hero.group.updateMatrixWorld(true);
  const tip = props.rodTip.getWorldPosition(new THREE.Vector3());
  const { end, onWater, slack } = lineEnd(tip);
  const fishOut = ph >= 0.8 && ph < 0.97;
  props.bob.visible = !fishOut && ph < 0.97 || ph >= 0.97; props.bob.position.copy(end);
  if (fishOut) { props.fish.visible = true; props.fish.position.copy(end); props.fish.rotation.set(0, t * 1.5, 0.35 * Math.sin(t * 16)); }
  if (onWater && ph > 0.52) { props.splash.visible = true; props.splash.position.set(end.x, 0.01, end.z); const s2 = 1 + 1.5 * ((t * 2) % 1); props.splash.scale.setScalar(s2); props.splash.material.opacity = 0.8 * (1 - (t * 2) % 1); }
  const a = props.line.geometry.attributes.position, sag = 0.15 * slack;
  for (let i = 0; i < props.LN; i++) { const s = i / (props.LN - 1); _w2.lerpVectors(tip, end, s); _w2.y -= Math.sin(s * Math.PI) * sag; a.setXYZ(i, _w2.x, _w2.y, _w2.z); }
  a.needsUpdate = true;
}

