// ---------- tools and scenery for the motions ----------
// Every held tool is modelled with its grip at the origin and its working end pointing up (+y),
// so the hand can hold it by turning its thumb toward +y.
const props = (() => {
  const std = (color, rough = 0.8, metal = 0) => new THREE.MeshStandardMaterial({ color, roughness: rough, metalness: metal });
  const wood = std('#7a5232'), metal = std('#c9ccd2', 0.3, 0.85), dark = std('#3a2a20', 0.7), leather = std('#5b3a22', 0.75), bark = std('#5e4330', 0.95);
  const mesh = (g, m, x = 0, y = 0, z = 0) => { const o = new THREE.Mesh(g, m); o.position.set(x, y, z); return o; };
  const cyl = (r1, r2, h, m, y, seg = 12) => mesh(new THREE.CylinderGeometry(r1, r2, h, seg), m, 0, y, 0);
  const named = (name, ...kids) => { const g = new THREE.Group(); g.name = name; if (kids.length) g.add(...kids); return g; };
  const held = new THREE.Group();
  // sword: grip, guard, pommel, blade
  const tip = mesh(new THREE.ConeGeometry(0.037, 0.1, 4), metal, 0, 0.88, 0); tip.scale.set(0.25, 1, 1); tip.rotation.y = Math.PI / 4;
  const sword = named('sword', cyl(0.016, 0.016, 0.19, leather, -0.01), mesh(new THREE.BoxGeometry(0.035, 0.024, 0.2), metal, 0, 0.1, 0), mesh(new THREE.SphereGeometry(0.024, 12, 8), metal, 0, -0.115, 0),
    mesh(new THREE.BoxGeometry(0.009, 0.7, 0.052), metal, 0, 0.47, 0), tip);
  // axe and pickaxe: the right hand holds near the middle, the left hand at the end
  const axe = named('axe', cyl(0.017, 0.021, 0.82, wood, 0.26), mesh(new THREE.BoxGeometry(0.03, 0.1, 0.1), metal, 0, 0.6, 0.05), mesh(new THREE.BoxGeometry(0.012, 0.17, 0.06), metal, 0, 0.6, 0.12));
  const pick = named('pickaxe', cyl(0.017, 0.021, 0.82, wood, 0.26), mesh(new THREE.BoxGeometry(0.04, 0.05, 0.06), metal, 0, 0.64, 0));
  for (const sg of [1, -1]) { const h = mesh(new THREE.ConeGeometry(0.022, 0.24, 6), metal, 0, 0.61, sg * 0.12); h.rotation.x = sg * (Math.PI / 2 + 0.25); pick.add(h); }
  // shovel: blade at the bottom (-y), handle up
  const shovel = named('shovel', cyl(0.016, 0.016, 0.88, wood, -0.18), cyl(0.012, 0.012, 0.08, wood, 0.28), mesh(new THREE.BoxGeometry(0.13, 0.025, 0.03), dark, 0, 0.31, 0));
  const blade = mesh(new THREE.BoxGeometry(0.2, 0.26, 0.012), metal, 0, -0.72, 0); shovel.add(blade);
  // fishing rod: a chain of short pieces so it can bend
  const rod = named('rod', cyl(0.014, 0.014, 0.26, leather, -0.08, 8));
  const reel = mesh(new THREE.CylinderGeometry(0.03, 0.03, 0.025, 14), metal, 0.03, 0.06, 0); reel.rotation.z = Math.PI / 2; rod.add(reel);
  const segs = []; { let parent = rod; const N = 8, L = 1.55;
    for (let i = 0; i < N; i++) { const g = new THREE.Group(); g.position.y = i ? L / N : 0.05; parent.add(g);
      g.add(cyl(0.011 - 0.008 * (i + 1) / N, 0.011 - 0.008 * i / N, L / N, dark, L / N / 2, 6)); segs.push(g); parent = g; }
    var rodTip = new THREE.Object3D(); rodTip.position.y = L / N; parent.add(rodTip); }
  const mushroom = () => { const g = new THREE.Group(); g.add(cyl(0.011, 0.015, 0.05, std('#f1e9da'), 0.025, 8));
    g.add(mesh(new THREE.SphereGeometry(0.032, 14, 8, 0, Math.PI * 2, 0, Math.PI / 2), std('#c0392b', 0.5), 0, 0.045, 0)); return g; };
  const mushHeld = named('mush', mushroom()); mushHeld.children[0].position.set(0, -0.02, 0.0);
  held.add(sword, axe, pick, shovel, rod, mushHeld);

  // --- more held things (all: grip at the origin, working end toward +y) ---
  const glow = (c, i = 1.2) => new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: i, roughness: 0.4 });
  const glass = (c) => new THREE.MeshStandardMaterial({ color: c, roughness: 0.1, metalness: 0.1, transparent: true, opacity: 0.75 });
  const iron = std('#4a4d54', 0.5, 0.7), brass = std('#b8913a', 0.35, 0.8), stone = std('#8a847b', 0.95), cloth = std('#7d2e2a', 0.8);
  const dagger = named('dagger', cyl(0.015, 0.015, 0.12, leather, -0.005), mesh(new THREE.BoxGeometry(0.03, 0.018, 0.12), brass, 0, 0.065, 0), mesh(new THREE.BoxGeometry(0.007, 0.2, 0.038), metal, 0, 0.17, 0));
  { const t2 = mesh(new THREE.ConeGeometry(0.027, 0.06, 4), metal, 0, 0.3, 0); t2.scale.set(0.25, 1, 1); t2.rotation.y = Math.PI / 4; dagger.add(t2); }
  const great = named('greatsword', cyl(0.017, 0.017, 0.34, leather, -0.08), mesh(new THREE.BoxGeometry(0.04, 0.03, 0.3), metal, 0, 0.11, 0), mesh(new THREE.SphereGeometry(0.03, 12, 8), metal, 0, -0.27, 0),
    mesh(new THREE.BoxGeometry(0.012, 1.0, 0.065), metal, 0, 0.63, 0));
  { const t2 = mesh(new THREE.ConeGeometry(0.046, 0.12, 4), metal, 0, 1.19, 0); t2.scale.set(0.26, 1, 1); t2.rotation.y = Math.PI / 4; great.add(t2); }
  const spear = named('spear', cyl(0.016, 0.016, 2.0, wood, 0.45), mesh(new THREE.ConeGeometry(0.035, 0.24, 4), metal, 0, 1.56, 0));
  const mace = named('mace', cyl(0.016, 0.019, 0.55, wood, 0.15), mesh(new THREE.SphereGeometry(0.055, 12, 10), iron, 0, 0.45, 0));
  for (let i = 0; i < 6; i++) { const f = mesh(new THREE.BoxGeometry(0.012, 0.12, 0.05), iron, 0, 0.45, 0); f.rotation.y = i * Math.PI / 3; f.translateZ(0.05); mace.add(f); }
  const staff = named('staff', cyl(0.018, 0.022, 1.75, wood, 0.15), mesh(new THREE.OctahedronGeometry(0.06, 0), glow('#7fd4ff', 1.4), 0, 1.1, 0));
  for (let i = 0; i < 3; i++) { const c = mesh(new THREE.BoxGeometry(0.01, 0.12, 0.01), wood, 0, 1.04, 0); c.rotation.y = i * 2.1; c.translateZ(0.035); c.rotation.x = 0.35; staff.add(c); }
  const dart = named('dart', cyl(0.006, 0.006, 0.2, wood, 0.04, 6), mesh(new THREE.ConeGeometry(0.01, 0.05, 6), metal, 0, 0.16, 0), mesh(new THREE.BoxGeometry(0.03, 0.05, 0.002), cloth, 0, -0.05, 0));
  const hammer = named('hammer', cyl(0.015, 0.017, 0.38, wood, 0.08), (() => { const hd = mesh(new THREE.CylinderGeometry(0.03, 0.03, 0.13, 10), iron, 0, 0.28, 0); hd.rotation.x = Math.PI / 2; return hd; })());
  const spoon = named('spoon', cyl(0.012, 0.01, 0.5, wood, -0.17, 8), mesh(new THREE.SphereGeometry(0.035, 10, 6, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), wood, 0, -0.44, 0));
  const spoonS = named('spoonS', cyl(0.007, 0.005, 0.2, metal, -0.07, 8), (() => { const b = mesh(new THREE.SphereGeometry(0.022, 10, 6, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), metal, 0, -0.185, 0); b.scale.set(1, 0.5, 1.3); return b; })());
  const flaskG = (c) => { const g = new THREE.Group(); g.add(mesh(new THREE.SphereGeometry(0.043, 16, 12), glass(c), 0, -0.075, 0), cyl(0.021, 0.024, 0.08, glass(c), -0.02, 14), cyl(0.011, 0.016, 0.05, glass('#dfe9ef'), 0.045, 10), cyl(0.013, 0.011, 0.02, std('#8a6a48'), 0.075, 10)); return g; };
  const flask = named('flask', flaskG('#a04fd6'));
  const bread = named('bread', (() => { const b = mesh(new THREE.SphereGeometry(0.06, 14, 10), std('#c08443', 0.7), 0, 0.02, 0); b.scale.set(0.8, 1.5, 0.8); return b; })());
  const seed = named('seed', mesh(new THREE.SphereGeometry(0.01, 6, 5), std('#d9c27a'), 0, 0.02, 0));
  const carrot = () => { const g = new THREE.Group(); const r = mesh(new THREE.ConeGeometry(0.022, 0.13, 10), std('#e0762b', 0.6), 0, -0.075, 0); r.rotation.x = Math.PI; g.add(r);
    for (let i = 0; i < 4; i++) { const l = mesh(new THREE.BoxGeometry(0.008, 0.11, 0.025), std('#4f8f3a', 0.8), 0, 0.05, 0); l.rotation.y = i * 0.8; l.rotation.z = (i - 1.5) * 0.2; g.add(l); } return g; };
  const carrotHeld = named('carrot', carrot());
  const saw = named('saw', cyl(0.018, 0.018, 0.1, wood, 0), mesh(new THREE.BoxGeometry(0.03, 0.05, 0.08), wood, 0, -0.07, 0.03), mesh(new THREE.BoxGeometry(0.003, 0.11, 0.46), metal, 0, -0.13, 0.27));
  const ore = named('ore', (() => { const o = mesh(new THREE.DodecahedronGeometry(0.05, 0), std('#7d5a4a', 0.9, 0.2), 0, 0, 0.03); o.material.flatShading = true; return o; })());
  const tongsR = named('tongsR', mesh(new THREE.BoxGeometry(0.012, 0.5, 0.012), iron, 0.006, 0.22, 0), mesh(new THREE.BoxGeometry(0.012, 0.5, 0.012), iron, -0.006, 0.22, 0.01));
  { const bar = mesh(new THREE.BoxGeometry(0.03, 0.18, 0.03), glow('#ff7a2a', 1.8), 0, 0.5, 0); bar.name = 'bar'; tongsR.add(bar); }
  held.add(dagger, great, spear, mace, staff, dart, hammer, spoon, spoonS, flask, bread, seed, carrotHeld, saw, ore, tongsR);
  // left hand: bow, shield, tongs
  const heldL = new THREE.Group();
  const bow = named('bow'); { const R = 0.6, A = 0.85, arc = new THREE.Mesh(new THREE.TorusGeometry(R, 0.012, 6, 30, 2 * A), wood); arc.rotation.z = -A;
    const w = new THREE.Group(); arc.position.x = -R; w.add(arc, cyl(0.02, 0.02, 0.12, leather, 0)); w.children[1].rotation.z = 0; w.rotation.y = -Math.PI / 2; bow.add(w);
    bow.userData.tips = [V(0, R * Math.sin(A), -(R - R * Math.cos(A))), V(0, -R * Math.sin(A), -(R - R * Math.cos(A)))].map((v) => v.applyAxisAngle(V(0, 1, 0), 0)); }
  const shield = named('shield'); { const d = mesh(new THREE.CylinderGeometry(0.27, 0.27, 0.03, 32), wood, 0, 0, 0); d.rotation.z = Math.PI / 2; d.position.x = 0.07;
    const rim = mesh(new THREE.TorusGeometry(0.27, 0.015, 6, 32), iron, 0.07, 0, 0); rim.rotation.y = Math.PI / 2; const boss = mesh(new THREE.SphereGeometry(0.06, 14, 8, 0, Math.PI * 2, 0, Math.PI / 2), iron, 0.085, 0, 0); boss.rotation.z = -Math.PI / 2;
    shield.add(d, rim, boss); }
  const tongs = named('tongs', mesh(new THREE.BoxGeometry(0.012, 0.45, 0.012), iron, 0.006, 0.2, 0), mesh(new THREE.BoxGeometry(0.012, 0.45, 0.012), iron, -0.006, 0.2, 0.01), mesh(new THREE.BoxGeometry(0.025, 0.14, 0.025), glow('#ff7a2a', 1.6), 0, 0.46, 0));
  const flaskL = named('flaskL', flaskG('#3fb37a'));
  heldL.add(bow, shield, tongs, flaskL);
  // things that fly
  const arrow = named('arrow', cyl(0.005, 0.005, 0.72, wood, 0.36, 6), mesh(new THREE.ConeGeometry(0.012, 0.05, 4), metal, 0, 0.74, 0), mesh(new THREE.BoxGeometry(0.002, 0.08, 0.025), cloth, 0, 0.05, 0));
  const dartFly = named('dart', ...dart.children.map((c) => c.clone()));
  const bowl = named('bowl', (() => { const b = mesh(new THREE.SphereGeometry(0.075, 18, 10, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), std('#a8743f', 0.7), 0, 0.075, 0); b.material.side = THREE.DoubleSide; return b; })(),
    (() => { const d = mesh(new THREE.CircleGeometry(0.068, 20), std('#c8843a', 0.45), 0, 0.06, 0); d.rotation.x = -Math.PI / 2; return d; })());
  const fly = new THREE.Group(); fly.add(arrow, dartFly, bowl); for (const c of fly.children) c.visible = false;
  const string = new THREE.Line(new THREE.BufferGeometry().setFromPoints([V(0, 0, 0), V(0, 0, 0), V(0, 0, 0)]), new THREE.LineBasicMaterial({ color: '#e8e0cc' })); string.frustumCulled = false; string.visible = false;
  const world = {
    tree: (() => { const g = new THREE.Group(); g.add(cyl(0.17, 0.21, 2.4, bark, 1.2, 14));
      const leaves = mesh(new THREE.IcosahedronGeometry(0.75, 1), std('#4f7a3a', 0.9), 0.1, 2.75, 0); leaves.material.flatShading = true; g.add(leaves);
      const cut = mesh(new THREE.BoxGeometry(0.05, 0.08, 0.06), std('#d9b98a'), -0.1, 0.92, -0.15); g.add(cut); g.position.set(0.12, 0, 1.22); return g; })(),
    rock: (() => { const m = mesh(new THREE.DodecahedronGeometry(0.24, 0), std('#8d8a84', 0.95), 0, 0.12, 0.72); m.scale.set(1.15, 0.65, 1); m.material.flatShading = true; return m; })(),
    pond: (() => { const m = mesh(new THREE.CircleGeometry(0.9, 40), new THREE.MeshStandardMaterial({ color: '#4f87a8', roughness: 0.15, metalness: 0.1, transparent: true, opacity: 0.85 }), 0, 0.004, 2.3); m.rotation.x = -Math.PI / 2; return m; })(),
    mush: (() => { const g = mushroom(); g.position.set(-0.26, 0, 0.42); return g; })(),
    dirt: (() => { const g = new THREE.Group(); const d = mesh(new THREE.CircleGeometry(0.3, 24), std('#6b4a30', 1), 0, 0.004, 0); d.rotation.x = -Math.PI / 2;
      const mound = mesh(new THREE.SphereGeometry(0.14, 14, 8, 0, Math.PI * 2, 0, Math.PI / 2), std('#5c3f28', 1), -0.32, 0, 0.05); mound.scale.y = 0.45; g.add(d, mound); g.position.set(-0.02, 0, 0.68); return g; })(),
    anvil: (() => { const g = new THREE.Group(); g.add(cyl(0.2, 0.24, 0.5, bark, 0.25, 14)); const a = mesh(new THREE.BoxGeometry(0.16, 0.12, 0.36), iron, 0, 0.56, 0); const h = mesh(new THREE.ConeGeometry(0.06, 0.18, 10), iron, 0, 0.58, 0.26); h.rotation.x = Math.PI / 2;
      g.add(a, h, mesh(new THREE.BoxGeometry(0.1, 0.06, 0.2), iron, 0, 0.47, 0)); g.position.set(-0.05, 0, 0.55); g.rotation.y = 0.0; return g; })(),
    furnace: (() => { const g = new THREE.Group(); const b = mesh(new THREE.BoxGeometry(0.8, 1.2, 0.6), stone, 0, 0.6, 0); b.material.flatShading = true;
      g.add(b, mesh(new THREE.BoxGeometry(0.32, 0.26, 0.04), glow('#ff6a1f', 2.2), 0, 0.62, -0.29), cyl(0.12, 0.14, 0.5, stone, 1.45)); g.position.set(-0.05, 0, 0.92); return g; })(),
    stove: (() => { const g = new THREE.Group(); g.add(mesh(new THREE.BoxGeometry(0.7, 0.78, 0.5), iron, 0, 0.39, 0), mesh(new THREE.BoxGeometry(0.2, 0.12, 0.02), glow('#ff6a1f', 1.6), 0, 0.25, -0.26));
      const pot = cyl(0.16, 0.13, 0.17, dark, 0.865, 20); const soup = mesh(new THREE.CircleGeometry(0.15, 20), std('#a8642b', 0.5), 0, 0.93, 0); soup.rotation.x = -Math.PI / 2; g.add(pot, soup); g.position.set(-0.02, 0, 0.6); return g; })(),
    table: (() => { const g = new THREE.Group(); g.add(mesh(new THREE.BoxGeometry(1.0, 0.05, 0.5), wood, 0, 0.8, 0)); for (const [x, z] of [[-0.45, -0.2], [0.45, -0.2], [-0.45, 0.2], [0.45, 0.2]]) g.add(mesh(new THREE.BoxGeometry(0.05, 0.8, 0.05), wood, x, 0.4, z));
      g.position.set(0, 0, 0.62); return g; })(),
    plank: (() => { const p = mesh(new THREE.BoxGeometry(0.7, 0.04, 0.2), std('#c49a63', 0.8), -0.1, 0.845, 0.6); return p; })(),
    cauldron: (() => { const g = new THREE.Group(); g.add(mesh(new THREE.SphereGeometry(0.1, 16, 10, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), iron, 0, 0.93, 0)); const b = mesh(new THREE.CircleGeometry(0.095, 20), glow('#5fe0a0', 0.6), 0, 0.925, 0); b.rotation.x = -Math.PI / 2; g.add(b);
      const f2 = flaskG('#e0b040'); f2.position.set(0.3, 0.87, 0.05); g.add(f2); g.position.set(-0.08, 0, 0.58); return g; })(),
    altar: (() => { const g = new THREE.Group(); const b = mesh(new THREE.CylinderGeometry(0.22, 0.28, 0.9, 8), stone, 0, 0.45, 0); b.material.flatShading = true; g.add(b);
      const book = mesh(new THREE.BoxGeometry(0.22, 0.04, 0.16), std('#3a3070', 0.6), 0, 0.92, 0); book.rotation.y = 0.2; g.add(book); g.position.set(0, 0, 0.55); return g; })(),
    crops: (() => { const g = new THREE.Group(); const d = mesh(new THREE.PlaneGeometry(1.4, 0.4), std('#6b4a30', 1), 0, 0.004, 0); d.rotation.x = -Math.PI / 2; g.add(d);
      for (const x of [0.5, 0.25, -0.5]) { const c = carrot(); c.position.set(x, 0.06, 0); c.scale.setScalar(0.9); g.add(c); } g.position.set(-0.1, 0, 0.5); return g; })(),
    carrot: (() => { const c = carrot(); c.position.set(-0.26, 0.06, 0.42); return c; })(),
    soil: (() => { const m = mesh(new THREE.CircleGeometry(0.22, 24), std('#6b4a30', 1), -0.2, 0.004, 0.45); m.rotation.x = -Math.PI / 2; return m; })(),
    hole: (() => { const m = mesh(new THREE.CircleGeometry(0.05, 16), std('#3a2616', 1), -0.25, 0.007, 0.42); m.rotation.x = -Math.PI / 2; return m; })(),
    stool: (() => { const m = cyl(0.15, 0.13, 0.4, wood, 0.2, 16); m.position.z = -0.2; return m; })(),
  };
  for (const o of Object.values(world)) { o.visible = false; scene.add(o); }
  scene.add(fly, string);
  const orb = new THREE.Sprite(new THREE.SpriteMaterial({ map: radial([[0, 'rgba(255,255,255,1)'], [0.25, 'rgba(160,220,255,.9)'], [1, 'rgba(60,140,255,0)']]), blending: THREE.AdditiveBlending, depthWrite: false, transparent: true }));
  orb.visible = false; scene.add(orb);
  const LN = 18, lineGeo = new THREE.BufferGeometry(); lineGeo.setAttribute('position', new THREE.BufferAttribute(new Float32Array(LN * 3), 3));
  const line = new THREE.Line(lineGeo, new THREE.LineBasicMaterial({ color: '#3b2f25' })); line.frustumCulled = false; line.visible = false; scene.add(line);
  const bob = mesh(new THREE.SphereGeometry(0.018, 10, 8), std('#d63c2f', 0.5)); bob.visible = false; scene.add(bob);
  const fish = new THREE.Group(); { const body = mesh(new THREE.SphereGeometry(0.05, 14, 10), std('#8fa6b5', 0.35, 0.4)); body.scale.set(0.45, 1, 2.6);
    const tail = mesh(new THREE.ConeGeometry(0.045, 0.07, 4), std('#6f8798', 0.4, 0.3), 0, 0, -0.15); tail.rotation.x = -Math.PI / 2; tail.scale.set(0.25, 1, 1);
    const g = new THREE.Group(); g.add(body, tail); g.rotation.x = -Math.PI / 2; g.position.y = -0.13; fish.add(g); }
  fish.visible = false; scene.add(fish);
  const splash = mesh(new THREE.RingGeometry(0.04, 0.06, 24), new THREE.MeshBasicMaterial({ color: '#e9f4ff', transparent: true, opacity: 0.8, depthWrite: false })); splash.rotation.x = -Math.PI / 2; splash.visible = false; scene.add(splash);
  return { held, heldL, fly, string, world, orb, line, bob, fish, splash, rodTip, segs, rod, LN };
})();

