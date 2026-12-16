"use client";

import { useEffect, useRef } from "react";
import { ArrowUpLeft, Building2, MapPin, Search, Sparkles } from "lucide-react";
import * as THREE from "three";

export default function RealEstateScene() {
  const hostRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;

    const scene = new THREE.Scene();
    scene.fog = new THREE.FogExp2(0x0b2119, 0.035);
    const camera = new THREE.PerspectiveCamera(36, 1, 0.1, 100);
    camera.position.set(10, 9, 13);
    camera.lookAt(0, 1.2, 0);

    const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, powerPreference: "high-performance" });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.6));
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.28;
    renderer.setClearColor(0x0b2119, 0);
    renderer.domElement.className = "real-estate-canvas";
    renderer.domElement.setAttribute("aria-label", "موشن گرافیک سه‌بعدی شهر هوشمند واحد‌یاب");
    host.appendChild(renderer.domElement);

    scene.add(new THREE.HemisphereLight(0xc9f4d5, 0x10251b, 2.2));
    const key = new THREE.DirectionalLight(0xfff0d2, 3.8);
    key.position.set(-7, 13, 9);
    scene.add(key);
    const rim = new THREE.DirectionalLight(0x80e8a4, 3.2);
    rim.position.set(8, 8, -8);
    scene.add(rim);
    const glow = new THREE.PointLight(0x9be85b, 24, 22);
    glow.position.set(0, 5, 0);
    scene.add(glow);

    const world = new THREE.Group();
    scene.add(world);
    const material = (color: number, roughness = 0.5, metalness = 0.2, emissive = 0) =>
      new THREE.MeshStandardMaterial({ color, roughness, metalness, emissive, emissiveIntensity: emissive ? 0.65 : 0 });
    const groundMat = material(0x173d2b, 0.92, 0.02);
    const towerMats = [material(0x789b80, 0.32, 0.38), material(0xc4d8c2, 0.38, 0.24), material(0x3e7660, 0.26, 0.45), material(0x9eb7a0, 0.4, 0.2)];
    const glass = new THREE.MeshPhysicalMaterial({ color: 0x173f36, roughness: 0.16, metalness: 0.48, clearcoat: 1, emissive: 0x163f2d, emissiveIntensity: 0.28 });
    const neon = new THREE.MeshBasicMaterial({ color: 0xb9f66b });
    const softNeon = new THREE.MeshBasicMaterial({ color: 0x65d99a, transparent: true, opacity: 0.72 });

    const floor = new THREE.Mesh(new THREE.CylinderGeometry(8.7, 8.7, 0.28, 96), groundMat);
    floor.position.y = -0.22;
    floor.receiveShadow = true;
    world.add(floor);

    const grid = new THREE.GridHelper(17, 34, 0x68b77b, 0x32694c);
    grid.position.y = -0.065;
    (grid.material as THREE.Material).transparent = true;
    (grid.material as THREE.Material).opacity = 0.24;
    world.add(grid);

    const roadMat = new THREE.MeshBasicMaterial({ color: 0x7ce5a2, transparent: true, opacity: 0.34 });
    const roads: THREE.Mesh[] = [];
    const makeRoad = (points: THREE.Vector3[]) => {
      const curve = new THREE.CatmullRomCurve3(points);
      const mesh = new THREE.Mesh(new THREE.TubeGeometry(curve, 90, 0.025, 6, false), roadMat);
      mesh.position.y = 0.02;
      world.add(mesh);
      roads.push(mesh);
      return curve;
    };
    makeRoad([new THREE.Vector3(-7,0,-2.8),new THREE.Vector3(-4,0,-2.2),new THREE.Vector3(-1,0,-1.1),new THREE.Vector3(2,0,-1.4),new THREE.Vector3(6,0,-3)]);
    makeRoad([new THREE.Vector3(-5,0,4),new THREE.Vector3(-2,0,2.4),new THREE.Vector3(1,0,1.8),new THREE.Vector3(4,0,2.8),new THREE.Vector3(7,0,4)]);
    makeRoad([new THREE.Vector3(-3,0,-6),new THREE.Vector3(-2,0,-3),new THREE.Vector3(0,0,0),new THREE.Vector3(2,0,3),new THREE.Vector3(3,0,6)]);

    const buildings: THREE.Group[] = [];
    const addBuilding = (x: number, z: number, w: number, d: number, h: number, idx: number) => {
      const group = new THREE.Group();
      group.position.set(x, 0, z);
      const body = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), towerMats[idx % towerMats.length]);
      body.position.y = h / 2;
      group.add(body);
      const cap = new THREE.Mesh(new THREE.BoxGeometry(w + 0.12, 0.12, d + 0.12), material(0xd8e8d0, 0.28, 0.34));
      cap.position.y = h + 0.04;
      group.add(cap);
      const floors = Math.max(3, Math.floor(h / 0.48));
      for (let f = 0; f < floors; f++) {
        const y = 0.28 + f * (h / floors);
        for (let c = 0; c < 2; c++) {
          const pane = new THREE.Mesh(new THREE.BoxGeometry(w * 0.29, 0.19, 0.025), glass);
          pane.position.set((c - 0.5) * w * 0.48, y, d / 2 + 0.018);
          group.add(pane);
        }
      }
      world.add(group);
      buildings.push(group);
    };
    addBuilding(-4.4,-2.5,1.35,1.2,3.8,0);
    addBuilding(-2.2,-3.8,1.15,1.1,2.6,1);
    addBuilding(0.2,-3.1,1.55,1.3,4.7,2);
    addBuilding(3.1,-3.6,1.2,1.05,3.1,3);
    addBuilding(4.6,-0.4,1.5,1.25,4.2,0);
    addBuilding(2.5,2.3,1.4,1.2,2.7,1);
    addBuilding(-0.2,3.4,1.65,1.35,3.5,2);
    addBuilding(-3.4,2.8,1.35,1.1,2.4,3);
    addBuilding(0.1,0.2,1.05,1.05,1.8,1);

    const pins: THREE.Group[] = [];
    const pinPositions = [[-3.1,0.1,-1.5],[1.8,0.1,-2.1],[3.6,0.1,1.5],[-1.1,0.1,2.4]];
    pinPositions.forEach(([x,y,z],i) => {
      const pin = new THREE.Group();
      pin.position.set(x,y,z);
      const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.035,0.06,0.5,12), neon);
      stem.position.y = 0.42;
      pin.add(stem);
      const orb = new THREE.Mesh(new THREE.SphereGeometry(0.19,24,24), neon);
      orb.position.y = 0.72;
      pin.add(orb);
      const ring = new THREE.Mesh(new THREE.TorusGeometry(0.32,0.018,8,48), softNeon);
      ring.rotation.x = Math.PI / 2;
      ring.position.y = 0.06;
      pin.add(ring);
      world.add(pin);
      pins.push(pin);
    });

    const orbit = new THREE.Mesh(new THREE.TorusGeometry(6.6,0.012,8,160), new THREE.MeshBasicMaterial({color:0x9be85b,transparent:true,opacity:0.36}));
    orbit.rotation.x = Math.PI / 2.7;
    orbit.position.y = 1.3;
    world.add(orbit);

    const particlesGeo = new THREE.BufferGeometry();
    const particleCount = 180;
    const positions = new Float32Array(particleCount * 3);
    for (let i=0;i<particleCount;i++) {
      const a=Math.random()*Math.PI*2, r=3+Math.random()*6;
      positions[i*3]=Math.cos(a)*r;
      positions[i*3+1]=Math.random()*5;
      positions[i*3+2]=Math.sin(a)*r;
    }
    particlesGeo.setAttribute("position",new THREE.BufferAttribute(positions,3));
    const particles = new THREE.Points(particlesGeo,new THREE.PointsMaterial({color:0xc9f58c,size:0.035,transparent:true,opacity:0.7}));
    world.add(particles);

    let dragging=false, lastX=0, lastY=0, rotate=0;
    const down=(e:PointerEvent)=>{dragging=true;lastX=e.clientX;lastY=e.clientY;renderer.domElement.setPointerCapture(e.pointerId);renderer.domElement.style.cursor="grabbing";};
    const move=(e:PointerEvent)=>{if(!dragging)return;rotate+=(e.clientX-lastX)*0.006;world.rotation.y=rotate;world.rotation.x=Math.max(-0.12,Math.min(0.12,world.rotation.x+(e.clientY-lastY)*0.001));lastX=e.clientX;lastY=e.clientY;};
    const up=()=>{dragging=false;renderer.domElement.style.cursor="grab";};
    renderer.domElement.addEventListener("pointerdown",down);
    renderer.domElement.addEventListener("pointermove",move);
    renderer.domElement.addEventListener("pointerup",up);
    renderer.domElement.addEventListener("pointercancel",up);

    const resize=()=>{const w=Math.max(1,host.clientWidth),h=Math.max(1,host.clientHeight);renderer.setSize(w,h,false);camera.aspect=w/h;camera.updateProjectionMatrix();};
    const observer=new ResizeObserver(resize);observer.observe(host);resize();
    const reduced=window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const clock=new THREE.Clock();
    let frame=0;
    const animate=()=>{
      frame=requestAnimationFrame(animate);
      const t=clock.getElapsedTime();
      if(!dragging&&!reduced) world.rotation.y=rotate+Math.sin(t*0.16)*0.09;
      if(!reduced){
        buildings.forEach((b,i)=>{b.position.y=Math.sin(t*0.8+i*0.7)*0.035;});
        pins.forEach((p,i)=>{p.position.y=0.1+Math.sin(t*2+i*1.5)*0.09;p.children[1].scale.setScalar(1+Math.sin(t*2.5+i)*0.12);});
        particles.rotation.y=t*0.018;
        orbit.rotation.z=t*0.08;
        glow.intensity=20+Math.sin(t*1.6)*5;
      }
      renderer.render(scene,camera);
    };
    animate();
    return ()=>{
      cancelAnimationFrame(frame);observer.disconnect();
      renderer.domElement.removeEventListener("pointerdown",down);
      renderer.domElement.removeEventListener("pointermove",move);
      renderer.domElement.removeEventListener("pointerup",up);
      renderer.domElement.removeEventListener("pointercancel",up);
      scene.traverse(o=>{if(o instanceof THREE.Mesh||o instanceof THREE.Points){o.geometry.dispose();const m=o.material;if(Array.isArray(m))m.forEach(v=>v.dispose());else m.dispose();}});
      renderer.dispose();renderer.domElement.remove();
    };
  }, []);

  return (
    <div className="real-estate-scene" ref={hostRef}>
      <div className="promo-scene-vignette" />
      <div className="promo-scene-top"><span className="promo-live"><i/> جست‌وجوی هوشمند ملک</span><span className="promo-scene-mark"><Sparkles size={13}/> VAHEDYAB</span></div>
      <div className="promo-float-card promo-card-main">
        <span className="promo-card-icon"><Building2 size={16}/></span>
        <span><b>خانه بعدی‌ات نزدیکه</b><small>از میان فرصت‌های بازار انتخاب کن</small></span>
        <ArrowUpLeft size={16}/>
      </div>
      <div className="promo-float-card promo-card-pin"><MapPin size={15}/><span><b>موقعیت‌یابی دقیق</b><small>از شهر تا محله</small></span></div>
      <div className="promo-scene-bottom"><span><Search size={13}/> کشف فرصت‌های تازه</span><span className="promo-bottom-line"/></div>
    </div>
  );
}
