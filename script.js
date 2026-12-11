// =====================================================================
//  script.js - comportamiento que comparten todas las páginas.
//
//  Tiene dos partes:
//    1. CARRUSEL DE FOTOS: los botones ❮ ❯ que mueven las fotos.
//    2. VISOR DE FOTOS: al tocar una foto se abre en grande, se puede
//       ampliar con dos dedos (o la rueda del mouse) y pasar a la siguiente.
//
//  Cualquier cosa interactiva que se use en varias páginas va aquí.
// =====================================================================


// =====================================================================
//  1. CARRUSEL DE FOTOS
// =====================================================================

// Activa los botones ❮ ❯ de todos los carruseles (class="carrusel") que
// haya en la página. Se puede llamar varias veces: los carruseles que ya
// estaban activos se saltan. Por eso las páginas que crean carruseles con
// JavaScript (hoteles.html y sitio.html) la vuelven a llamar al final.
function iniciarCarruseles() {
  document.querySelectorAll(".carrusel").forEach((carrusel) => {
    if (carrusel.dataset.listo) return;   // ya estaba activo

    const pista = carrusel.querySelector(".carrusel-pista");
    const botonAnterior = carrusel.querySelector(".carrusel-anterior");
    const botonSiguiente = carrusel.querySelector(".carrusel-siguiente");
    if (!pista || !botonAnterior || !botonSiguiente) return;

    carrusel.dataset.listo = "si";

    // Mueve la pista una foto (ancho de la foto + espacio entre fotos).
    // direccion: -1 = hacia atrás, 1 = hacia adelante.
    // La animación suave la pone el CSS (scroll-behavior), que además la
    // quita si la persona desactivó las animaciones en su dispositivo.
    function desplazar(direccion) {
      const primeraFoto = pista.firstElementChild;
      const ancho = primeraFoto ? primeraFoto.getBoundingClientRect().width : 300;
      const espacio = parseInt(getComputedStyle(pista).gap) || 0;
      pista.scrollBy({ left: direccion * (ancho + espacio) });
    }

    botonAnterior.addEventListener("click", () => desplazar(-1));
    botonSiguiente.addEventListener("click", () => desplazar(1));
  });

  // Las fotos de los carruseles nuevos también se pueden ampliar
  prepararFotos();
}


// =====================================================================
//  2. VISOR DE FOTOS
//
//  Cómo se usa:
//    - Tocar (o hacer clic en) una foto la abre en pantalla completa.
//    - Pellizcar con dos dedos, la rueda del mouse o doble toque: ampliar.
//    - Con la foto ampliada, arrastrar con un dedo mueve la foto.
//    - Deslizar a los lados, los botones ❮ ❯ o las flechas del teclado:
//      foto anterior o siguiente (solo dentro del mismo carrusel).
//    - La ✕, la tecla Esc, tocar el fondo oscuro o el botón "atrás"
//      del celular: cerrar.
//
//  Qué fotos se pueden ampliar: las que cumplen FOTOS_AMPLIABLES.
//  Para sumar otras fotos basta con agregar su selector a esa lista.
//  El HTML del visor lo crea este mismo código: las páginas no lo traen.
// =====================================================================

const FOTOS_AMPLIABLES = [
  ".carrusel-pista img",   // postales, fotos de sitios y de hoteles
  ".negocio-imagen img",   // foto de cada negocio (comercio)
  ".tarjeta-lugar > img",  // "Lugares que debes conocer" (sitios)
  ".mapa img",             // mapa de El Dorado (inicio)
].join(", ");

const ZOOM_MAXIMO = 4;       // cuántas veces se puede ampliar la foto
const ZOOM_DOBLE_TOQUE = 2.5; // a cuánto amplía el doble toque o doble clic

// Marca las fotos ampliables: les pone el cursor de lupa (por CSS) y las
// deja usar con el teclado (Tab para llegar, Enter para abrir).
// Se puede llamar varias veces; las páginas que crean fotos con JavaScript
// la llaman después de crearlas (comercio.html) o lo hace iniciarCarruseles().
function prepararFotos() {
  document.querySelectorAll(FOTOS_AMPLIABLES).forEach((foto) => {
    if (foto.dataset.ampliable) return;   // ya estaba lista
    foto.dataset.ampliable = "si";
    foto.tabIndex = 0;
    foto.setAttribute("role", "button");
    foto.setAttribute("aria-label", "Ampliar foto: " + (foto.alt || "sin descripción"));
  });
}

