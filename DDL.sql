CREATE DATABASE IF NOT EXISTS tfi_bd;
USE tfi_bd;

CREATE TABLE jugadores (
  id_jugador    INT AUTO_INCREMENT NOT NULL,
  correo        VARCHAR(100) NOT NULL UNIQUE,
  nom_usuario   VARCHAR(50)  NOT NULL UNIQUE,
  clave_usuario VARCHAR(50)  NOT NULL,
  fecha_nac     DATE NOT NULL,
  nombre        VARCHAR(50)  NOT NULL,
  apellido      VARCHAR(50)  NOT NULL,
  pais          VARCHAR(30) NOT NULL,
  fecha_reg     DATE NOT NULL,
  PRIMARY KEY (id_jugador),
  CONSTRAINT chk_jugadores_correo CHECK (correo LIKE '%_@_%._%'),
  CONSTRAINT chk_jugadores_fechas CHECK (fecha_reg >= fecha_nac)
);

CREATE TABLE videojuegos (
  id_videojuego     INT AUTO_INCREMENT NOT NULL,
  nombre            VARCHAR(50) NOT NULL UNIQUE,
  genero            VARCHAR(50) NOT NULL,
  desarrollador     VARCHAR(50) NOT NULL,
  descripcion       VARCHAR(200) NOT NULL,
  fecha_lanzamiento DATE NOT NULL,
  PRIMARY KEY (id_videojuego)
);

CREATE TABLE equipos (
  id_equipo      INT AUTO_INCREMENT NOT NULL,
  id_videojuego  INT NOT NULL,
  nombre         VARCHAR(50)  NOT NULL,
  fecha_creacion DATE         NOT NULL,
  descripcion    VARCHAR(200) NOT NULL,
  estado         VARCHAR(50)  NOT NULL,
  nivel          VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id_equipo),
  FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego),
  UNIQUE (id_videojuego, nombre),
  CONSTRAINT chk_equipos_estado CHECK (estado IN ('Activo', 'Inactivo')),
  CONSTRAINT chk_equipos_nivel  CHECK (nivel IN ('Amateur', 'Intermedio', 'Semiprofesional', 'Profesional'))
);

CREATE TABLE torneos (
  id_torneo       INT AUTO_INCREMENT NOT NULL,
  nombre          VARCHAR(50) NOT NULL,
  fecha_ini       DATE        NOT NULL,
  id_videojuego   INT NOT NULL,
  estado          VARCHAR(50) NOT NULL,
  cantmax_equipos INT NOT NULL,
  fecha_est       DATE        NOT NULL,
  fecha_fin       DATE,
  PRIMARY KEY (id_torneo),
  FOREIGN KEY (id_videojuego) REFERENCES videojuegos(id_videojuego),
  UNIQUE (nombre, fecha_ini),
  CONSTRAINT chk_torneos_estado  CHECK (estado IN ('Programado', 'En Curso', 'Finalizado','Cancelado')),
  CONSTRAINT chk_torneos_cantmax CHECK (cantmax_equipos >= 2),
  CONSTRAINT chk_torneos_fechas  CHECK (fecha_est >= fecha_ini AND (fecha_fin IS NULL OR fecha_fin >= fecha_ini))
);

CREATE TABLE rondas (
  id_torneo   INT,
  num_orden   INT,
  descripcion VARCHAR(200) NOT NULL,
  PRIMARY KEY (id_torneo, num_orden),
  FOREIGN KEY (id_torneo) REFERENCES torneos(id_torneo),
  CONSTRAINT chk_rondas_orden CHECK (num_orden >= 1)
);

CREATE TABLE partidas (
  id_partida          INT AUTO_INCREMENT NOT NULL,
  fecha_prog          DATE NOT NULL,
  hora_prog           TIME NOT NULL,
  estado              VARCHAR(20) NOT NULL,
  hora_realizacion    TIME,
  fecha_realizacion   DATE,
  id_partidaclasifica INT,
  id_torneo           INT NOT NULL,
  num_orden           INT NOT NULL,
  PRIMARY KEY (id_partida),
  FOREIGN KEY (id_partidaclasifica) REFERENCES partidas(id_partida),
  FOREIGN KEY (id_torneo, num_orden) REFERENCES rondas(id_torneo, num_orden),
  CONSTRAINT chk_partidas_estado        CHECK (estado IN ('Programada', 'En Juego', 'Finalizada', 'Cancelada', 'Suspendida')),
  CONSTRAINT chk_partidas_fechas        CHECK (fecha_realizacion IS NULL OR fecha_realizacion >= fecha_prog)
);

CREATE TABLE jugadores_equipos (
  id_jugador   INT,
  id_equipo    INT,
  fecha_fin    DATE,
  fecha_inicio DATE,
  capitan      BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id_jugador, id_equipo, fecha_inicio),
  FOREIGN KEY (id_jugador) REFERENCES jugadores(id_jugador),
  FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo),
  CONSTRAINT chk_je_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

CREATE TABLE inscripciones (
  id_equipo         INT,
  id_torneo         INT,
  fecha_inscripcion DATE NOT NULL,
  estado            VARCHAR(50) NOT NULL,
  PRIMARY KEY (id_equipo, id_torneo),
  FOREIGN KEY (id_torneo) REFERENCES torneos(id_torneo),
  FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo),
  CONSTRAINT chk_inscripciones_estado CHECK (estado IS NULL OR estado IN ('Pendiente', 'Confirmada', 'Rechazada', 'Baja'))
);

CREATE TABLE resultados_partida (
  id_equipo     INT,
  id_partida    INT,
  paso_ronda    BOOLEAN NULL,
  ptje_obtenido INT,
  PRIMARY KEY (id_equipo, id_partida),
  FOREIGN KEY (id_equipo)  REFERENCES equipos(id_equipo),
  FOREIGN KEY (id_partida) REFERENCES partidas(id_partida),
  CONSTRAINT chk_resultados_puntaje CHECK (ptje_obtenido IS NULL OR ptje_obtenido >= 0)
);