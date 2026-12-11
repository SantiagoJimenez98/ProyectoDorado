<?php
// =====================================================================
//  conexion.php  -  Conexión a MySQL y funciones comunes de la API.
//  Cada archivo de api/ empieza con:  require __DIR__ . "/conexion.php";
// =====================================================================

// Los errores de PHP NO se muestran en pantalla (dañarían el JSON y no deben
// verse en público). Van al registro: en el computador salen en la terminal
// donde corre "php -S".
ini_set("display_errors", "0");
ini_set("log_errors", "1");
error_reporting(E_ALL);

// mysqli no lanza excepciones solo: los errores se manejan abajo.
mysqli_report(MYSQLI_REPORT_OFF);

// Responde en formato JSON y termina.  $codigo: 200 = ok, 404 = no existe, 500 = error.
function responder($datos, $codigo = 200)
{
    http_response_code($codigo);
    header("Content-Type: application/json; charset=utf-8");
    echo json_encode($datos, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

// ---------- conexión ----------
$rutaConfig = __DIR__ . "/config.php";
if (!is_file($rutaConfig)) {
    responder(["error" => "Falta el archivo api/config.php."], 500);
}
$config = require $rutaConfig;

$conexion = new mysqli($config["host"], $config["usuario"], $config["clave"], $config["base"]);
if ($conexion->connect_errno) {
    // El detalle va al registro, NO al visitante (podría revelar datos del servidor).
    error_log("No se pudo conectar a MySQL: " . $conexion->connect_error);
    responder(["error" => "No se pudo conectar a la base de datos."], 500);
}
$conexion->set_charset("utf8mb4");   // tildes y ñ


// ---------- funciones de ayuda ----------

// Ejecuta una consulta de forma segura y devuelve todas las filas.
//   $tipos  = una letra por cada ? de la consulta: "s" texto, "i" número entero
//   $params = los valores de esos ?  (nunca se pegan dentro del SQL: así nadie puede "inyectar" SQL)
function consultar($conexion, $sql, $tipos = "", $params = [])
{
    $stmt = $conexion->prepare($sql);
    if (!$stmt) {
        error_log("Error al preparar la consulta: " . $conexion->error);
        responder(["error" => "Error interno al consultar los datos."], 500);
    }
    if ($tipos !== "") {
        $stmt->bind_param($tipos, ...$params);
    }
    if (!$stmt->execute()) {
        error_log("Error al ejecutar la consulta: " . $stmt->error);
        responder(["error" => "Error interno al consultar los datos."], 500);
    }
    $resultado = $stmt->get_result();
    $filas = $resultado ? $resultado->fetch_all(MYSQLI_ASSOC) : [];
    $stmt->close();
    return $filas;
}

// Agrupa filas por el valor de una columna:  [ id_padre => [fila, fila, ...] ]
function agrupar($filas, $columna)
{
    $grupos = [];
    foreach ($filas as $fila) {
        $grupos[$fila[$columna]][] = $fila;
    }
    return $grupos;
}

// Trae las filas "hijas" (fotos, teléfonos, servicios) de VARIOS padres de una sola vez.
// En $sql, escribe {IDS} donde va la lista de ids:  ... WHERE id_sitio IN ({IDS}) ...
function hijos($conexion, $sql, $ids, $columnaPadre)
{
    if (!$ids) {
        return [];
    }
    $marcas = implode(",", array_fill(0, count($ids), "?"));
    $filas = consultar($conexion, str_replace("{IDS}", $marcas, $sql), str_repeat("i", count($ids)), $ids);
    return agrupar($filas, $columnaPadre);
}
