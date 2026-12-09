CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_version();
-- comprobar que la extensión está activa

CREATE TABLE activos (
  id serial PRIMARY KEY,
  tipo text,
  posicion geography(Point, 4326)
);

CREATE TABLE zonas (
  id serial PRIMARY KEY,
  nombre text,
  area geometry(Polygon, 4326)
);

