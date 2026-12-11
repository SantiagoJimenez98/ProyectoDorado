-- =====================================================================
--  Portal de turismo de El Dorado, Meta  -  ESQUEMA DE LA BASE DE DATOS
--  Versión 2: sigue el modelo relacional diseñado por el autor
--             (12 tablas: sitios, hoteles y negocios, cada uno con sus
--              tablas de fotos y teléfonos).
--  Motor: MySQL 8 (también funciona en MariaDB)
--
--  ¡ATENCIÓN! Este script BORRA la base portal_dorado completa y la vuelve
--  a crear desde cero (DROP DATABASE de la línea de abajo). Se puede
--  ejecutar las veces que quieras mientras se prueba en local: siempre
--  deja la base igual a lo que dice este archivo.
--  En Hostinger NO se usan las líneas DROP DATABASE, CREATE DATABASE ni USE.
-- =====================================================================
DROP DATABASE IF EXISTS portal_dorado;

-- utf8mb4 = tildes, ñ y cualquier símbolo se guardan bien.
CREATE DATABASE IF NOT EXISTS portal_dorado
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE portal_dorado;

-- PK  = llave primaria: identifica cada fila, no se repite.
-- FK  = llave foránea: guarda la PK de otra tabla (el "padre").
-- ON DELETE CASCADE  = si borras el "padre", se borran solos sus "hijos".
-- ON DELETE RESTRICT = la base NO deja borrar el "padre" si aún tiene hijos.
-- Las llaves foráneas solo funcionan con InnoDB (es el motor por defecto).
--
-- orden: número entero (1, 2, 3...) que dice en qué posición se muestra cada
--        foto o servicio. Es INT y no texto porque, como texto, el "10"
--        quedaría antes que el "2".
-- numero: los teléfonos son texto (VARCHAR), no números: un celular como
--         3133926772 es más grande de lo que cabe en un INT.


-- =====================================================================
--  SITIOS RECREATIVOS
-- =====================================================================

CREATE TABLE IF NOT EXISTS sitios (
  id_sitio      INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  slug          VARCHAR(60)   NOT NULL,                -- el "id" de la dirección: sitio.html?id=tres-guaduas
  nombre        VARCHAR(120)  NOT NULL,                -- nombre completo
  nombre_corto  VARCHAR(60)   NOT NULL,                -- título grande de su página y de su tarjeta
  subtitulo     VARCHAR(80)   NOT NULL DEFAULT '',     -- línea bajo el título ('' si no lleva)
  carpeta       VARCHAR(80)   NOT NULL,                -- carpeta de sus fotos: imagenes/sitios/<carpeta>/
  descripcion   TEXT          NOT NULL,                -- admite <strong>negrita</strong>
  ubicacion     VARCHAR(255)  NOT NULL DEFAULT '',     -- texto bajo el mapa
  mapa_query    VARCHAR(255)  NOT NULL DEFAULT '',     -- lo que busca Google Maps (coordenadas o nombre)
  instagram     VARCHAR(60)   NOT NULL DEFAULT '',     -- usuario SIN @ ('' si no tiene)
  facebook      VARCHAR(255)  NOT NULL DEFAULT '',     -- enlace completo ('' si no tiene)
  tiktok        VARCHAR(60)   NOT NULL DEFAULT '',     -- usuario SIN @ ('' si no tiene)
  PRIMARY KEY (id_sitio),
  UNIQUE KEY uq_sitios_slug (slug)
) ENGINE=InnoDB;

-- Catálogo de tipos de servicio: el ícono vive UNA sola vez aquí.
CREATE TABLE IF NOT EXISTS tipos_servicio (
  id_tipo_servicio  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  nombre            VARCHAR(60)   NOT NULL,            -- 'Piscina', 'Mirador', 'Gastronomía'...
  icono             VARCHAR(80)   NOT NULL,            -- archivo dentro de imagenes/servicios/
  PRIMARY KEY (id_tipo_servicio),
  UNIQUE KEY uq_tipos_servicio_nombre (nombre)
) ENGINE=InnoDB;