// Todo el visor va dentro de estas llaves para que sus variables no se
// mezclen con las de las páginas.
{
  // ---------- 2.1 Crear el visor (una sola vez por página) ----------
  const visor = document.createElement("dialog");
  visor.className = "visor";
  visor.setAttribute("aria-label", "Visor de fotos");
  visor.innerHTML = `
    <div class="visor-marco">
      <img class="visor-foto" alt="">
    </div>
    <button type="button" class="visor-boton visor-cerrar" aria-label="Cerrar">✕</button>
    <button type="button" class="visor-boton visor-anterior" aria-label="Foto anterior">❮</button>
    <button type="button" class="visor-boton visor-siguiente" aria-label="Foto siguiente">❯</button>
    <p class="visor-contador" aria-live="polite"></p>`;
  document.body.append(visor);

  const marco     = visor.querySelector(".visor-marco");
  const fotoGrande = visor.querySelector(".visor-foto");
  const contador  = visor.querySelector(".visor-contador");
  const botonAnterior  = visor.querySelector(".visor-anterior");
  const botonSiguiente = visor.querySelector(".visor-siguiente");

  // ---------- 2.2 Estado del visor ----------
  let galeria = [];      // fotos que se pueden recorrer (las del mismo carrusel)
  let indice = 0;        // posición de la foto que se está viendo
  let fotoOrigen = null; // foto que se tocó (al cerrar, el foco vuelve a ella)
  let zoom = 1;          // 1 = tamaño normal
  let moverX = 0;        // cuánto se ha movido la foto ampliada (en píxeles)
  let moverY = 0;

  // ---------- 2.3 Abrir, cambiar de foto y cerrar ----------

  function abrirVisor(foto) {
    // Si la foto está en un carrusel, se recorren todas las de ese carrusel
    const carrusel = foto.closest(".carrusel");
    galeria = carrusel ? [...carrusel.querySelectorAll(".carrusel-pista img")] : [foto];
    indice = galeria.indexOf(foto);
    fotoOrigen = foto;

    mostrarFoto();
    visor.showModal();

    // Se agrega un paso al historial para que el botón "atrás" del
    // celular cierre el visor en vez de salir de la página.
    // (Si el navegador no lo permite, el visor se cierra igual con ✕ o Esc.)
    try { history.pushState({ visorAbierto: true }, ""); } catch (error) { /* sin historial */ }
  }

  function mostrarFoto() {
    const foto = galeria[indice];
    fotoGrande.src = foto.currentSrc || foto.src;
    fotoGrande.alt = foto.alt;
    reiniciarZoom();

    // El contador y las flechas solo aparecen si hay más de una foto
    const varias = galeria.length > 1;
    contador.textContent = varias ? `${indice + 1} / ${galeria.length}` : "";
    botonAnterior.hidden = !varias;
    botonSiguiente.hidden = !varias;
  }

  // direccion: -1 = anterior, 1 = siguiente. Al llegar al final vuelve a empezar.
  function cambiarFoto(direccion) {
    if (galeria.length < 2) return;
    indice = (indice + direccion + galeria.length) % galeria.length;
    mostrarFoto();
  }

  // Todas las formas de cerrar pasan por aquí. Si se abrió con un paso
  // en el historial, se cierra yendo "atrás" (así el historial queda limpio);
  // el evento "popstate" de más abajo es el que cierra de verdad.
  function cerrarVisor() {
    if (history.state && history.state.visorAbierto) history.back();
    else terminarCierre();
  }

  function terminarCierre() {
    if (!visor.open) return;
    visor.close();
    fotoGrande.removeAttribute("src");
    if (fotoOrigen) fotoOrigen.focus({ preventScroll: true });
  }

  // ---------- 2.4 Zoom y movimiento de la foto ampliada ----------

  // Aplica el zoom y el movimiento a la foto. La foto no se puede arrastrar
  // más allá de sus bordes: siempre queda cubriendo el centro de la pantalla.
  function aplicarZoom() {
    const limiteX = (fotoGrande.offsetWidth  * (zoom - 1)) / 2;
    const limiteY = (fotoGrande.offsetHeight * (zoom - 1)) / 2;
    moverX = Math.max(-limiteX, Math.min(limiteX, moverX));
    moverY = Math.max(-limiteY, Math.min(limiteY, moverY));
    fotoGrande.style.transform = `translate(${moverX}px, ${moverY}px) scale(${zoom})`;
    visor.classList.toggle("visor-ampliado", zoom > 1);
  }

  function reiniciarZoom() {
    zoom = 1;
    moverX = 0;
    moverY = 0;
    aplicarZoom();
  }

  // Cambia el zoom sin pasarse de los límites (entre 1 y ZOOM_MAXIMO)
  function ponerZoom(nuevoZoom) {
    zoom = Math.max(1, Math.min(ZOOM_MAXIMO, nuevoZoom));
    if (zoom === 1) { moverX = 0; moverY = 0; }
    aplicarZoom();
  }

  // ---------- 2.5 Gestos con dedos y mouse (Pointer Events) ----------
  // "Pointer" es cualquier dedo, mouse o lápiz. Se guarda dónde está cada
  // uno para saber si es un arrastre (1 dedo) o un pellizco (2 dedos).

  const punteros = new Map();   // id del dedo -> { x, y }
  let inicio = null;            // cómo estaba todo cuando empezó el gesto
  let ultimoToque = 0;          // hora del último toque (para el doble toque)

  // Distancia entre los dos primeros dedos
  function distanciaDedos() {
    const [a, b] = [...punteros.values()];
    return Math.hypot(a.x - b.x, a.y - b.y);
  }

  marco.addEventListener("pointerdown", (e) => {
    marco.setPointerCapture(e.pointerId);
    punteros.set(e.pointerId, { x: e.clientX, y: e.clientY });
    inicio = {
      x: e.clientX, y: e.clientY,
      moverX, moverY, zoom,
      distancia: punteros.size === 2 ? distanciaDedos() : 0,
      seMovio: false,
    };
    visor.classList.add("visor-gesto");   // sin animación mientras se mueve
  });

  marco.addEventListener("pointermove", (e) => {
    if (!punteros.has(e.pointerId)) return;
    punteros.set(e.pointerId, { x: e.clientX, y: e.clientY });

    const dx = e.clientX - inicio.x;
    const dy = e.clientY - inicio.y;
    if (Math.abs(dx) > 8 || Math.abs(dy) > 8) inicio.seMovio = true;

    if (punteros.size === 2 && inicio.distancia) {
      // Pellizco: el zoom cambia según cuánto se abren o cierran los dedos
      ponerZoom(inicio.zoom * (distanciaDedos() / inicio.distancia));
    } else if (punteros.size === 1 && zoom > 1) {
      // Un dedo con la foto ampliada: mover la foto
      moverX = inicio.moverX + dx;
      moverY = inicio.moverY + dy;
      aplicarZoom();
    } else if (punteros.size === 1) {
      // Un dedo sin zoom: la foto sigue al dedo para insinuar el cambio
      fotoGrande.style.transform = `translateX(${dx}px)`;
    }
  });

  function soltarPuntero(e) {
    if (!punteros.has(e.pointerId)) return;
    const eraUnSoloDedo = punteros.size === 1;
    punteros.delete(e.pointerId);
    visor.classList.remove("visor-gesto");

    // Quedó un dedo después de pellizcar: empezar de nuevo desde ahí
    if (punteros.size === 1) {
      const [restante] = punteros.values();
      inicio = { ...inicio, x: restante.x, y: restante.y, moverX, moverY, zoom, distancia: 0 };
      return;
    }
    if (!eraUnSoloDedo || punteros.size > 0) return;

    const dx = e.clientX - inicio.x;

    if (zoom === 1 && Math.abs(dx) > 60) {
      cambiarFoto(dx < 0 ? 1 : -1);     // deslizó a un lado: otra foto
    } else if (!inicio.seMovio) {
      // Fue un toque (sin arrastrar). Dos toques seguidos = doble toque.
      const ahora = Date.now();
      if (ahora - ultimoToque < 300) {
        ultimoToque = 0;
        ponerZoom(zoom > 1 ? 1 : ZOOM_DOBLE_TOQUE);
      } else {
        ultimoToque = ahora;
        // Un toque en el fondo oscuro (fuera de la foto) cierra el visor
        if (e.target === marco && zoom === 1) cerrarVisor();
      }
    } else {
      aplicarZoom();   // devuelve la foto a su sitio si no alcanzó a cambiar
    }
  }
  marco.addEventListener("pointerup", soltarPuntero);
  marco.addEventListener("pointercancel", soltarPuntero);

  // Rueda del mouse (computador): ampliar o reducir
  marco.addEventListener("wheel", (e) => {
    e.preventDefault();
    ponerZoom(zoom * (e.deltaY < 0 ? 1.2 : 1 / 1.2));
  }, { passive: false });

  // ---------- 2.6 Botones y teclado ----------

  visor.querySelector(".visor-cerrar").addEventListener("click", cerrarVisor);
  botonAnterior.addEventListener("click", () => cambiarFoto(-1));
  botonSiguiente.addEventListener("click", () => cambiarFoto(1));

  visor.addEventListener("keydown", (e) => {
    if (e.key === "ArrowLeft")  cambiarFoto(-1);
    if (e.key === "ArrowRight") cambiarFoto(1);
  });

  // Esc: el navegador quiere cerrar el <dialog> solo; lo cerramos nosotros
  // para que también se limpie el historial.
  visor.addEventListener("cancel", (e) => {
    e.preventDefault();
    cerrarVisor();
  });

  // Botón "atrás" del celular o del navegador
  window.addEventListener("popstate", terminarCierre);

  // ---------- 2.7 Abrir el visor al tocar una foto ----------
  // Se escucha en todo el documento, así también funciona con las fotos
  // que las páginas crean después con JavaScript.

  document.addEventListener("click", (e) => {
    const foto = e.target.closest("[data-ampliable]");
    if (foto) abrirVisor(foto);
  });

  document.addEventListener("keydown", (e) => {
    const foto = e.target.closest && e.target.closest("[data-ampliable]");
    if (foto && (e.key === "Enter" || e.key === " ")) {
      e.preventDefault();
      abrirVisor(foto);
    }
  });
}


// =====================================================================
//  ARRANQUE: activa lo que ya viene escrito en el HTML (index y sitios).
//  Las fotos y carruseles que se crean después con JavaScript se activan
//  desde cada página.
// =====================================================================
iniciarCarruseles();
