    // tools and effects
    const want = m.held || P.prop || m.prop, wantL = P.propL || m.propL;
    props.held.children.forEach((c) => { c.visible = c.name === want && (!m.held || c.name !== m.held || P.hold > 0.5) && !(m.proj === c.name && P.fly > 0); });
    props.heldL.children.forEach((c) => { c.visible = c.name === wantL; });
    hero.group.updateMatrixWorld(true);
    const place = (grp, s) => { const wb = hero.B['wrist.' + s], hd = hero.hand[s]; wb.getWorldQuaternion(_q);
      _w.copy(hd.grip).applyMatrix4(wb.matrixWorld); hero.group.worldToLocal(grp.position.copy(_w));
      const Y = hd.g.clone().applyQuaternion(_q), Z = hd.f.clone().applyQuaternion(_q);
      // a swing axis, when given, keeps the tool's working face square to the swing so it doesn't spin in the hand
      if (s === 'R' && P.toolAxis) { const A = P.toolAxis.clone(); hero.group.getWorldQuaternion(_q2); A.applyQuaternion(_q2); const Z2 = new THREE.Vector3().crossVectors(A, Y); if (Z2.lengthSq() > 1e-4) Z.copy(Z2.normalize()); }
      const X = new THREE.Vector3().crossVectors(Y, Z).normalize(); Z.crossVectors(X, Y);
      grp.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(X, Y, Z)); grp.updateMatrixWorld(true); };
    if (want) place(props.held, 'R');
    if (wantL) place(props.heldL, 'L');
    { const tr = props.held.getObjectByName('tongsR'); tr.getObjectByName('bar').visible = P.hold > 0.5; }
    if (m.world && m.held && props.world[m.held]) props.world[m.held].visible = P.hold < 0.5;
    if (m.world && m.world.includes('mush')) props.world.mush.visible = P.hold < 0.5;
    if (m.world && m.world.includes('hole')) props.world.hole.visible = P.hold > 0.5;
    // bow: the string runs tip, nock, tip; while drawn, the nock sits in the right fist and the arrow lies along the left fist
    props.string.visible = wantL === 'bow';
    const fistW = (s, out) => out.copy(hero.hand[s].grip).applyMatrix4(hero.B['wrist.' + s].matrixWorld);
    const arrow = props.fly.getObjectByName('arrow'), dartF = props.fly.getObjectByName('dart'), bowl = props.fly.getObjectByName('bowl');
    arrow.visible = dartF.visible = false; bowl.visible = !!m.bowl;
    if (m.bowl) { fistW('L', bowl.position); bowl.position.y += 0.025; bowl.position.z += 0.01; bowl.quaternion.identity(); }
    if (wantL === 'bow') { const bw = props.heldL.getObjectByName('bow'), tips = bw.userData.tips.map((v) => v.clone().applyMatrix4(props.heldL.matrixWorld));
      fistW('R', _w); const mid = tips[0].clone().add(tips[1]).multiplyScalar(0.5);
      const nock = P.draw > 0.02 ? mid.clone().lerp(_w, Math.min(1, P.draw)) : mid; props.string.geometry.setFromPoints([tips[0], nock, tips[1]]);
      if (P.nock > 0.5 && P.fly <= 0) { fistW('L', _w2); const d = _w2.clone().sub(nock).normalize(); arrow.visible = true;
        arrow.position.copy(nock).addScaledVector(d, -0.02); arrow.quaternion.setFromUnitVectors(V(0, 1, 0), d); } }
    // a thrown or loosed thing starts exactly where it left the hand and keeps going the way it was pointing, dropping a little
    if (m.proj && P.fly > 0 && m._rel) { const obj = m.proj === 'arrow' ? arrow : dartF, r = m._rel, g = 0.05 * P.fly * P.fly;
      obj.visible = true; obj.position.copy(r.p).addScaledVector(r.d, P.fly); obj.position.y -= g;
      const vel = r.d.clone(); vel.y -= 0.1 * P.fly; obj.quaternion.setFromUnitVectors(V(0, 1, 0), vel.normalize()); }
    props.orb.visible = !!m.orb && P.orb > 0.02;
    if (props.orb.visible) {
      if (m.orbAt === 'tip') { _w.set(0, m.tipLen || 1.1, 0).applyMatrix4(props.held.matrixWorld); }
      else if (m.orbAt) { const k = hero.k * hero.scale; _w.set(m.orbAt[0] * k, m.orbAt[1], m.orbAt[2] * k); }
      else { hero.B['wrist.L'].getWorldPosition(_w); hero.B['wrist.R'].getWorldPosition(_w2); _w.add(_w2).multiplyScalar(0.5); _w.y += 0.03; _w.z += 0.1; }
      _w.z += P.orbZ; props.orb.position.copy(_w); props.orb.scale.setScalar((m.orbSize || 0.22) * P.orb * (1 + 0.08 * Math.sin(t * 20))); }
    props.line.visible = props.bob.visible = !!m.line; props.fish.visible = props.splash.visible = false;
    if (m.line) fishing(m, P, t);
    shadow.position.x = hero.B.root.position.x;
