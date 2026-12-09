# Lab 1 – PostGIS en Docker (jue 3, 2 h)

**Objetivo:** crear una base espacial, consultarla y ver con tus propios ojos qué hace un índice espacial.

**Lectura previa:** secciones 1.1 a 1.3.

## Paso 1 – Levantar PostGIS (10 min)

```bash
docker run -d --name postgis -e POSTGRES_PASSWORD=dev -p 5432:5432 postgis/postgis:16-3.4
docker exec -it postgis psql -U postgres
```

Tenés que ver el prompt `postgres=#`. Si el puerto `5432` está ocupado (otro PostgreSQL), usá `-p 5433:5432`.

## Paso 2 – Crear las tablas (15 min)

```sql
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
```

## Paso 3 – Cargar datos (15 min)

```sql
-- 100.000 puntos al azar dentro de un rectángulo que cubre Argentina
INSERT INTO activos (tipo, posicion)
SELECT (ARRAY['dron','vehiculo','sensor'])[1 + floor(random()*3)::int],
       ST_SetSRID(ST_MakePoint(-73 + random()*20, -55 + random()*33), 4326)::geography
FROM generate_series(1, 100000);

-- Dos zonas
INSERT INTO zonas (nombre, area) VALUES
  ('Bariloche', ST_MakeEnvelope(-71.6, -41.3, -71.0, -40.9, 4326)),
  ('Neuquén', ST_MakeEnvelope(-68.3, -39.1, -67.8, -38.8, 4326));

SELECT count(*) FROM activos;
SELECT tipo, count(*) FROM activos GROUP BY tipo;

-- 100000
-- unos 33.000 de cada tipo
```

## Paso 4 – Consultas básicas (20 min)

```sql
-- ¿Qué activos hay en cada zona?
SELECT z.nombre, count(*) FROM zonas z
JOIN activos a ON ST_Covers(z.area, a.posicion::geometry)
GROUP BY z.nombre;

-- Los 5 activos más cercanos al centro de Bariloche
SELECT id, tipo, round(ST_Distance(posicion, ST_MakePoint(-71.30,-41.13)::geography)) AS metros
FROM activos
ORDER BY posicion <-> ST_MakePoint(-71.30,-41.13)::geography
LIMIT 5;

-- Un activo como GeoJSON (lo vas a usar en el Lab 2)
SELECT id, ST_AsGeoJSON(posicion) FROM activos LIMIT 3;
```

**Guía de estudio – Entrevistas INVAP · 89/118**

## Paso 5 – El experimento del índice (40 min)

```sql
\timing on

EXPLAIN ANALYZE
SELECT count(*) FROM activos
WHERE ST_DWithin(posicion, ST_MakePoint(-71.30,-41.13)::geography, 50000);

-- Anotá: tipo de scan y "Execution Time"

CREATE INDEX activos_gix ON activos USING GIST (posicion);
ANALYZE activos;

-- Repetí exactamente el mismo EXPLAIN ANALYZE y compará

-- Ahora probá la versión "mala":
EXPLAIN ANALYZE
SELECT count(*) FROM activos
WHERE ST_Distance(posicion, ST_MakePoint(-71.30,-41.13)::geography) < 50000;
```

| Consulta | Tipo de scan esperado | Tu tiempo |
|---|---|---|
| ST_DWithin sin índice | Seq Scan | _______ ms |
| ST_DWithin con índice | Index Scan / Bitmap Index Scan | _______ ms |
| ST_Distance < d con índice | Seq Scan (no lo usa) | _______ ms |

## Paso 6 – geometry vs. geography (10 min)

```sql
SELECT ST_Distance(ST_SetSRID(ST_MakePoint(-71.30,-41.13),4326),
                   ST_SetSRID(ST_MakePoint(-58.38,-34.60),4326)) AS en_grados,
       ST_Distance(ST_MakePoint(-71.30,-41.13)::geography,
                   ST_MakePoint(-58.38,-34.60)::geography) AS en_metros;
```

## Paso 7 – Guardar el trabajo (10 min)

1. Copiá todo el SQL que escribiste a `labs/01-postgis/lab.sql`.
2. Copiá la parte de creación de tablas a `db/init.sql`.
3. Hacé commit.

### Salió bien si…

Podés mostrar la diferencia de tiempo con y sin índice, explicar por qué `ST_Distance < d` no usa el índice y por qué la distancia en grados no sirve.

### Problemas comunes

- `"could not open extension control file postgis"`: estás en una imagen de PostgreSQL sin PostGIS; usá `postgis/postgis`.
- `"function st_makepoint does not exist"`: faltó `CREATE EXTENSION postgis` en esa base.
- Tiempos parecidos con y sin índice: faltó `ANALYZE activos` o hay pocos datos.

Para apagar y volver otro día:

```bash
docker stop postgis
docker start postgis
```