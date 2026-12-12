# Laboratorios GIS – PostGIS y Mapas Web

Colección de laboratorios prácticos enfocados en aprender y afianzar fundamentos de **sistemas de información geográfica (GIS)** aplicados al desarrollo de software: bases de datos espaciales con **PostGIS**, visualización e interactividad en la web con **OpenLayers**, servicios estándar (**WMS** / **GeoJSON**), proyecciones y datos en tiempo real.

Cada carpeta contiene un laboratorio autocontenido con su código, consignas y notas de resultados.

---

## Laboratorios

| # | Laboratorio | Tecnologías y conceptos clave | Documentación |
|---|---|---|---|
| **1** | **PostGIS en Docker** | PostgreSQL + PostGIS en Docker, tipos espaciales (`geography`), consultas de proximidad (`ST_DWithin` vs `ST_Distance`), índices espaciales (**GiST**) y análisis de rendimiento con `EXPLAIN ANALYZE`. | [Consigna y notas](./lab1_postgisEnDocker/lab_1_postGIS_en_docker.md) · [Resultados](./lab1_postgisEnDocker/results.md) |
| **2** | **Mapa con OpenLayers** | OpenLayers 9, mapa base OSM, capa vectorial (`GeoJSON`), estilos dinámicos, inspección por clic, capa raster pública **WMS** (GeoServer IGN), proyecciones (`EPSG:4326` vs `EPSG:3857`) y movimiento en tiempo real (`setInterval` + `setGeometry`). | [README](./lab2_mapaConOpenLayers/readme.md) |