-- 1 sitio  ->  muchas fotos
CREATE TABLE IF NOT EXISTS sitio_fotos (
  id_sitio_fotos  INT UNSIGNED       NOT NULL AUTO_INCREMENT,
  id_sitio        INT UNSIGNED       NOT NULL,
  archivo         VARCHAR(120)       NOT NULL,         -- solo el nombre del archivo; la foto vive en la carpeta
  orden           SMALLINT UNSIGNED  NOT NULL DEFAULT 1,
  PRIMARY KEY (id_sitio_fotos),
  CONSTRAINT fk_sitio_fotos_sitio
    FOREIGN KEY (id_sitio) REFERENCES sitios (id_sitio)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 1 sitio  ->  muchos teléfonos / números de WhatsApp
CREATE TABLE IF NOT EXISTS sitio_telefonos (
  id_sitio_telefonos  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_sitio            INT UNSIGNED  NOT NULL,
  numero              VARCHAR(20)   NOT NULL,          -- solo dígitos, sin espacios (la página agrega el +57)
  PRIMARY KEY (id_sitio_telefonos),
  CONSTRAINT fk_sitio_telefonos_sitio
    FOREIGN KEY (id_sitio) REFERENCES sitios (id_sitio)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Muchos a muchos: un sitio tiene varios servicios y un tipo de servicio
-- aparece en varios sitios. Esta tabla une los dos lados y guarda lo propio
-- de cada sitio (su título, su texto y su orden).
CREATE TABLE IF NOT EXISTS sitio_servicios (
  id_sitio_servicios  INT UNSIGNED       NOT NULL AUTO_INCREMENT,
  id_sitio            INT UNSIGNED       NOT NULL,
  id_tipo_servicio    INT UNSIGNED       NOT NULL,
  titulo              VARCHAR(120)       NOT NULL,
  texto               TEXT               NOT NULL,
  icono               VARCHAR(80)        NOT NULL DEFAULT '',  -- ilustración propia del servicio (piscina2.png...)
  orden               SMALLINT UNSIGNED  NOT NULL DEFAULT 1,
  PRIMARY KEY (id_sitio_servicios),
  CONSTRAINT fk_sitio_servicios_sitio
    FOREIGN KEY (id_sitio) REFERENCES sitios (id_sitio)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_sitio_servicios_tipo
    FOREIGN KEY (id_tipo_servicio) REFERENCES tipos_servicio (id_tipo_servicio)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  HOTELES
-- =====================================================================

CREATE TABLE IF NOT EXISTS hoteles (
  id_hotel     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  slug         VARCHAR(60)   NOT NULL,
  nombre       VARCHAR(120)  NOT NULL,
  carpeta      VARCHAR(80)   NOT NULL,                 -- carpeta de sus fotos: imagenes/hoteles/<carpeta>/
  descripcion  TEXT          NOT NULL,                 -- admite <br> y <strong>
  direccion    VARCHAR(255)  NOT NULL DEFAULT '',
  mapa_query   VARCHAR(255)  NOT NULL DEFAULT '',
  PRIMARY KEY (id_hotel),
  UNIQUE KEY uq_hoteles_slug (slug)
) ENGINE=InnoDB;

-- 1 hotel  ->  muchas fotos
CREATE TABLE IF NOT EXISTS hotel_fotos (
  id_hotel_fotos  INT UNSIGNED       NOT NULL AUTO_INCREMENT,
  id_hotel        INT UNSIGNED       NOT NULL,
  archivo         VARCHAR(120)       NOT NULL,
  orden           SMALLINT UNSIGNED  NOT NULL DEFAULT 1,
  PRIMARY KEY (id_hotel_fotos),
  CONSTRAINT fk_hotel_fotos_hotel
    FOREIGN KEY (id_hotel) REFERENCES hoteles (id_hotel)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 1 hotel  ->  muchos teléfonos
CREATE TABLE IF NOT EXISTS hotel_telefonos (
  id_hotel_telefonos  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_hotel            INT UNSIGNED  NOT NULL,
  numero              VARCHAR(20)   NOT NULL,
  PRIMARY KEY (id_hotel_telefonos),
  CONSTRAINT fk_hotel_telefonos_hotel
    FOREIGN KEY (id_hotel) REFERENCES hoteles (id_hotel)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  COMERCIO Y SERVICIOS
-- =====================================================================

CREATE TABLE IF NOT EXISTS categorias_negocio (
  id_categoria  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  nombre        VARCHAR(60)   NOT NULL,                -- 'Panadería', 'Droguería', 'Restaurante'...
  PRIMARY KEY (id_categoria),
  UNIQUE KEY uq_categorias_negocio_nombre (nombre)
) ENGINE=InnoDB;

-- 1 categoría  ->  muchos negocios
-- Cada negocio tiene su propia carpeta de fotos: imagenes/comercio/<carpeta>/
-- (igual que los sitios y los hoteles). Por costumbre, la carpeta se llama
-- igual que el slug.
CREATE TABLE IF NOT EXISTS negocios (
  id_negocio    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_categoria  INT UNSIGNED  NOT NULL,
  slug          VARCHAR(60)   NOT NULL,
  carpeta       VARCHAR(80)   NOT NULL,                -- carpeta de sus fotos: imagenes/comercio/<carpeta>/
  nombre        VARCHAR(120)  NOT NULL,
  descripcion   TEXT          NOT NULL,
  direccion     VARCHAR(255)  NOT NULL DEFAULT '',
  PRIMARY KEY (id_negocio),
  UNIQUE KEY uq_negocios_slug (slug),
  CONSTRAINT fk_negocios_categoria
    FOREIGN KEY (id_categoria) REFERENCES categorias_negocio (id_categoria)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 1 negocio  ->  muchas fotos
CREATE TABLE IF NOT EXISTS negocio_fotos (
  id_negocio_fotos  INT UNSIGNED       NOT NULL AUTO_INCREMENT,
  id_negocio        INT UNSIGNED       NOT NULL,
  archivo           VARCHAR(120)       NOT NULL,
  orden             SMALLINT UNSIGNED  NOT NULL DEFAULT 1,
  PRIMARY KEY (id_negocio_fotos),
  CONSTRAINT fk_negocio_fotos_negocio
    FOREIGN KEY (id_negocio) REFERENCES negocios (id_negocio)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 1 negocio  ->  muchos teléfonos
CREATE TABLE IF NOT EXISTS negocio_telefonos (
  id_negocio_telefonos  INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_negocio            INT UNSIGNED  NOT NULL,
  numero                VARCHAR(20)   NOT NULL,
  PRIMARY KEY (id_negocio_telefonos),
  CONSTRAINT fk_negocio_telefonos_negocio
    FOREIGN KEY (id_negocio) REFERENCES negocios (id_negocio)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  SEGUNDA PARTE: DATOS
--  Contiene TODA la información del portal (sitios, hoteles y negocios).
--  Necesita las tablas de la primera parte de este archivo.
--
--  Esta parte VACÍA las 12 tablas y las vuelve a llenar desde cero.
--  Úsala mientras pruebas: si cambias un texto aquí y lo ejecutas de
--  nuevo, la base queda actualizada. Cuando la página ya esté en Hostinger
--  y tenga contenido que se edita directamente, NO la vuelvas a ejecutar
--  (borraría esos cambios).
-- =====================================================================

SET NAMES utf8mb4;
USE portal_dorado;

-- Se desactivan las llaves foráneas un momento para poder vaciar las tablas.
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE sitio_servicios;
TRUNCATE TABLE sitio_telefonos;
TRUNCATE TABLE sitio_fotos;
TRUNCATE TABLE tipos_servicio;
TRUNCATE TABLE sitios;
TRUNCATE TABLE hotel_telefonos;
TRUNCATE TABLE hotel_fotos;
TRUNCATE TABLE hoteles;
TRUNCATE TABLE negocio_telefonos;
TRUNCATE TABLE negocio_fotos;
TRUNCATE TABLE negocios;
TRUNCATE TABLE categorias_negocio;
SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
--  TIPOS DE SERVICIO (catálogo)
-- =====================================================================
INSERT INTO tipos_servicio (nombre, icono) VALUES
  ('Piscina', 'piscina.png'),
  ('Mirador', 'mirador.png'),
  ('Gastronomía', 'gastronomia.png'),
  ('Zona de eventos', 'eventos.png'),
  ('Alojamiento', 'cabañas.png'),
  ('Cancha deportiva', 'cancha.png'),
  ('Cuatrimotos', 'cuatrimotos.png'),
  ('Recreación', 'recreacion.png'),
  ('Gimnasio', 'gimnasio.png');

-- =====================================================================
--  SITIOS RECREATIVOS
-- =====================================================================
INSERT INTO sitios (slug, nombre, nombre_corto, subtitulo, carpeta, descripcion, ubicacion, mapa_query, instagram, facebook, tiktok) VALUES
  ('pipolin', 'Centro Turístico Pipolin', 'Pipolin', 'Centro Turístico', 'pipolin', 'Es uno de los balnearios más emblemáticos del municipio por combinar piscinas de agua natural con una amplia vista panorámica sobre el llano y el piedemonte.', 'Ubicado a 100 metros de la cabecera municipal por la vía hacia la vereda La Cumbre. Dirección: Cl 5 #7-24, El Dorado.', 'Centro Turístico Pipolin, El Dorado, Meta, Colombia', 'el_dorado_meta_pipolin_', '', ''),
  ('tres-guaduas', 'TresGuaduas: La Playita', 'TresGuaduas', 'La Playita', 'tres-guaduas', 'TresGuaduas está diseñado bajo un concepto de <strong>descanso campestre</strong>, aventura y alojamiento. Su propuesta de valor se centra en ofrecer un refugio ideal para <strong>fines de semana</strong>, combinando la tranquilidad de la naturaleza con opciones de entretenimiento activo para familias y grupos de amigos.', 'Ubicado a unos 800 metros del casco urbano de El Dorado, saliendo por la vía principal que conduce hacia la vereda El Diamante.', 'Tres Guaduas, El Dorado, Meta, Colombia', 'tresguaduas', '', 'tresguaduas'),
  ('alto-del-sapo', 'El Alto del Sapo', 'El Alto del Sapo', 'Centro Turístico', 'alto-del-sapo', 'Reconocido estadero y complejo campestre; un destino muy popular en la región del Ariari gracias a su privilegiado mirador con vistas panorámicas del paisaje llanero, su refrescante piscina de agua natural y una variada oferta de entretenimiento que incluye gastronomía típica criolla, canchas de tejo, billares y opciones tanto de pasadía como de alojamiento para el descanso familiar.', 'Ubicado a solo tres minutos del casco urbano de El Dorado, Meta, sobre la vía a la vereda Caño Leche.', 'El Alto del Sapo, El Dorado, Meta, Colombia', 'elaltodelsapo', '', ''),
  ('el-morro', 'El Morro', 'El Morro', 'Centro Recreacional', 'el-morro', 'Destacado mirador turístico y balneario en la región del Ariari por ser un punto elevado estratégico que ofrece impresionantes vistas panorámicas de la Cordillera Oriental, los llanos y los atardeceres de la zona.', 'Ubicado en la vereda Caño Leche del municipio de El Dorado, Meta (junto a El Alto del Sapo).', 'El Morro, El Dorado, Meta, Colombia', 'el_morro_dorado', '', 'elmorrodorado'),
  ('destino-dorado', 'Destino Dorado', 'Destino Dorado', 'Centro Turístico', 'destino-dorado', 'Un acogedor espacio de tradición campestre, ideal para compartir en familia y con amigos. El destino perfecto para disfrutar de un pasadía lleno de integración, descanso y buen ambiente a solo unos minutos del pueblo.', 'Ubicado cerca del casco urbano, en el sector de la vereda La Esmeralda.', 'Destino Dorado, El Dorado, Meta, Colombia', '', '', 'destino.dorado2'),
  ('juanba', 'Centro Recreacional JuanBa', 'Juanba', 'Centro Recreacional', 'juanba', 'Un espacio único diseñado para la integración, la diversión y la alegría de grandes y chicos. Ven a vivir pasadías memorables llenos de energía, tradición y momentos de relajación al aire libre. El lugar donde el deporte, el buen sabor y las celebraciones se unen para crear recuerdos para siempre.', 'Ubicado estratégicamente sobre la vía que conecta al municipio de Cubarral con El Dorado, Meta.', 'Centro Recreacional JuanBa, El Dorado, Meta, Colombia', '', '', 'juanbacentrorecreacional'),
  ('mi-ranchito', 'Mi Ranchito', 'Mi Ranchito', 'Centro Turístico', 'mi-ranchito', 'Rodeado de amplias zonas verdes y aire puro, el centro turístico Mi Ranchito es un espacio vibrante creado para el descanso, la recreación y el encuentro en la naturaleza. Su entorno generoso y acogedor invita a desconectarse de la rutina y disfrutar jornadas inolvidables en buena compañía.', 'Ubicado sobre la vía principal Cubarral – El Castillo, justo al lado del Caño Aguas Zarcas y en el cruce de entrada hacia El Dorado. Si vienes en dirección al municipio, encontrarás el acceso, justo antes del puente amarillo', '3.749986, -73.831125', '', '', ''),
  ('la-fuente', 'Estadero La Fuente', 'La Fuente', 'Estadero', 'la-fuente', 'Rodeado de exuberante naturaleza y paisajes abiertos, el estadero La Fuente cautiva con su hermosa piscina de agua cristalina y natural. Un rincón rural lleno de calma y aire puro, el escenario ideal para refrescarse, admirar la vista y desconectarse por completo de la rutina.', 'Está ubicado en la vereda Cristalina (ten en cuenta que en algunos mapas puede aparecer como La Cumbre). Para llegar, tomas la vía pasando Destino Dorado y sigues un poco más adelante.', '3.734197, -73.849044', '', '', 'estadero.la.fuent'),
  ('villa-nelly', 'Finca Agroturística Villa Nelly', 'Villa Nelly', 'Finca Agroturística', 'villa-nelly', 'Rodeada de calma y exuberante naturaleza, la finca agroturística Villa Nelly es un refugio íntimo y privado con elegantes acabados campestres. Sus acogedoras alcobas y apartamentos invitan a quedarse varios días, disfrutar del verdadero descanso y vivir la magia del campo con total comodidad.', 'Cuando vayas llegando al pueblo, toma como referencia la estación de gasolina que está en la entrada principal. Justo al frente vas a ver el acceso por donde debes entrar.', '3.753944, -73.840120', '', '', ''),
  ('mirador-pipolin', 'Mirador de Pipolin', 'Mirador de Pipolin', 'Centro Turístico', 'mirador-pipolin', 'En lo alto del municipio, el Mirador de Pipolín cautiva con vistas panorámicas privilegiadas y un entorno natural lleno de encanto. Su ambiente sereno y fresco invita a contemplar el paisaje con calma, desconectarse del ruido diario y vivir momentos especiales frente al horizonte.', 'Toma como referencia la calle donde se ubica la Estación de Policía y síguela hasta encontrar el camino de piedra que sube por la montaña. El acceso inicia por la misma vía que conduce al Centro Turístico Pipolín', '3.739726, -73.839335', 'elmiradordepipolin', '', 'miradorpipolin'),
  ('paraiso-llanero', 'Finca de Descanso El Paraíso Llanero', 'El Paraíso Llanero', 'Finca de Descanso', 'paraiso-llanero', 'Rodeada de agradables zonas verdes y con piscina privada, la finca de reposo El Paraíso Llanero está disponible para alquilar por noches en un ambiente de total privacidad. Un refugio campestre de uso exclusivo, ideal para descansar y disfrutar en compañía con absoluta tranquilidad.', 'Ubicada sobre la vía principal Cubarral – El Castillo. Si vienes desde Cubarral, encontrarás el ingreso sobre la carretera a mano derecha pasando el desvío de entrada al pueblo; si sales de El Dorado, gira a la derecha al tomar la vía principal.', '3.747747, -73.831432', '', '', 'el.paraso.llanero');

-- ---------- Pipolin ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), '3138401005');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscinas de agua natural', 'Cuenta con piscinas escalonadas alimentadas por corrientes de agua limpia y natural que bajan de la montaña, acondicionadas para adultos y niños.', 'piscina.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Mirador'), 'Mirador paisajístico', 'Al estar situado en una zona de colina, ofrece un punto de contemplación privilegiado para apreciar el paisaje llanero y los atardeceres.', 'mirador.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía', 'Ofrecemos un variado menú de platos a la carta con las mejores carnes, pechugas y preparaciones tradicionales para disfrutar en familia. Sabor casero y recién preparado para todos los gustos.', 'gastronomia.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de eventos y bar', 'Espacio amplio y cubierto ideal para reuniones familiares, pasadías grupales y celebración de eventos. Cuenta con servicio de bar con venta de cervezas, licores y bebidas frías para acompañar tus mejores momentos.', 'bebidas.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Alojamiento', 'Dispone de opciones sencillas de hospedaje en habitaciones/cabañas para quienes desean quedarse el fin de semana.', 'cabañas.png', 5);

-- ---------- TresGuaduas ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto10.jpeg', 10),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto11.jpeg', 11),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), 'foto12.jpeg', 12);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), '3219003181');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina tipo “playita”', 'Cuenta con una piscina de diseño moderno con entrada en declive suave (estilo playa), ideal para tomar el sol, relajarse y muy segura para los niños.', 'piscina2.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Cabañas', 'Dispone de cabañas privadas equipadas para pasar la noche, brindando comodidad sin perder el contacto con el entorno natural. Incluyen jacuzzi privado para un relax total y un pequeño asador BBQ para disfrutar de tus propias preparaciones al aire libre.', 'cabañas.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Cancha deportiva'), 'Cancha de voleibol', 'Espacio deportivo al aire libre acondicionado para el juego, la diversión y la integración de todos nuestros visitantes. Ideal para armar partidos con amigos o disfrutar de un momento activo en familia.', 'cancha.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de eventos y bar', 'El espacio ideal para celebrar cumpleaños, reuniones familiares y eventos privados. Cuenta con un ambiente cómodo y un servicio de bar con deliciosos cócteles, bebidas especiales y cervezas bien frías para brindar en tus mejores fechas.', 'bebidas2.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Cuatrimotos'), 'Cuatrimotos', 'Opción de entretenimiento y aventura para añadir un toque de adrenalina a la experiencia campestre.', 'cuatrimotos.png', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'tres-guaduas'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía', 'El lugar ideal para almorzar y picar algo rico durante el día con deliciosos platos a la carta, entradas, picadas para compartir, bebidas refrescantes y snacks para tu día de descanso.', 'gastronomia2.png', 6);

