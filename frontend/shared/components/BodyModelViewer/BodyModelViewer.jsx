import { useEffect, useRef } from "react";

const SCRIPTS = [
  "/body-viz/js/three.js",
  "/body-viz/js/Orbit.js",
  "/body-viz/js/detector.js",
  "/body-viz/js/UCSCharacter.js",
];

const MODELO = "/body-viz/models/skinned/UCS/female.js";

let promesaScripts = null;

function cargarScript(src) {
  return new Promise((resolve, reject) => {
    if (document.querySelector(`script[src="${src}"]`)) {
      resolve();
      return;
    }
    const script = document.createElement("script");
    script.src = src;
    script.async = false;
    script.onload = resolve;
    script.onerror = () => reject(new Error(`No se pudo cargar ${src}`));
    document.body.appendChild(script);
  });
}

function asegurarScripts() {
  if (window.THREE) return Promise.resolve();
  if (!promesaScripts) {
    promesaScripts = SCRIPTS.reduce(
      (cadena, src) => cadena.then(() => cargarScript(src)),
      Promise.resolve()
    ).catch((error) => {
      promesaScripts = null;
      throw error;
    });
  }
  return promesaScripts;
}

export default function BodyModelViewer() {
  const containerRef = useRef(null);

  useEffect(() => {
    const container = containerRef.current;
    if (!container) return undefined;

    let activo = true;
    let frame = 0;
    let renderer = null;
    let controls = null;
    let manejadorResize = null;

    async function inicializar() {
      try {
        await asegurarScripts();
        if (!activo || !containerRef.current) return;

        const THREE = window.THREE;
        if (!THREE) throw new Error("Three.js no está disponible");

        const ancho = Math.max(container.clientWidth, 1);
        const alto = Math.max(container.clientHeight, 1);

        const escena = new THREE.Scene();
        const camara = new THREE.PerspectiveCamera(45, ancho / alto, 1, 10000);
        camara.position.set(0, 0, 3000);
        camara.lookAt(0, 0, 0);

        renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(ancho, alto);
        container.appendChild(renderer.domElement);

        escena.add(new THREE.AmbientLight(0xffffff, 1));

        if (typeof THREE.OrbitControls === "function") {
          controls = new THREE.OrbitControls(camara, renderer.domElement);
          controls.enableDamping = true;
          controls.dampingFactor = 0.08;
          controls.minDistance = 1200;
          controls.maxDistance = 6000;
          if (typeof controls.update === "function") controls.update();
        }

        const cargador = new THREE.JSONLoader();
        cargador.load(
          MODELO,
          (geometry, materials) => {
            if (!activo) return;
            const material = new THREE.MeshFaceMaterial(materials);
            const malla = new THREE.Mesh(geometry, material);
            malla.scale.set(70, 70, 70);
            malla.position.set(0, -100, 0);
            escena.add(malla);
          },
          undefined,
          (error) => console.error("Error cargando el modelo 3D:", error)
        );

        manejadorResize = () => {
          if (!activo || !renderer || !containerRef.current) return;
          const nuevoAncho = Math.max(containerRef.current.clientWidth, 1);
          const nuevoAlto = Math.max(containerRef.current.clientHeight, 1);
          camara.aspect = nuevoAncho / nuevoAlto;
          camara.updateProjectionMatrix();
          renderer.setSize(nuevoAncho, nuevoAlto);
        };
        window.addEventListener("resize", manejadorResize);

        const animar = () => {
          if (!activo) return;
          frame = window.requestAnimationFrame(animar);
          if (controls && typeof controls.update === "function") controls.update();
          renderer.render(escena, camara);
        };
        animar();
      } catch (error) {
        console.error("Error inicializando el visor 3D:", error);
      }
    }

    inicializar();

    return () => {
      activo = false;
      window.cancelAnimationFrame(frame);
      if (manejadorResize) window.removeEventListener("resize", manejadorResize);
      if (controls && typeof controls.dispose === "function") controls.dispose();
      if (renderer) {
        if (typeof renderer.dispose === "function") renderer.dispose();
        if (renderer.domElement && renderer.domElement.parentNode === container) {
          container.removeChild(renderer.domElement);
        }
      }
    };
  }, []);

  return <div ref={containerRef} style={{ width: "100%", height: "600px" }} />;
}
