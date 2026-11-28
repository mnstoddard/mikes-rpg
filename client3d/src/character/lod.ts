// Simpler characters far away.
//
// Up close a character is about 30,000 triangles, but 20 metres away its head is
// only a few pixels tall, so most of that detail can't be seen. Each detailed
// part of a character gets two simpler shapes made from its own points (nearby
// points merged into one), and the game swaps to them as the camera moves away.
// The points are shared, so the simpler shapes move and bend exactly like the
// full one. Close up, nothing changes.
import * as THREE from "three";

/** Where the game's camera is. The game sets this every frame; the Character Workshop never does. */
export const lodCamera = new THREE.Vector3();

/** Merge points closer than this (metres) for each simpler level: [middle distance, far away]. */
const CELLS = [0.02, 0.045];
/** Camera distance (metres) where each simpler level starts. */
const NEAR = 14, FAR = 28;
/** How far past a switch point you go before it switches back (so it doesn't flicker at the edge). */
const SLACK = 1.5;
/** Parts smaller than this many triangles stay as they are. */
const MIN_TRIS = 300;

function tris(g: THREE.BufferGeometry) {
  return (g.index ? g.index.count : g.attributes.position.count) / 3;
}

/** A copy of g with nearby points merged, sharing g's points; null if it wouldn't save much. */
function simplify(g: THREE.BufferGeometry, cell: number): THREE.BufferGeometry | null {
  const pos = g.attributes.position;
  const rep = new Uint32Array(pos.count);
  const seen = new Map<number, number>();
  for (let i = 0; i < pos.count; i++) {
    // The cell a point is in, as one number (a character fits well inside ±1000 cells).
    const k = ((Math.floor(pos.getX(i) / cell) + 1024) * 2048 + (Math.floor(pos.getY(i) / cell) + 1024)) * 2048 + (Math.floor(pos.getZ(i) / cell) + 1024);
    const r = seen.get(k);
    if (r === undefined) { seen.set(k, i); rep[i] = i; } else rep[i] = r;
  }
  const n = g.index ? g.index.count : pos.count;
  const at = (i: number) => (g.index ? g.index.getX(i) : i);
  const out: number[] = [];
  for (let i = 0; i < n; i += 3) {
    const a = rep[at(i)], b = rep[at(i + 1)], c = rep[at(i + 2)];
    if (a !== b && b !== c && a !== c) out.push(a, b, c);
  }
  if (out.length > n * 0.7) return null;
  const s = new THREE.BufferGeometry();
  for (const name of Object.keys(g.attributes)) s.setAttribute(name, g.attributes[name]);
  s.setIndex(out);
  if (!g.boundingSphere) g.computeBoundingSphere();
  s.boundingSphere = g.boundingSphere!.clone();
  return s;
}

interface Part { mesh: THREE.Mesh; levels: THREE.BufferGeometry[] }

/** Find a character's detailed parts and make their simpler shapes. */
export function makeLod(root: THREE.Object3D) {
  const parts: Part[] = [];
  const extra: THREE.BufferGeometry[] = [];
  root.traverse((o) => {
    const m = o as THREE.Mesh;
    // Parts that bend around the legs (robes) change their own shape every frame: leave them be.
    if (!m.isMesh || m.userData.noLod || m.geometry.groups.length || tris(m.geometry) < MIN_TRIS) return;
    const levels = [m.geometry];
    for (const cell of CELLS) {
      const s = simplify(m.geometry, cell);
      levels.push(s ?? levels[levels.length - 1]);
      if (s) extra.push(s);
    }
    parts.push({ mesh: m, levels });
  });
  let level = 0;
  const where = new THREE.Vector3();
  return {
    /** Pick the level for this frame from how far the camera is. */
    update(object: THREE.Object3D) {
      if (!parts.length) return;
      const d = object.getWorldPosition(where).distanceTo(lodCamera);
      const want = level === 0 ? (d > NEAR + SLACK ? (d > FAR + SLACK ? 2 : 1) : 0)
        : level === 1 ? (d < NEAR - SLACK ? 0 : d > FAR + SLACK ? 2 : 1)
        : (d < NEAR - SLACK ? 0 : d < FAR - SLACK ? 1 : 2);
      if (want === level) return;
      level = want;
      for (const p of parts) p.mesh.geometry = p.levels[level];
    },
    /** Put the full shapes back (before something else reads or copies the meshes). */
    full() {
      if (level === 0) return;
      level = 0;
      for (const p of parts) p.mesh.geometry = p.levels[0];
    },
    dispose() {
      this.full();
      // The simpler shapes share the full shapes' points, which the character frees itself.
      for (const s of extra) { for (const name of Object.keys(s.attributes)) s.deleteAttribute(name); s.dispose(); }
    },
  };
}