-- ---------- El Alto del Sapo ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), '3133985967');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina de agua natural', 'Su atracción insignia es una refrescante piscina alimentada por fuentes de agua natural, rodeada de vegetación y acondicionada para el disfrute de niños y adultos.', 'piscina3.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Mirador'), 'Mirador y entorno paisajístico', 'Gracias a su ubicación elevada en las colinas de la zona, ofrece una vista panorámica privilegiada del paisaje llanero y del entorno natural que rodea a El Dorado.', 'mirador2.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía y servicio de restaurante', 'Ofrece platos típicos de la región y comida criolla, siendo un punto de encuentro ideal para almuerzos familiares o pasadías.', 'gastronomia3.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Recreación y deportes', 'Cuenta con canchas de tejo, mesas de billar y espacios para la integración y el entretenimiento.', 'recreacion.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'alto-del-sapo'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Alojamiento y pasadía', 'Además de recibir visitantes para pasadías, dispone de opciones de hospedaje y zona de descanso para quienes buscan desconectarse de la rutina durante el fin de semana.', 'cabañas.png', 5);

-- ---------- El Morro ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), '3024635792');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina de agua natural', 'El espacio preferido por los visitantes: una amplia piscina de agua natural rodeada de un hermoso paisaje. Diseñada con zonas aptas para toda la familia, ideal para refrescarse, jugar y descansar bajo el sol.', 'piscina5.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Mirador'), 'Mirador paisajístico', 'Ofrece una perspectiva privilegiada del piedemonte y las llanuras, siendo un punto muy concurrido para la toma de fotografías y la contemplación del paisaje.', 'mirador3.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Alojamiento', 'Descansa en una moderna cabaña campestre rodeada de verde y aire puro. Con un diseño tipo A muy acogedor y una vista panorámica al horizonte, es el lugar perfecto para pasar la noche, relajarse y recargar energías lejos del ruido de la ciudad.', 'cabañas.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'el-morro'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía llanera', 'Disfruta de una deliciosa experiencia gastronómica durante tu visita. Cuenta con una variedad de platos típicos criollos y bebidas frías, pensados para recargar energías y disfrutar al máximo de tu pasadía.', 'gastronomia4.png', 4);

