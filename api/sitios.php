<?php
// =====================================================================
//  api/sitios.php
//    sitios.php              ->  lista de TODOS los sitios
//    sitios.php?id=pipolin   ->  solo ese sitio  (el "id" es el slug)
//
//  Devuelve JSON con los nombres de campo que usan sitios.html y
//  sitio.html.
// =====================================================================
require __DIR__ . "/conexion.php";

$slug = $_GET["id"] ?? null;
if ($slug !== null && !is_string($slug)) {
    responder(["error" => "Solicitud no válida."], 400);
}

if ($slug !== null) {
    $sitios = consultar($conexion, "SELECT * FROM sitios WHERE slug = ?", "s", [$slug]);
    if (!$sitios) {
        responder(["error" => "Sitio no encontrado."], 404);
    }
} else {
    $sitios = consultar($conexion, "SELECT * FROM sitios ORDER BY id_sitio");
}

// Fotos, teléfonos y servicios de todos esos sitios: 3 consultas en total (no una por sitio).
$ids = array_column($sitios, "id_sitio");

$fotos = hijos($conexion,
    "SELECT id_sitio, archivo FROM sitio_fotos WHERE id_sitio IN ({IDS}) ORDER BY id_sitio, orden, id_sitio_fotos",
    $ids, "id_sitio");

$telefonos = hijos($conexion,
    "SELECT id_sitio, numero FROM sitio_telefonos WHERE id_sitio IN ({IDS}) ORDER BY id_sitio, id_sitio_telefonos",
    $ids, "id_sitio");

// El ícono es el propio del servicio; si está vacío, se usa el del tipo.
$servicios = hijos($conexion,
    "SELECT ss.id_sitio, ss.titulo, ss.texto, COALESCE(NULLIF(ss.icono, ''), ts.icono) AS icono
       FROM sitio_servicios ss
       JOIN tipos_servicio ts ON ts.id_tipo_servicio = ss.id_tipo_servicio
      WHERE ss.id_sitio IN ({IDS})
      ORDER BY ss.id_sitio, ss.orden, ss.id_sitio_servicios",
    $ids, "id_sitio");

// Se arma cada sitio con los nombres de campo que esperan las páginas
$resultado = [];
foreach ($sitios as $s) {
    $id = $s["id_sitio"];
    $resultado[] = [
        "id"           => $s["slug"],
        "nombre"       => $s["nombre"],
        "nombreCorto"  => $s["nombre_corto"],
        "subtitulo"    => $s["subtitulo"],
        "carpeta"      => $s["carpeta"],
        "fotos"        => array_column($fotos[$id] ?? [], "archivo"),
        "descripcion"  => $s["descripcion"],
        "servicios"    => array_map(
            function($f) {
                return [
                    "titulo" => $f["titulo"],
                    "icono"  => $f["icono"],
                    "texto"  => $f["texto"]
                ];
            },
            $servicios[$id] ?? []
        ),
        "ubicacion"    => $s["ubicacion"],
        "mapaQuery"    => $s["mapa_query"],
        "whatsapp"     => array_column($telefonos[$id] ?? [], "numero"),
        "instagram"    => $s["instagram"],
        "facebook"     => $s["facebook"],
        "tiktok"       => $s["tiktok"],
    ];
}

responder($slug !== null ? $resultado[0] : $resultado);
