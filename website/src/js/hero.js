import * as THREE from 'three';

const BOOK_COUNT = 24;
const K = 70;      // spring stiffness
const C = 12.5;    // damping
const SUBSTEPS = 4;
const DT_CAP = 0.05;

let scene, camera, renderer, books = [], clock, raycaster, pointer;
let width, height, isMobile, prefersReduced;
let targetX = 0, targetY = 0;
let mouseX = 0, mouseY = 0;
let animationId;

const hymnTitles = [
  'Amazing Grace', 'Great Is Thy Faithfulness', 'Blessed Assurance', 'How Great Thou Art',
  'It Is Well With My Soul', 'What A Friend We Have In Jesus', 'The Old Rugged Cross',
  'In The Garden', 'Holy Holy Holy', 'Jesus Paid It All', 'To God Be The Glory',
  'Near The Cross', 'Rock Of Ages', 'When I Survey The Wondrous Cross', 'At The Cross',
  'I Surrender All', 'Leaning On The Everlasting Arms', 'Tis So Sweet To Trust In Jesus',
  'When We All Get To Heaven', 'The Love Of God', 'He Leadeth Me', 'Sweet Hour Of Prayer',
  'The King Of Love My Shepherd Is', 'I Need Thee Every Hour', 'All Hail The Power Of Jesus Name'
];

function createCoverTexture(index) {
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 384;
  const ctx = canvas.getContext('2d');

  const hue = (index * 47) % 360;
  const grad = ctx.createLinearGradient(0, 0, 256, 384);
  grad.addColorStop(0, '#0a0a0a');
  grad.addColorStop(0.45, '#121212');
  grad.addColorStop(1, '#1B1B1D');
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, 256, 384);

  // Spine band
  ctx.fillStyle = index % 2 === 0 ? '#800020' : '#A83250';
  ctx.fillRect(0, 0, 40, 384);
  ctx.fillStyle = 'rgba(216, 139, 155, 0.35)';
  ctx.fillRect(32, 0, 8, 384);

  // Cover gradient bands
  ctx.fillStyle = 'rgba(128, 0, 32, 0.10)';
  ctx.fillRect(40, 0, 216, 64);
  ctx.fillStyle = 'rgba(168, 50, 80, 0.10)';
  ctx.fillRect(40, 320, 216, 64);

  // Title text
  ctx.fillStyle = '#F5F0E8';
  ctx.font = 'bold 20px Georgia, serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  const title = hymnTitles[index % hymnTitles.length];
  ctx.fillText(title, 128, 200);

  ctx.fillStyle = '#A5A1A0';
  ctx.font = '13px Inter, sans-serif';
  ctx.fillText('FSF HYMN', 128, 250);

  // Page curl corner
  ctx.fillStyle = 'rgba(245, 240, 232, 0.12)';
  ctx.beginPath();
  ctx.moveTo(256, 384);
  ctx.lineTo(256, 300);
  ctx.lineTo(200, 384);
  ctx.fill();

  const tex = new THREE.CanvasTexture(canvas);
  tex.needsUpdate = true;
  return tex;
}

function createBook(index) {
  const group = new THREE.Group();

  const coverW = 0.9, coverH = 1.5, coverD = 0.14;

  // Pages block
  const pageGeo = new THREE.BoxGeometry(coverW - 0.025, coverH, coverD - 0.02);
  const pageMat = new THREE.MeshStandardMaterial({ color: 0xF5F0E8, roughness: 0.85, metalness: 0.05 });
  const pages = new THREE.Mesh(pageGeo, pageMat);
  pages.position.x = -coverD / 4;
  group.add(pages);

  // Page edges
  const edgeGeo = new THREE.BoxGeometry(coverW - 0.025, coverH, 0.02);
  const edgeMat = new THREE.MeshStandardMaterial({ color: 0xE8DCC8, roughness: 0.9, metalness: 0.02 });
  const pageEdge = new THREE.Mesh(edgeGeo, edgeMat);
  pageEdge.position.set(-coverD / 4, 0, coverD / 2 - 0.015);
  group.add(pageEdge);

  // Cover
  const coverTex = createCoverTexture(index);
  const coverMat = new THREE.MeshStandardMaterial({ map: coverTex, roughness: 0.7, metalness: 0.1 });
  const coverGeo = new THREE.BoxGeometry(coverW, coverH, coverD);
  const cover = new THREE.Mesh(coverGeo, coverMat);
  cover.position.x = coverD / 4;
  group.add(cover);

  // Spine
  const spineMat = new THREE.MeshStandardMaterial({ color: index % 2 === 0 ? 0x800020 : 0xA83250, roughness: 0.8, metalness: 0.1 });
  const spineGeo = new THREE.BoxGeometry(0.025, coverH, coverD);
  const spine = new THREE.Mesh(spineGeo, spineMat);
  spine.position.x = -coverW / 2 + 0.012;
  group.add(spine);

  // Back cover
  const backMat = new THREE.MeshStandardMaterial({ color: 0x121212, roughness: 0.9, metalness: 0.05 });
  const backGeo = new THREE.BoxGeometry(coverW * 0.95, coverH, coverD * 0.5);
  const back = new THREE.Mesh(backGeo, backMat);
  back.position.x = -coverW / 2 - coverD * 0.35;
  group.add(back);

  // Rest state
  group.userData = {
    tx: 0, ty: 0, tz: 0,      // target
    x: 0, y: 0, z: 0,         // current
    vx: 0, vy: 0, vz: 0,      // velocity
    ox: 0, oy: 0, oz: 0,      // original
    rise: 0
  };

  scene.add(group);
  books.push(group);
  return group;
}