-- ---------- Destino Dorado ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), '3209136651');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina de agua natural', 'Cuenta con una amplia piscina alimentada por corrientes de agua natural, rodeada de áreas verdes para disfrutar del clima cálido de la región.', 'piscina4.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Mirador'), 'Mirador paisajístico', 'Situado en la cima de la colina, regala una panorámica majestuosa e ininterrumpida de todo el llano. Una parada obligatoria para quienes buscan la mejor postal de su pasadía y atardeceres memorables.', 'mirador4.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía y restaurante', 'Disfruta de una excelente variedad de platos a la carta y preparaciones tradicionales pensadas para complacer a todos los gustos. El complemento ideal para compartir a la mesa durante tu pasadía de fin de semana.', 'gastronomia5.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'destino-dorado'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Espacios de recreación', 'Zonas verdes aptas para juegos, integración familiar, reuniones sociales y eventos privados.', 'recreacion2.png', 4);

-- ---------- Juanba ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), '3504423144'),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), '3114648335');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Cancha deportiva'), 'Cancha de fútbol sintética', 'Espacio iluminado para partidos de fútbol 5, campeonatos y alquiler por horas.', 'futbol.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina y pasadía', 'Ofrece áreas de piscina para adultos y niños, ideales para refrescarse y pasar un día de integración en un ambiente familiar y campestre.', 'piscina6.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía y restaurante', 'Disfruta del auténtico sabor de nuestra tierra con el servicio de restaurante. Ofrecemos la tradicional carne a la llanera preparada con la mejor sazón y una variada selección de platos a la carta para deleitar a toda la familia.', 'gastronomia6.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Espacios de esparcimiento', 'Un rincón diseñado para la integración y la diversión de todas las edades. Disfruta de un ambiente de esparcimiento único equipado con mesas de billar, canchas de tejo y bolirana para los adultos, además de un saltarín donde los más pequeños podrán jugar y divertirse en total seguridad.', 'recreacion3.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'juanba'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de Eventos', 'El escenario ideal para convertir tus momentos especiales en recuerdos inolvidables. Ofrecemos espacios acondicionados para la realización de cumpleaños, grados, matrimonios, reuniones familiares y todo tipo de celebraciones privadas en un ambiente único y acogedor.', 'eventos.png', 5);

-- ---------- Mi Ranchito ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), '3102971460');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina Familiar', 'Disfruta de una piscina familiar bastante amplia, pensada para brindar frescura y diversión a grandes y chicos. Un espacio abierto y acogedor, ideal para nadar con comodidad, relajarse bajo el sol y vivir momentos inolvidables.', 'piscina.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Cabañas', 'Ofrece cabañas en alquiler de diferentes formatos, distribuidas a lo largo del amplio terreno de las instalaciones. Un refugio acogedor y rodeado de naturaleza, ideal para descansar en familia con total comodidad.', 'cabañas.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía', 'Disfruta de deliciosos platos a la carta preparados con el mejor sabor casero. El servicio de alimentación funciona por encargo o reserva previa, garantizando ingredientes frescos y platos recién hechos a tu gusto.', 'gastronomia.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Cancha deportiva'), 'Canchas Deportivas', 'Cuenta con cancha de fútbol 5 en pasto y cancha de voleibol en arena natural del municipio. Un escenario ideal para organizar partidos amistosos, divertirse en grupo y disfrutar del deporte al aire libre.', 'cancha.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de Eventos', 'El lugar está disponible en alquiler para eventos privados, cumpleaños y celebraciones especiales. Sus amplios espacios campestres ofrecen el escenario ideal para festejar junto a tus invitados con total privacidad y comodidad.', 'eventos.png', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mi-ranchito'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gimnasio'), 'Gimnasio', 'Zona de entrenamiento abierta al público, ideal para mantener tu rutina. Puedes ingresar solo al gimnasio si lo deseas, pues tiene acceso independiente y no viene incluido en la entrada a la piscina.', 'gimnasio.png', 6);

