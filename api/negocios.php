<?php
// =====================================================================
//  api/negocios.php   ->   lista de todos los negocios de comercio y servicios
// =====================================================================
require __DIR__ . "/conexion.php";

$negocios = consultar($conexion,
    "SELECT n.*, c.nombre AS categoria
       FROM negocios n
       JOIN categorias_negocio c ON c.id_categoria = n.id_categoria
      ORDER BY c.id_categoria, n.id_negocio");
$ids = array_column($negocios, "id_negocio");

$fotos = hijos($conexion,
    "SELECT id_negocio, archivo FROM negocio_fotos WHERE id_negocio IN ({IDS}) ORDER BY id_negocio, orden, id_negocio_fotos",
    $ids, "id_negocio");

$telefonos = hijos($conexion,
    "SELECT id_negocio, numero FROM negocio_telefonos WHERE id_negocio IN ({IDS}) ORDER BY id_negocio, id_negocio_telefonos",
    $ids, "id_negocio");

$resultado = [];
foreach ($negocios as $n) {
    $id = $n["id_negocio"];
    $resultado[] = [
        "id"          => $n["slug"],
        "nombre"      => $n["nombre"],
        "categoria"   => $n["categoria"],
        "carpeta"     => $n["carpeta"],
        "descripcion" => $n["descripcion"],
        "direccion"   => $n["direccion"],
        "fotos"       => array_column($fotos[$id] ?? [], "archivo"),
        "telefonos"   => array_column($telefonos[$id] ?? [], "numero"),
    ];
}

responder($resultado);
