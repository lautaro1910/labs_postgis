# Consultas básicas

## Paso 4 – Consultas básicas

### ¿Qué activos hay en cada zona?

```sql
SELECT z.nombre, count(*) FROM zonas z
JOIN activos a ON ST_Covers(z.area, a.posicion::geometry)
GROUP BY z.nombre;
```

| nombre | count |
|---|---:|
| Bariloche | 43 |
| Neuquén | 20 |

**Resultado:** 2 filas.

### Los 5 activos más cercanos al centro de Bariloche

```sql
SELECT id, tipo, round(ST_Distance(posicion, ST_MakePoint(-71.30,-41.13)::geography)) AS metros
FROM activos
ORDER BY posicion <-> ST_MakePoint(-71.30,-41.13)::geography
LIMIT 5;
```

| id | tipo | metros |
|---:|---|---:|
| 92458 | sensor | 5187 |
| 30453 | vehiculo | 9066 |
| 24770 | vehiculo | 9687 |
| 82041 | dron | 9830 |
| 5698 | sensor | 9966 |

**Resultado:** 5 filas.

### Un activo como GeoJSON

> Consulta usada en el Lab 2.

```sql
SELECT id, ST_AsGeoJSON(posicion) FROM activos LIMIT 3;
```

| id | st_asgeojson |
|---:|---|
| 1 | `{"type":"Point","coordinates":[-62.922497644,-37.563579614]}` |
| 2 | `{"type":"Point","coordinates":[-55.132351332,-33.822909806]}` |
| 3 | `{"type":"Point","coordinates":[-72.539755263,-42.479138744]}` |

**Resultado:** 3 filas.

## Paso 5 – El experimento del índice (40 min)

| Consulta | Tipo de scan esperado | Tiempo |
|---|---|---:|
| ST_DWithin sin índice | Seq Scan | 204.936 ms |
| ST_DWithin con índice | Index Scan / Bitmap Index Scan | 0.430 ms |
| ST_Distance < d con índice | Seq Scan (no lo usa) | 227.011 ms |

## Paso 6 – geometry vs. geography (10 min)

| en_grados | en_metros |
|---:|---:|
| 14.47643947937475 | 1346027.26687901 |