-- ---------- Estadero La Fuente ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto10.jpeg', 10),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto11.jpeg', 11),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), 'foto12.jpeg', 12);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), '3123632543');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina de Agua Natural', 'Cuenta con una piscina alimentada por el flujo constante de una fuente natural, ofreciendo agua fresca, cristalina y en continuo movimiento. Un espacio ideal para refrescarse y relajarse rodeado de naturaleza.', 'piscina2.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Cabañas', 'Dispone de acogedoras cabañas de madera diseñadas para pasar la noche con total comodidad y calidez. Un refugio campestre perfecto para descansar en armonía con la tranquilidad del entorno natural.', 'cabañas.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía', 'Disfruta de una cocina con auténtico sabor casero y tradición, preparada con el cariño y la buena sazón de casa. El lugar ideal para deleitarse con platos frescos y reconfortantes durante tu visita.', 'gastronomia2.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de Eventos', 'El espacio ideal para celebrar cumpleaños, reuniones familiares y encuentros especiales en un entorno campestre. Ofrece la posibilidad de reservar sus instalaciones para disfrutar de eventos privados con total comodidad.', 'bebidas.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'la-fuente'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Zona BBQ', 'Cuenta con un práctico espacio equipado con horno para asados, pensado para que prepares tus cortes favoritos y compartas una experiencia gastronómica al aire libre en compañía de familiares o amigos.', 'gastronomia3.png', 5);

-- ---------- Finca Agroturística Villa Nelly ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto10.jpeg', 10),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto11.jpeg', 11),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto12.jpeg', 12),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto13.jpeg', 13),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto14.jpeg', 14),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto15.jpeg', 15),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), 'foto16.jpeg', 16);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), '3123336155');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina de Agua Natural', 'Cuenta con una acogedora piscina de impecable mantenimiento, ideal para refrescarse y disfrutar del clima cálido con total tranquilidad. Un espacio limpio, seguro y bien cuidado para relajarse en pareja, en familia o con amigos.', 'piscina4.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Alojamiento', 'Ofrece espacios impecables con excelentes acabados campestres: una habitación doble para parejas, un apartamento de tres alcobas para seis personas y un amplio apartamento de cuatro habitaciones con capacidad hasta para veinticuatro huéspedes.', 'cabañas.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Servicio de Cocina', 'Brinda amplias e impecables cocinas totalmente equipadas —incluida una tipo restaurante con hornos y asadores— para que prepares tus propios alimentos a tu gusto. Un espacio cómodo y práctico pensado para grupos que prefieren cocinar durante su estadía.', 'gastronomia4.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Cancha deportiva'), 'Cancha de fútbol', 'Dispone de una cancha privada de fútbol 5 en césped natural con gradería en concreto. Un escenario deportivo exclusivo, ideal para organizar partidos, integrar al grupo y disfrutar de una tarde activa sin salir de la finca.', 'futbol.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de Eventos', 'Sus cuidados jardines y arquitectura campestre son el escenario perfecto para celebraciones, reuniones privadas y sesiones fotográficas de bodas o promociones escolares. Un entorno elegante y versátil que garantiza recuerdos inolvidables en cada fecha especial.', 'eventos.png', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'villa-nelly'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Espacios en Familia', 'Ofrece rincones campestres para descansar y conversar, barra de bar, mesa de ping pong, un lago de criadero y una encantadora capilla. Además, permite disfrutar del avistamiento de aves exóticas como coloridas guacamayas y loros.', 'recreacion3.png', 6);

-- ---------- Mirador de Pipolin ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), 'foto10.jpeg', 10);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), '3138401005');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina de Agua Natural', 'Disfruta de una piscina familiar muy amplia y encantadora, destacada por su estilo rústico con paredes en piedra. Un espacio fresco y acogedor, ideal para refrescarse, descansar y admirar el paisaje natural.', 'piscina6.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Cabañas', 'Cuenta con muy cómodas habitaciones para parejas o familias, diseñadas con bonitos acabados. Un espacio acogedor en lo alto de la montaña, ideal para descansar y despertar con una vista inolvidable.', 'cabañas.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Gastronomía', 'Destaca por ofrecer una amplia variedad de platos a la carta, pensados para complacer todos los gustos. Disfruta de deliciosas preparaciones recién hechas mientras contemplas el paisaje en un ambiente acogedor.', 'gastronomia6.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Mirador'), 'Mirador Paisajístico', 'Contempla una vista panorámica privilegiada desde lo alto del municipio. Este mirador paisajístico es el escenario perfecto para admirar el paisaje natural, respirar aire puro, capturar fotografías inolvidables y disfrutar de total tranquilidad.', 'mirador.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de Eventos', 'El mirador ofrece el alquiler de sus instalaciones para eventos sociales, reuniones y celebraciones especiales. Un entorno natural con vista privilegiada y amplios espacios, ideal para vivir fechas memorables junto a tus invitados.', 'eventos.png', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'mirador-pipolin'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Zona de Recreación', 'Disfruta de una zona de esparcimiento equipada con billar, cancha de tejo y un amplio espacio para bailar. Un ambiente alegre y acogedor, ideal para compartir momentos divertidos en familia o con amigos.', 'recreacion.png', 6);

-- ---------- Finca de Descanso El Paraíso Llanero ----------
INSERT INTO sitio_fotos (id_sitio, archivo, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto1.jpeg', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto2.jpeg', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto3.jpeg', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto4.jpeg', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto5.jpeg', 5),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto6.jpeg', 6),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto7.jpeg', 7),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto8.jpeg', 8),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto9.jpeg', 9),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto10.jpeg', 10),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto11.jpeg', 11),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), 'foto12.jpeg', 12);
INSERT INTO sitio_telefonos (id_sitio, numero) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), '3115025336');
INSERT INTO sitio_servicios (id_sitio, id_tipo_servicio, titulo, texto, icono, orden) VALUES
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Piscina'), 'Piscina y Jacuzzi', 'Disfruta de una piscina de excelentes proporciones acompañada de un jacuzzi al aire libre. Un espacio privado y refrescante, ideal para relajarse bajo el sol, compartir en familia y aprovechar el clima llanero.', 'piscina3.png', 1),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Alojamiento'), 'Casa Campestre', 'Casa campestre de un piso con cuatro habitaciones amobladas y capacidad para más de doce personas. Sus espacios frescos cuentan con ventiladores para garantizar un descanso cómodo y tranquilo durante toda tu estadía.', 'cabañas.png', 2),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Gastronomía'), 'Servicio de Cocina', 'Integrada en una práctica barra a un lado del salón, la cocina está lista para tus preparaciones. Cuenta con nevera, estufa a gas y dotación completa de ollas, sartenes, platos, vasos y pocillos.', 'gastronomia5.png', 3),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Zona de eventos'), 'Zona de Eventos', 'Junto a la casa se ubica un amplio salón tipo kiosco en concreto y teja, ideal para reuniones, celebraciones y bailes. Un espacio techado, fresco y versátil para compartir con total comodidad.', 'bebidas2.png', 4),
  ((SELECT id_sitio FROM sitios WHERE slug = 'paraiso-llanero'), (SELECT id_tipo_servicio FROM tipos_servicio WHERE nombre = 'Recreación'), 'Zonas Verdes y Naturaleza', 'Rodeada de amplias zonas verdes con espacio generoso para parqueadero de varios vehículos o eventos al aire libre. De fácil acceso sobre la vía, permite disfrutar del paisaje llanero con avistamiento frecuente de aves y ganado.', 'mirador4.png', 5);

