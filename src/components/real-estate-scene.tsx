"use client";

import { useEffect, useRef } from "react";
import * as THREE from "three";

export default function RealEstateScene() {
  const hostRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;

    const scene = new THREE.Scene();
    scene.fog = new THREE.Fog(0x10251d, 15, 34);

    const camera = new THREE.PerspectiveCamera(34, 1, 0.1, 100);
    camera.position.set(11, 9, 15);
    camera.lookAt(0, 0.8, 0);

    const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, powerPreference: "high-performance" });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.65));
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.18;
    renderer.shadowMap.enabled = true;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    renderer.setClearColor(0x10251d, 0);
    renderer.domElement.className = "real-estate-canvas";
    renderer.domElement.setAttribute("aria-label", "نمای سه‌بعدی تعاملی مجموعه‌ای از ساختمان‌های مدرن");
    host.appendChild(renderer.domElement);

    scene.add(new THREE.HemisphereLight(0xe4f2dc, 0x233d30, 2.15));
    const key = new THREE.DirectionalLight(0xffedcf, 4.2);
    key.position.set(-7, 13, 8);
    key.castShadow = true;
    key.shadow.mapSize.set(1024, 1024);
    key.shadow.camera.left = -13;
    key.shadow.camera.right = 13;
    key.shadow.camera.top = 13;
    key.shadow.camera.bottom = -13;
    scene.add(key);
    const rim = new THREE.DirectionalLight(0x9bdcbd, 2.4);
    rim.position.set(8, 7, -9);
    scene.add(rim);
    const glow = new THREE.PointLight(0xb9e979, 14, 18);
    glow.position.set(-2, 4, 1);
    scene.add(glow);

    const world = new THREE.Group();
    scene.add(world);

    const mat = (color: number, roughness = 0.72, metalness = 0.04) =>
      new THREE.MeshStandardMaterial({ color, roughness, metalness });
    const grass = mat(0x597b55);
    const edge = mat(0x233f32);
    const concrete = mat(0xc9d0c0, 0.86);
    const glass = new THREE.MeshPhysicalMaterial({ color: 0x315e58, roughness: 0.19, metalness: 0.36, clearcoat: 0.8, clearcoatRoughness: 0.14 });
    const glassLit = new THREE.MeshStandardMaterial({ color: 0xc3dfc5, emissive: 0x426e53, emissiveIntensity: 0.22, roughness: 0.25, metalness: 0.2 });
    const darkGlass = new THREE.MeshStandardMaterial({ color: 0x193e36, roughness: 0.18, metalness: 0.42 });
    const warm = mat(0xd9c8a4, 0.78);
    const water = new THREE.MeshPhysicalMaterial({ color: 0x55a69a, roughness: 0.12, metalness: 0.2, transparent: true, opacity: 0.88, clearcoat: 1 });

    const box = (parent: THREE.Object3D, size: [number, number, number], position: [number, number, number], material: THREE.Material, cast = true) => {
      const mesh = new THREE.Mesh(new THREE.BoxGeometry(...size), material);
      mesh.position.set(...position);
      mesh.castShadow = cast;
      mesh.receiveShadow = true;
      parent.add(mesh);
      return mesh;
    };

    // Floating landscaped site, layered like a miniature architectural model.
    box(world, [12.4, 0.48, 8.6], [0, -0.3, 0], edge);
    box(world, [12.1, 0.22, 8.3], [0, 0.03, 0], grass);
    box(world, [11.75, 0.045, 7.95], [0, 0.16, 0], mat(0x78966c), false);

    // Pale stone paths and a reflecting pool.
    const path = box(world, [1.35, 0.045, 6.7], [-2.7, 0.205, 0.1], concrete, false);
    path.rotation.y = -0.12;
    const crossPath = box(world, [5.1, 0.05, 0.62], [1.0, 0.21, 1.85], concrete, false);
    crossPath.rotation.y = -0.08;
    box(world, [2.65, 0.09, 1.25], [3.15, 0.23, -2.05], water, false);
    box(world, [2.82, 0.055, 1.42], [3.15, 0.19, -2.05], mat(0xd8dfc9), false);

    function tower(x: number, z: number, width: number, height: number, depth: number, floors: number, tone: number) {
      const building = new THREE.Group();
      building.position.set(x, 0.22, z);
      world.add(building);
      const bodyMat = mat(tone, 0.42, 0.22);
      box(building, [width, height, depth], [0, height / 2, 0], bodyMat);
      box(building, [width + 0.16, 0.12, depth + 0.16], [0, height + 0.05, 0], mat(0xd5ddcb, 0.34, 0.24));
      // Recessed glass bays on the two visible elevations.
      const floorH = height / floors;
      for (let f = 0; f < floors; f++) {
        const y = 0.28 + f * floorH + floorH * 0.23;
        for (let col = 0; col < 3; col++) {
          const wx = -width * 0.34 + col * width * 0.34;
          box(building, [width * 0.2, floorH * 0.52, 0.025], [wx, y, depth / 2 + 0.016], f % 3 === 0 ? glassLit : darkGlass, false);
        }
        for (let col = 0; col < 2; col++) {
          const wz = -depth * 0.27 + col * depth * 0.54;
          box(building, [0.025, floorH * 0.52, depth * 0.34], [width / 2 + 0.016, y, wz], darkGlass, false);
        }
        box(building, [width * 1.015, 0.035, depth * 1.015], [0, 0.28 + f * floorH, 0], mat(0xe0e5d7, 0.48, 0.12), false);
      }
      box(building, [width * 0.2, 0.18, depth * 0.22], [0, height + 0.19, 0], mat(0x9eb18d), false);
      return building;
    }

    tower(-2.05, -1.65, 2.05, 5.7, 1.75, 8, 0xd1d9cb);
    tower(0.35, -2.2, 1.55, 4.25, 1.5, 6, 0xb9cbb6);

    // A sculptural modern villa with a deep overhang and floor-to-ceiling glazing.
    const villa = new THREE.Group();
    villa.position.set(2.5, 0.22, 0.35);
    world.add(villa);
    box(villa, [3.05, 1.42, 2.25], [0, 0.78, 0], warm);
    box(villa, [3.35, 0.16, 2.55], [0, 1.55, 0], mat(0xf0eadb, 0.36, 0.12));
    box(villa, [2.65, 1.0, 0.045], [0, 0.83, 1.14], glass);
    box(villa, [0.12, 1.05, 0.08], [-0.88, 0.83, 1.19], mat(0xe8e3d3), false);
    box(villa, [0.12, 1.05, 0.08], [0.88, 0.83, 1.19], mat(0xe8e3d3), false);
    box(villa, [0.08, 1.05, 0.08], [0, 0.83, 1.19], mat(0xe8e3d3), false);
    box(villa, [1.8, 0.06, 0.65], [0.25, 0.3, 1.55], mat(0xd8d7c6), false);
    box(villa, [0.95, 0.75, 0.05], [-0.9, 0.68, -1.15], darkGlass, false);
    // Flat roof pergola.
    for (let i = 0; i < 5; i++) box(villa, [0.045, 0.06, 1.1], [-1.0 + i * 0.5, 1.68, -0.25], mat(0x526d55), false);

    // Trees and sculpted planting.
    function tree(x: number, z: number, scale = 1) {
      const group = new THREE.Group();
      group.position.set(x, 0.22, z);
      group.scale.setScalar(scale);
      world.add(group);
      const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.09, 0.65, 8), mat(0x765d43));
      trunk.position.y = 0.35; trunk.castShadow = true; group.add(trunk);
      const crown = new THREE.Mesh(new THREE.IcosahedronGeometry(0.43, 1), mat(0x9ebd78));
      crown.position.y = 0.86; crown.castShadow = true; group.add(crown);
      const crown2 = new THREE.Mesh(new THREE.IcosahedronGeometry(0.29, 1), mat(0x789d68));
      crown2.position.set(0.2, 1.08, 0.03); crown2.castShadow = true; group.add(crown2);
    }
    [[-4.9,-2.8,1.05],[-4.7,0.2,.82],[-4.5,2.65,1.1],[4.8,1.9,.95],[4.8,-.25,.78],[.2,3.05,.72],[-1.2,3.1,.68]].forEach(([x,z,s])=>tree(x,z,s));
    for (let i = 0; i < 8; i++) {
      const shrub = new THREE.Mesh(new THREE.SphereGeometry(0.22, 10, 8), mat(i % 2 ? 0x87a86c : 0xb3c98b));
      shrub.position.set(-3.7 + i * 0.48, 0.37, 2.8 + Math.sin(i * 0.8) * 0.16);
      shrub.scale.set(1.25, 0.72, 0.9);
      shrub.castShadow = true;
      world.add(shrub);
    }

    // Architectural plinth rings and tiny luminous wayfinding nodes.
    const ringMat = new THREE.MeshBasicMaterial({ color: 0xc7e99a, transparent: true, opacity: 0.38 });
    const ring = new THREE.Mesh(new THREE.TorusGeometry(5.8, 0.012, 8, 120), ringMat);
    ring.rotation.x = Math.PI / 2;
    ring.position.y = -0.03;
    world.add(ring);
    const nodes: THREE.Mesh[] = [];
    [[-4.7,1.1,1.6],[3.9,1.1,-3.0],[4.7,1.1,2.7],[-1.4,1.1,3.2]].forEach(([x,y,z]) => {
      const node = new THREE.Mesh(new THREE.SphereGeometry(0.075, 16, 12), new THREE.MeshBasicMaterial({ color: 0xd6f4a8 }));
      node.position.set(x,y,z);
      world.add(node);
      nodes.push(node);
    });

    const target = new THREE.Vector2(0, 0);
    const current = new THREE.Vector2(0, 0);
    let dragging = false;
    let lastX = 0;
    let lastY = 0;
    let lastInteraction = 0;
    const onDown = (event: PointerEvent) => {
      dragging = true; lastX = event.clientX; lastY = event.clientY; lastInteraction = performance.now();
      renderer.domElement.setPointerCapture?.(event.pointerId);
      renderer.domElement.style.cursor = "grabbing";
    };
    const onMove = (event: PointerEvent) => {
      if (!dragging) return;
      target.x += (event.clientX - lastX) * 0.006;
      target.y = THREE.MathUtils.clamp(target.y + (event.clientY - lastY) * 0.004, -0.22, 0.28);
      lastX = event.clientX; lastY = event.clientY; lastInteraction = performance.now();
    };
    const onUp = () => { dragging = false; renderer.domElement.style.cursor = "grab"; };
    renderer.domElement.style.cursor = "grab";
    renderer.domElement.addEventListener("pointerdown", onDown);
    renderer.domElement.addEventListener("pointermove", onMove);
    renderer.domElement.addEventListener("pointerup", onUp);
    renderer.domElement.addEventListener("pointercancel", onUp);
    renderer.domElement.addEventListener("pointerleave", onUp);

    const resize = () => {
      const width = Math.max(1, host.clientWidth);
      const height = Math.max(1, host.clientHeight);
      renderer.setSize(width, height, false);
      camera.aspect = width / height;
      camera.updateProjectionMatrix();
    };
    const observer = new ResizeObserver(resize);
    observer.observe(host);
    resize();

    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const clock = new THREE.Clock();
    let frame = 0;
    const animate = () => {
      frame = requestAnimationFrame(animate);
      const elapsed = clock.getElapsedTime();
      if (!dragging) {
        if (performance.now() - lastInteraction > 1800) target.x += reduced ? 0 : 0.00055;
        target.y += (0.015 - target.y) * 0.006;
      }
      current.lerp(target, 0.055);
      world.rotation.y = current.x;
      world.rotation.x = current.y;
      world.position.y = Math.sin(elapsed * 0.55) * 0.045;
      ring.rotation.z = elapsed * 0.045;
      nodes.forEach((node, index) => {
        const pulse = 1 + Math.sin(elapsed * 2.1 + index * 1.7) * 0.18;
        node.scale.setScalar(pulse);
      });
      renderer.render(scene, camera);
    };
    animate();

    return () => {
      cancelAnimationFrame(frame);
      observer.disconnect();
      renderer.domElement.removeEventListener("pointerdown", onDown);
      renderer.domElement.removeEventListener("pointermove", onMove);
      renderer.domElement.removeEventListener("pointerup", onUp);
      renderer.domElement.removeEventListener("pointercancel", onUp);
      renderer.domElement.removeEventListener("pointerleave", onUp);
      scene.traverse((object) => {
        if (object instanceof THREE.Mesh) {
          object.geometry.dispose();
          const materials = Array.isArray(object.material) ? object.material : [object.material];
          materials.forEach((material) => material.dispose());
        }
      });
      renderer.dispose();
      renderer.domElement.remove();
    };
  }, []);

  return <div ref={hostRef} className="real-estate-scene" role="img" aria-label="مدل سه‌بعدی تعاملی معماری املاک" />;
}
