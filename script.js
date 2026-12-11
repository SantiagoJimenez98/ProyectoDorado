// =====================================================================
//  script.js - comportamiento que comparten todas las páginas.
//  Hoy solo tiene el carrusel de fotos. Cualquier cosa interactiva que
//  se use en varias páginas (menú desplegable, etc.) va aquí.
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
}

// Activa los carruseles que ya vienen escritos en el HTML (index y sitios)
iniciarCarruseles();