-- =====================================================================
--  HOTELES
--  El contacto y la dirección que iban dentro de la descripción ahora viven
--  en sus propias columnas/tablas; la página los mostrará desde ahí.
-- =====================================================================
INSERT INTO hoteles (slug, nombre, carpeta, descripcion, direccion, mapa_query) VALUES
  ('hotel-fortuna', 'Hotel Casa La Fortuna', 'hotelFortuna', 'Con más de 10 años de trayectoria, el Hotel Boutique Casa La Fortuna ofrece un ambiente acogedor y un excelente servicio personalizado en El Dorado, Meta.<br><br>Cuenta con 9 exclusivas habitaciones ideales para el descanso.', 'Carrera 7 # 9 - 36', 'Hotel Casa La Fortuna, El Dorado, Meta, Colombia'),
  ('hotel-marce', 'Marce Hotel', 'hotelMarce', 'Marce Hotel combina sencillez, elegancia y calidez para ofrecerte una estancia tranquila e inolvidable.<br><br>Cuenta con espacios cómodos y una atención cercana pensada para hacerte sentir como en casa desde el primer momento.', 'Carrera 4 # 8 - 63', '3.741910, -73.835383'),
  ('hotel-dorado', 'Dorado Hotel', 'hotelDorado', 'Ubicado en el corazón del municipio, Dorado Hotel te ofrece un ambiente acogedor y cómodo para tu descanso.<br><br>Cuenta con instalaciones modernas, excelente servicio y una ubicación privilegiada para disfrutar de tu estadía en El Dorado.', 'Carrera 4 # 3 - 22', 'Cra. 6 #3-14, El Dorado, Meta.'),
  ('hotel-villa-nana', 'Hotel Villa Nana', 'hotelnana', 'El Hotel Villa Nana es un encantador hotel-finca que cautiva con su arquitectura tradicional, amplios espacios y piscina privada. Un refugio acogedor que combina el encanto de antaño y la naturaleza para brindar una estadía inolvidable.', 'Entrada principal al municipio, justo en la curva antes de llegar a la Calle 11.', '3.744194, -73.835194');   -- coordenadas GPS del hotel (latitud, longitud)

-- ---------- Hotel Casa La Fortuna ----------
INSERT INTO hotel_fotos (id_hotel, archivo, orden) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), 'foto1.jpeg', 1),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), 'foto2.jpeg', 2),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), 'foto3.jpeg', 3),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), 'foto4.jpeg', 4),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), 'foto5.jpeg', 5),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), 'foto6.jpeg', 6);
INSERT INTO hotel_telefonos (id_hotel, numero) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), '3133926772'),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-fortuna'), '3223506259');

-- ---------- Marce Hotel ----------
INSERT INTO hotel_fotos (id_hotel, archivo, orden) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), 'foto1.jpeg', 1),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), 'foto2.jpeg', 2),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), 'foto3.jpeg', 3),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), 'foto4.jpeg', 4),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), 'foto5.jpeg', 5),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), 'foto6.jpeg', 6);
INSERT INTO hotel_telefonos (id_hotel, numero) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), '3133339156'),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-marce'), '3138517985');

-- ---------- Dorado Hotel ----------
INSERT INTO hotel_fotos (id_hotel, archivo, orden) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), 'foto1.jpeg', 1),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), 'foto2.jpeg', 2),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), 'foto3.jpeg', 3),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), 'foto4.jpeg', 4),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), 'foto5.jpeg', 5),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), 'foto6.jpeg', 6);
INSERT INTO hotel_telefonos (id_hotel, numero) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), '3113308805'),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-dorado'), '3214033295');

-- ---------- Hotel Villa Nana ----------
INSERT INTO hotel_fotos (id_hotel, archivo, orden) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), 'foto1.jpeg', 1),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), 'foto2.jpeg', 2),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), 'foto3.jpeg', 3),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), 'foto4.jpg', 4),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), 'foto5.jpeg', 5),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), 'foto6.jpeg', 6);
INSERT INTO hotel_telefonos (id_hotel, numero) VALUES
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), '3219425919'),
  ((SELECT id_hotel FROM hoteles WHERE slug = 'hotel-villa-nana'), '3102424941');

-- =====================================================================
--  COMERCIO Y SERVICIOS
--  El teléfono de un negocio es opcional: solo se registra si el negocio lo
--  entregó (la página lo muestra como "Contacto").
-- =====================================================================
INSERT INTO categorias_negocio (nombre) VALUES
  ('Comida y bares'),
  ('Cafés y heladerías'),
  ('Tiendas'),
  ('Salud'),
  ('Servicios'),
  ('Belleza'),
  ('Agro y veterinaria');

