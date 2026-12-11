# Portal de turismo de El Dorado, Meta

Página web turística del municipio de El Dorado (Meta, Colombia), hecha para la **Alcaldía Municipal de El Dorado**. Muestra la información del municipio, sus sitios recreativos, hoteles y comercio local.

Proyecto de Trabajo de Grado de la Tecnología en Desarrollo de Software (UNAD), desarrollado por **Edgar Santiago Fonseca Jiménez**.

## Páginas

| Página | Qué muestra |
|---|---|
| `index.html` | Inicio: historia, ubicación, postales, centros poblados y atributos del municipio |
| `sitios.html` | Tarjetas de los sitios recreativos y "Lugares que debes conocer" |
| `sitio.html?id=<slug>` | Ficha de un sitio: fotos, servicios, mapa y contacto |
| `hoteles.html` | Hoteles con fotos, descripción, contacto y mapa |
| `comercio.html` | Negocios locales con filtro por categoría |

## Tecnologías

- **HTML, CSS y JavaScript** sin librerías externas.
- **PHP** (carpeta `api/`): lee la base de datos y responde en formato JSON.
- **MySQL**: base de datos `portal_dorado` con 12 tablas.

Las páginas de sitios, hoteles y comercio piden los datos a la API (`api/sitios.php`, `api/hoteles.php`, `api/negocios.php`) y el JavaScript de cada página arma el HTML. Para agregar o cambiar un sitio, hotel o negocio **no se toca el HTML**: se cambia la base de datos.

## Estructura

```
├── index.html, sitios.html, sitio.html, hoteles.html, comercio.html
├── estilos.css          estilos de todas las páginas (colores y fuentes al inicio)
├── script.js            carrusel y visor de fotos (lo usan todas las páginas)
├── comandoSQL.sql       crea la base de datos y carga TODA la información
├── api/
│   ├── conexion.php         conexión a MySQL y funciones comunes
│   ├── config.ejemplo.php   plantilla de la configuración
│   ├── sitios.php, hoteles.php, negocios.php
└── imagenes/
    ├── sitios/<carpeta>/     fotos de cada sitio recreativo
    ├── hoteles/<carpeta>/    fotos de cada hotel
    ├── comercio/<carpeta>/   foto de cada negocio
    ├── tarjetas/             ilustraciones de las tarjetas de sitios (<slug>.png)
    ├── servicios/            íconos de los servicios de cada sitio
    └── ...                   íconos, mapas y postales de las páginas
```

La base de datos guarda solo el **nombre** de cada foto; la ruta la arma el JavaScript (por ejemplo `imagenes/comercio/<carpeta>/<foto>`).

## Cómo ejecutarlo en el computador

Se necesita PHP 8 y MySQL 8 (o MariaDB).

1. **Base de datos:** abrir `comandoSQL.sql` en MySQL Workbench y ejecutarlo completo. Al final muestra una tabla de verificación: en cada fila, "filas" debe ser igual a "esperadas".
   > ⚠️ Este archivo **borra** la base `portal_dorado` y la vuelve a crear. Todo cambio de datos se hace en este archivo y se vuelve a ejecutar.
2. **Configuración:** copiar `api/config.ejemplo.php` con el nombre `api/config.php` y escribir el usuario y la clave de MySQL. Este archivo no se sube a GitHub.
3. **Servidor:** en la carpeta del proyecto, ejecutar
   ```
   php -S localhost:8000
   ```
   y abrir <http://localhost:8000> en el navegador.

## Publicar en un hosting (Hostinger)

1. Crear la base de datos desde el panel del hosting.
2. Importar `comandoSQL.sql` **quitando** las líneas `DROP DATABASE`, `CREATE DATABASE` y `USE` (el hosting ya crea la base con su propio nombre).
3. Subir todos los archivos del proyecto.
4. Crear `api/config.php` en el servidor con los datos de la base del hosting.

## Créditos

© 2026 Alcaldía Municipal de El Dorado, Meta. Todos los derechos reservados.

Algunas fotografías fueron retocadas digitalmente con ayuda de inteligencia artificial (luz, color y nitidez); los lugares que muestran son reales. Las ilustraciones de las tarjetas de sitios fueron generadas con inteligencia artificial en Canva (plan Pro).