function init() {
  const canvas = document.querySelector('.hero-canvas');
  const fallback = document.querySelector('.webgl-fallback');

  scene = new THREE.Scene();
  scene.background = null;

  width = window.innerWidth;
  height = window.innerHeight;
  isMobile = width <= 768;
  prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  camera = new THREE.PerspectiveCamera(45, width / height, 0.1, 100);
  camera.position.set(0, 0, isMobile ? 6 : 7);
  camera.lookAt(0, 0, 0);

  renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
  renderer.setSize(width, height);
  renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.1;

  // Lights
  const ambient = new THREE.AmbientLight(0xffffff, 0.35);
  scene.add(ambient);

  const dir = new THREE.DirectionalLight(0xffffff, 0.9);
  dir.position.set(3, 5, 4);
  scene.add(dir);

  const rim = new THREE.DirectionalLight(0xa83250, 0.35);
  rim.position.set(-3, 2, -4);
  scene.add(rim);

  const fill = new THREE.DirectionalLight(0x800020, 0.2);
  fill.position.set(0, -2, 2);
  scene.add(fill);

  // Create books
  const startX = isMobile ? -10 : -20;
  const stepX = isMobile ? 1.75 : 1.85;
  for (let i = 0; i < BOOK_COUNT; i++) {
    const b = createBook(i);
    const x = startX + i * stepX;
    const z = Math.sin(i / BOOK_COUNT * Math.PI) * (isMobile ? 1.2 : 1.6);
    b.position.set(x, 0, z);
    b.userData.ox = x;
    b.userData.oy = 0;
    b.userData.oz = z;
  }

  raycaster = new THREE.Raycaster();
  pointer = new THREE.Vector2();
  clock = new THREE.Clock();

  window.addEventListener('resize', onResize);
  window.addEventListener('pointermove', onPointerMove);
  window.addEventListener('touchmove', onTouchMove, { passive: true });

  if (prefersReduced) {
    books.forEach(b => {
      b.position.set(b.userData.ox, b.userData.oy, b.userData.oz);
    });
    render();
    return;
  }

  animate();
}

function onResize() {
  width = window.innerWidth;
  height = window.innerHeight;
  isMobile = width <= 768;
  camera.aspect = width / height;
  camera.updateProjectionMatrix();
  renderer.setSize(width, height);
}

function onPointerMove(e) {
  if (prefersReduced) return;
  const cx = window.innerWidth / 2;
  const cy = window.innerHeight / 2;
  mouseX = (e.clientX - cx) / cx;
  mouseY = (e.clientY - cy) / cy;
}

function onTouchMove(e) {
  if (prefersReduced) return;
  const t = e.touches[0];
  const cx = window.innerWidth / 2;
  const cy = window.innerHeight / 2;
  mouseX = (t.clientX - cx) / cx;
  mouseY = (t.clientY - cy) / cy;
}

function updateSprings(dt) {
  const invSub = dt / SUBSTEPS;
  for (let s = 0; s < SUBSTEPS; s++) {
    books.forEach(b => {
      const ud = b.userData;
      const dx = ud.tx - ud.x;
      const dy = ud.ty - ud.y;
      const dz = ud.tz - ud.z;

      // influence from pointer
      const infl = Math.exp(-(ud.ox * ud.ox + ud.oz * ud.oz) / 2.5) * 1.1;
      const targetRise = infl * Math.max(0, -mouseY * 0.8 + Math.abs(mouseX) * 0.3);
      ud.rise += (targetRise - ud.rise) * 0.15;

      const ax = K * dx - C * ud.vx;
      const ay = K * (dy - ud.rise * 1.2) - C * ud.vy;
      const az = K * (dz + ud.rise * 0.5) - C * ud.vz;

      ud.vx += ax * invSub;
      ud.vy += ay * invSub;
      ud.vz += az * invSub;

      ud.x += ud.vx * invSub;
      ud.y += ud.vy * invSub;
      ud.z += ud.vz * invSub;

      b.position.set(ud.x, ud.y, ud.z);

      // tilt slightly based on movement
      b.rotation.z = ud.vx * 0.05;
      b.rotation.x = -ud.vy * 0.02;
    });
  }
}

function animate() {
  animationId = requestAnimationFrame(animate);
  const dt = Math.min(clock.getDelta(), DT_CAP);
  updateSprings(dt);
  renderer.render(scene, camera);
}

function render() {
  renderer.render(scene, camera);
}

window.addEventListener('load', () => {
  try {
    init();
  } catch (e) {
    console.error('WebGL failed:', e);
    document.querySelector('.hero-canvas').style.display = 'none';
    document.querySelector('.webgl-fallback').style.display = 'flex';
  }
});

window.addEventListener('unload', () => {
  if (animationId) cancelAnimationFrame(animationId);
  if (renderer) {
    renderer.dispose();
    books.forEach(b => {
      b.traverse(obj => {
        if (obj.geometry) obj.geometry.dispose();
        if (obj.material) {
          const mats = Array.isArray(obj.material) ? obj.material : [obj.material];
          mats.forEach(m => { if (m.map) m.map.dispose(); m.dispose(); });
        }
      });
    });
  }
});
