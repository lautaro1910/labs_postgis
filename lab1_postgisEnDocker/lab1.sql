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



SELECT ST_Distance(ST_SetSRID(ST_MakePoint(-71.30,-41.13),4326),
                   ST_SetSRID(ST_MakePoint(-58.38,-34.60),4326)) AS en_grados,
       ST_Distance(ST_MakePoint(-71.30,-41.13)::geography,
                   ST_MakePoint(-58.38,-34.60)::geography) AS en_metros;