INSERT INTO negocios (id_categoria, slug, carpeta, nombre, descripcion, direccion) VALUES
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'panaderia-el-boyaco', 'panaderia-el-boyaco', 'Panadería El Boyaco', 'El aroma del pan recién horneado marca el inicio del día en El Dorado. Aquí encontrarás pan fresco, almojábanas, pasteles y todo lo necesario para un buen desayuno o una merienda en familia.', 'Carrera 4 # 3 - 58'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'tiendas-de-oro', 'tiendas-de-oro', 'Tienda Oro', 'Todo en un solo lugar para llenar la despensa de tu hogar. Productos frescos, abarrotes y artículos de uso diario, con atención cercana y precios pensados para la comunidad.', 'Carrera 5 # 5 - 46'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Servicios'), 'ferreteria-el-centauro', 'ferreteria-el-centauro', 'Ferretería El Centauro', 'Todo lo que necesitas para construir, reparar o mejorar tu hogar o tu finca. Herramientas, materiales y asesoría de confianza para que cada proyecto, grande o pequeño, quede bien hecho.', 'Carrera 4 # 4 - 48'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'choridorados', 'choridorados', 'Choridorados', 'Sabor llanero en cada bocado. Chorizos de cerdo asados al punto y arepas rellenas, calientes y generosas, son la excusa perfecta para sentarse a disfrutar la mejor comida casera de la región.', 'Calle 2 # 4 - 05'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'en-boca-de-todos', 'en-boca-de-todos', 'En Boca de Todos', 'Hamburguesas jugosas y picadas generosas para compartir. Un lugar ideal para disfrutar con amigos o en familia, sin esperas largas y con mucho sabor.', 'Calle 3 # 4-46'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'asadero-de-pollo', 'asadero-de-pollo', 'Asadero Brasa Roja', 'Pollo asado dorado y jugoso, acompañado de un delicioso arroz chino. Una combinación irresistible para el almuerzo del domingo o cualquier día en que quieras darte un gusto.', 'Calle 5 # 4 - 02'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'cafeteria', 'cafeteria', 'Cafetería', 'Un rincón tranquilo para hacer una pausa. Café recién preparado, bebidas frías y algo dulce o salado para acompañar, perfecto para conversar o descansar después de recorrer el municipio.', 'Carrera 4 # 3 - 14'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'papeleria', 'papeleria', 'Papelería DayCob', 'Útiles escolares, impresiones, fotocopias y artículos de oficina. Un aliado para estudiantes, trabajadores y familias que necesitan resolver sus tareas del día a día.', 'Carrera 4 # 3 - 32'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'carniceria', 'carniceria', 'Carnicería Carnes Premium', 'Cortes frescos de res, cerdo y pollo seleccionados con cuidado. Calidad y buen trato para que en tu mesa nunca falte un buen asado o un sancocho de domingo.', 'Carrera 4 # 6 - 24'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Salud'), 'drogueria', 'drogueria', 'Droguería Daniela D.T', 'Medicamentos, productos de cuidado personal y orientación amable cuando más la necesitas. Bienestar y salud al alcance de todos los habitantes y visitantes del municipio.', 'Sobre la Carrera 4, en la esquina de la cancha de fútbol'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'nautico', 'nautico', 'Nautico', 'El punto de encuentro ideal para las tardes y noches en el pueblo. Disfruta de una variada carta de comidas rápidas preparadas al momento, con excelente sabor y un ambiente acogedor para compartir.', 'Carrera 6 # 5-9'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Salud'), 'odontologia-mariana-barreto', 'odontologia-mariana-barreto', 'Odontología Dra. Mariana Barreto', 'Consultorio especializado en odontología integral, dedicado al cuidado, la estética y la salud de tu sonrisa. Brinda atención profesional, cercana y confiable con tratamientos personalizados para toda la familia.', 'Manzana B, casa 13, local 1, San Nicolás'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'ven-y-peca', 'ven-y-peca', 'Ven y Peca', 'Ubicada en plena plaza central, es el lugar perfecto para darse un gusto con deliciosos helados, malteadas, granizados y sándwiches. Un espacio acogedor para refrescarse y compartir un buen rato.', 'Plaza Guillermo Bedoya'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'el-palco', 'el-palco', 'El Palco', 'Con una ubicación privilegiada en la plaza central, esta atractiva licorera y bar ofrece un ambiente moderno y agradable. El sitio ideal para disfrutar de buenas bebidas, música y compartir con amigos.', 'Plaza Guillermo Bedoya'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'eterria', 'eterria', 'Eterria', 'Una cafetería con encanto que conquista por la excelencia de sus productos lácteos y repostería. Destaca por su queso de gran calidad, yogures frescos y deliciosos postres ideales para acompañar cualquier tarde.', 'Plaza Guillermo Bedoya'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'golua', 'golua', 'Golüa', 'Una dulce parada en el municipio para refrescar el día y disfrutar de sabores irresistibles. Ofrece una variada selección de helados y preparaciones frías, ideales para compartir en familia o con amigos.', 'Manzana B, casa 13, local 2, San Nicolás'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Servicios'), 'ferreteria-velmen', 'ferreteria-velmen', 'Ferretería Velmen', 'Tu aliado confiable para proyectos de construcción, remodelación y mantenimiento del hogar. Cuenta con un amplio surtido de herramientas, materiales y artículos de ferretería, respaldados por una atención cercana y oportuna.', 'Carrera 4 # 5 - 45'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Salud'), 'drogueria-farmatoys', 'drogueria-farmatoys', 'Droguería Farmatoys', 'Comprometida con el bienestar de la comunidad, ofrece medicamentos, productos de cuidado personal y artículos esenciales para la salud. Destaca por su atención amable, disponibilidad y respaldo confiable en cada visita.', 'Cra. 4 # 4 - 25'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Servicios'), 'agencia-macarena', 'agencia-macarena', 'Agencia Macarena', 'Punto oficial de venta de pasajes con amplia disponibilidad de horarios. Conecta al municipio de forma segura y cómoda con destinos principales como Bogotá, Villavicencio y Acacías.', 'Cra. 4 # 5-25'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'caseta-el-morichal', 'caseta-el-morichal', 'Caseta Familiar El Morichal', 'Ícono de la tradición y la vida nocturna del municipio desde 1981. Caseta Familiar El Morichal enciende las noches de fin de semana con su ambiente de bar y discoteca, y abre sus puertas para la celebración de eventos privados.', 'Carrera 4 # 5-06'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Salud'), 'drogueria-divino-nino', 'drogueria-divino-nino', 'Droguería Divino Niño', 'Tu punto de confianza para el cuidado integral de la salud y el bienestar familiar. Cuenta con un completo surtido de medicamentos, productos dermatológicos y cuidado personal, respaldados por una atención cálida, ágil y oportuna.', 'Calle 5 # 3-46'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'autoservicio-santandereana', 'autoservicio-santandereana', 'Autoservicio Santandereana', 'Un espacio completo y confiable para hacer tus compras con total comodidad. Ofrece un variado surtido en granos, harinas, leche fresca y productos de aseo personal y del hogar, destacando por su calidad y atención cercana.', 'Carrera 4 # 4-24'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'el-reino-del-bunuelo', 'el-reino-del-bunuelo', 'El Reino del Buñuelo', 'En El Reino del Buñuelo el auténtico sabor tradicional es protagonista, con sus irresistibles buñuelos como especialidad de la casa. Además, ofrece deliciosa avena, empanadas, galletas y bebidas frías o calientes, siempre con una atención cálida y amable.', 'Carrera 5 # 3-59'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'tacos-y-alitas-locas', 'tacos-y-alitas-locas', 'Tacos y Alitas Locas', 'En Tacos y Alitas Locas el buen sabor es protagonista. Especialistas en jugosos tacos de birria, asada y alitas de excelente calidad, destacan por su sazón inconfundible y una atención cercana y amable que siempre invita a volver.', 'Plaza Guillermo Bedoya'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'bocados-el-alcaravan', 'bocados-el-alcaravan', 'Bocados El Alcaraván', 'Cuando cae la noche, este restaurante se convierte en la parada perfecta para calmar el antojo. Ofrece una tentadora variedad de comidas rápidas recién hechas, ideales para disfrutar de una cena casual con buen sabor y excelente atención.', 'Calle 7 # 4-15'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Cafés y heladerías'), 'esencias-de-mi-tierra', 'esencias-de-mi-tierra', 'Esencias de Mi Tierra', 'Un rincón acogedor que apoya y exalta lo nuestro. Especialistas en refrescantes granizados de fruta y café, también ofrecen micheladas, bebidas frías y calientes, galletas y una selecta variedad de productos de la región.', 'Plaza Guillermo Bedoya'),
  -- Comercios agregados el 6 de diciembre de 2026 (plantilla de Excel)
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Belleza'), 'lux-barber-studio', 'lux-barber-studio', 'Lux Barber Studio', 'Disfruta de un corte impecable pensado para el caballero moderno. Nuestros barberos expertos combinan experiencia, técnica y excelente atención para renovar tu imagen y hacerte salir con total confianza.', 'Carrera 4 # 4 - 25'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Belleza'), 'chechos-peluqueria', 'chechos-peluqueria', 'Chechos Peluquería', 'Un espacio pensado para realzar la belleza de hombres y mujeres. Encuentra cortes de barbería, alisados, cuidado de uñas y una selecta línea de tratamientos capilares y cremas para consentirte.', 'Carrera 4 # 5 - 13'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'expendio-rendon-de-carnes', 'expendio-rendon-de-carnes', 'Expendio Rendón de Carnes', 'Encuentra cortes seleccionados de excelente carne de res y productos frescos para tus comidas diarias o asados. Te esperamos con atención cercana, higiene impecable y calidad garantizada en cada compra.', 'Carrera 4 # 4 - 2'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'la-llanera', 'la-llanera', 'La Llanera', 'En Distribuidora de pollo semicriollo La Llanera encuentras frescura y variedad en carne de res, cerdo y pollo. Visítanos para llevar cortes seleccionados de excelente calidad y atención cercana.', 'Carrera 4 # 4 Centro'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'licorera-tenampa', 'licorera-tenampa', 'Licorera Tenampa', 'Surte tus reuniones con licores garantizados, aguas, gaseosas y bebidas refrescantes para todos los gustos. Visítanos y disfruta de productos originales, excelente calidad y una atención amable en cada compra.', 'Carrera 6 # 4 - 25'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Agro y veterinaria'), 'insumos-el-estribo', 'insumos-el-estribo', 'Insumos El Estribo', 'Cuida el bienestar de tus mascotas y animales con alimentos balanceados, insumos agropecuarios y productos veterinarios de calidad. Visítanos y recibe asesoría cercana para mantenerlos siempre sanos y fuertes.', 'Carrera 4 # 4 - 05'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Agro y veterinaria'), 'la-victoria', 'la-victoria', 'La Victoria', 'Un espacio completo dedicado a la salud, nutrición y cuidado de tus mascotas y animales de campo. Te ofrecemos insumos veterinarios y agropecuarios confiables, con atención amable y cercana.', 'Carrera 4 # 3 - 35'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Comida y bares'), 'cubashot', 'cubashot', 'Cubashot', 'Refresca tus tardes con granizados llenos de sabor, disponibles en opciones sin alcohol para disfrutar en familia o versiones con licor para compartir. Ven, elige tu favorito y déjate sorprender.', 'Calle 5 # 5 - 45'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'licores-y-bebidas-guil', 'licores-y-bebidas-guil', 'Licores y Bebidas Guil', 'Tu punto aliado para conseguir bebidas refrescantes y licores certificados con total confianza. Contamos con disponibilidad al por mayor y al detal, amplio inventario y un servicio siempre dispuesto a ayudarte.', 'Carrera 4 # 2 - 32, frente al parque principal Los Fundadores'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'mercafacil-villa-la-paz', 'mercafacil-villa-la-paz', 'Mercafacil Villa La Paz', 'Un autoservicio amplio y bien surtido que facilita las compras del hogar con verduras frescas, víveres de primera necesidad, bebidas y productos de aseo, destacando por su orden y variedad.', 'Carrera 8 # 3 - 66'),
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Tiendas'), 'perfumeria-l-p-essence', 'perfumeria-l-p-essence', 'Perfumería L & P Essence', 'Descubre un universo de fragancias con gran variedad de esencias para dama y caballero. Elige tu favorita y llévala preparada al instante en la presentación que prefieras para destacar siempre.', 'Carrera 6 # 4 - 25 (junto a Licorera Tenampa)'),
  -- Comercio agregado el 10 de diciembre de 2026
  ((SELECT id_categoria FROM categorias_negocio WHERE nombre = 'Agro y veterinaria'), 'insumos-agri-logic', 'insumos-agri-logic', 'Insumos AgriLogic', 'Bajo el lema "sembrando lógica, cosechando éxito", esta tienda impulsa tus cultivos con fertilizantes, fungicidas, insecticidas y herbicidas de alta calidad, brindando respaldo y confianza en cada etapa productiva.', 'Calle 6 # 3 - 48');

