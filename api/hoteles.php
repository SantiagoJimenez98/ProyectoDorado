<?php
// =====================================================================
//  api/hoteles.php   ->   lista de todos los hoteles
// =====================================================================
require __DIR__ . "/conexion.php";

$hoteles = consultar($conexion, "SELECT * FROM hoteles ORDER BY id_hotel");
$ids = array_column($hoteles, "id_hotel");

$fotos = hijos($conexion,
    "SELECT id_hotel, archivo FROM hotel_fotos WHERE id_hotel IN ({IDS}) ORDER BY id_hotel, orden, id_hotel_fotos",
    $ids, "id_hotel");

$telefonos = hijos($conexion,
    "SELECT id_hotel, numero FROM hotel_telefonos WHERE id_hotel IN ({IDS}) ORDER BY id_hotel, id_hotel_telefonos",
    $ids, "id_hotel");

$resultado = [];
foreach ($hoteles as $h) {
    $id = $h["id_hotel"];
    $resultado[] = [
        "id"          => $h["slug"],
        "nombre"      => $h["nombre"],
        "carpeta"     => $h["carpeta"],
        "fotos"       => array_column($fotos[$id] ?? [], "archivo"),
        "descripcion" => $h["descripcion"],
        "direccion"   => $h["direccion"],
        "mapaQuery"   => $h["mapa_query"],
        "telefonos"   => array_column($telefonos[$id] ?? [], "numero"),
    ];
}

responder($resultado);