INSERT INTO negocio_fotos (id_negocio, archivo, orden) VALUES
  ((SELECT id_negocio FROM negocios WHERE slug = 'panaderia-el-boyaco'), 'panaderia-el-boyaco.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'tiendas-de-oro'), 'tiendaOro.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'ferreteria-el-centauro'), 'ferreteria-el-centauro.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'choridorados'), 'choridorados.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'en-boca-de-todos'), 'enBocadeTodos.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'asadero-de-pollo'), 'asadero-de-pollo.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'cafeteria'), 'cafeteria.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'papeleria'), 'papeleria-day-cob.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'carniceria'), 'carniceria.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'drogueria'), 'drogueria.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'nautico'), 'nautico.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'odontologia-mariana-barreto'), 'odontologia-mariana-barreto.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'ven-y-peca'), 'ven-y-peca.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'el-palco'), 'el-palco.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'eterria'), 'eterria.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'golua'), 'golua.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'ferreteria-velmen'), 'ferreteria-velmen.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'drogueria-farmatoys'), 'drogueria-farmatoys.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'agencia-macarena'), 'agencia-macarena.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'caseta-el-morichal'), 'caseta-el-morichal.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'drogueria-divino-nino'), 'drogueria-divino-nino.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'autoservicio-santandereana'), 'autoservicio-santandereana.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'el-reino-del-bunuelo'), 'el-reino-del-bunuelo.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'tacos-y-alitas-locas'), 'tacos-y-alitas-locas.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'bocados-el-alcaravan'), 'bocados-el-alcaravan.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'esencias-de-mi-tierra'), 'esencias-de-mi-tierra.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'lux-barber-studio'), 'lux-barber-studio.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'chechos-peluqueria'), 'chechos-peluqueria.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'expendio-rendon-de-carnes'), 'expendio-rendon-de-carnes.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'la-llanera'), 'la-llanera.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'licorera-tenampa'), 'licorera-tenampa.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'insumos-el-estribo'), 'insumos-el-estribo.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'la-victoria'), 'la-victoria.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'cubashot'), 'cubashot.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'licores-y-bebidas-guil'), 'licores-y-bebidas-guil.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'mercafacil-villa-la-paz'), 'mercafacil-villa-la-paz.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'perfumeria-l-p-essence'), 'perfumeria-l-p-essence.jpeg', 1),
  ((SELECT id_negocio FROM negocios WHERE slug = 'insumos-agri-logic'), 'insumos-agri-logic.jpeg', 1);

INSERT INTO negocio_telefonos (id_negocio, numero) VALUES
  ((SELECT id_negocio FROM negocios WHERE slug = 'choridorados'), '3204352221'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'en-boca-de-todos'), '3209187181'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'asadero-de-pollo'), '3107579935'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'nautico'), '3214539296'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'odontologia-mariana-barreto'), '3102382878'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'ven-y-peca'), '3206828628'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'agencia-macarena'), '3138772195'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'caseta-el-morichal'), '3112872035'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'caseta-el-morichal'), '3118106410'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'bocados-el-alcaravan'), '3118293369'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'la-llanera'), '3146802773'),
  ((SELECT id_negocio FROM negocios WHERE slug = 'insumos-agri-logic'), '3138576327');

-- =====================================================================
--  VERIFICACIÓN: debe mostrar estos números (esperados entre paréntesis)
-- =====================================================================
SELECT 'sitios' AS tabla, COUNT(*) AS filas, 11 AS esperadas FROM sitios
UNION ALL
SELECT 'tipos_servicio' AS tabla, COUNT(*) AS filas, 9 AS esperadas FROM tipos_servicio
UNION ALL
SELECT 'sitio_fotos' AS tabla, COUNT(*) AS filas, 122 AS esperadas FROM sitio_fotos
UNION ALL
SELECT 'sitio_telefonos' AS tabla, COUNT(*) AS filas, 12 AS esperadas FROM sitio_telefonos
UNION ALL
SELECT 'sitio_servicios' AS tabla, COUNT(*) AS filas, 57 AS esperadas FROM sitio_servicios
UNION ALL
SELECT 'hoteles' AS tabla, COUNT(*) AS filas, 4 AS esperadas FROM hoteles
UNION ALL
SELECT 'hotel_fotos' AS tabla, COUNT(*) AS filas, 24 AS esperadas FROM hotel_fotos
UNION ALL
SELECT 'hotel_telefonos' AS tabla, COUNT(*) AS filas, 8 AS esperadas FROM hotel_telefonos
UNION ALL
SELECT 'categorias_negocio' AS tabla, COUNT(*) AS filas, 7 AS esperadas FROM categorias_negocio
UNION ALL
SELECT 'negocios' AS tabla, COUNT(*) AS filas, 38 AS esperadas FROM negocios
UNION ALL
SELECT 'negocio_fotos' AS tabla, COUNT(*) AS filas, 38 AS esperadas FROM negocio_fotos
UNION ALL
SELECT 'negocio_telefonos' AS tabla, COUNT(*) AS filas, 12 AS esperadas FROM negocio_telefonos;
