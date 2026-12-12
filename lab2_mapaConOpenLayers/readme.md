# Lab 2 – Mapa interactivo con OpenLayers

Proyecto práctico para aprender los fundamentos de mapas web con **OpenLayers 9**: capas base, datos vectoriales GeoJSON, servicios WMS, proyecciones (`EPSG:4326` vs `EPSG:3857`) y actualización de geometrías en tiempo real.

## Cómo ejecutarlo

Desde esta carpeta, levantar un servidor HTTP local (en un puerto libre, ej. `8001`):

```bash
python3 -m http.server 8001
```

Luego abrir `http://localhost:8001` en el navegador.

---

## Qué se implementó

### 1. Mapa base y capa vectorial (`datos.geojson`)
- Mapa centrado en **San Carlos de Bariloche** (`[-71.30, -41.13]`, zoom `10`) usando **OpenStreetMap** (`ol.source.OSM`) como capa base.
- Carga de [`datos.geojson`](./datos.geojson) mediante `ol.source.Vector` y `ol.format.GeoJSON`: OpenLayers lee las coordenadas en **EPSG:4326** (longitud/latitud) y las reproyecta automáticamente a **EPSG:3857** (Web Mercator) para mostrarlas en la vista.
- Estilizado dinámico según tipo de geometría y propiedad `tipo` (`dron`, `vehiculo`, `sensor`, `place` y el polígono `Zona Bariloche`).
- Interacción por clic (`singleclick` + `map.forEachFeatureAtPixel`) para inspeccionar las propiedades del objeto seleccionado.

**Estado inicial (polígono + 3 puntos):**

![Mapa inicial con polígono y 3 puntos](./Screenshot%20From%202026-12-10%2008-45-38.png)

**Agregado de nuevo punto (`INVAP`, `tipo: "place"`) y ajuste de estilos:**

![Mapa con punto INVAP agregado](./Screenshot%20From%202026-12-10%2009-57-32.png)

---

### 2. Capa WMS pública (`ol.source.TileWMS`)
- Se incorporó una capa `ol.layer.Tile` con `ol.source.TileWMS` conectada al GeoServer público del **IGN Argentina**:
  - **URL:** `https://wms.ign.gob.ar/geoserver/ows`
  - **Parámetros:** `LAYERS: 'ign:provincia'`, `TILED: true`
  - **Orden de capas:** ubicada entre el mapa base (OSM) y la capa vectorial para no tapar los objetos interactivos.

#### ¿Qué viaja por la red en WMS vs. GeoJSON?
- **Request (cliente → servidor):** OpenLayers divide el viewport en una grilla de teselas (*tiles*) y dispara múltiples `GET` con `REQUEST=GetMap`, indicando la capa (`LAYERS`), el recorte exacto (`BBOX`) en la proyección del mapa (`CRS=EPSG:3857`), tamaño en píxeles (`WIDTH` / `HEIGHT`) y formato (`FORMAT=image/png`, `TRANSPARENT=true`).
- **Response (servidor → cliente):** GeoServer renderiza los datos del lado del servidor y devuelve **imágenes PNG raster** ya pintadas.
- **Diferencia clave con GeoJSON:** en `datos.geojson` viajan las geometrías y atributos crudos y el navegador dibuja los vectores (lo que permite cambiar estilos en vivo y consultar features con `forEachFeatureAtPixel`). En `WMS` solo viajan píxeles renderizados en servidor, ideal para capas muy pesadas donde descargar toda la geometría al cliente sería inviable.

---

### 3. Simulación en tiempo real (`setInterval` + `setGeometry`)
- Se agregó el botón **Mover dron** (`#mover`) que inicia o pausa (`setInterval` / `clearInterval`) el desplazamiento del feature `DRON-1` **0,01° hacia el este cada segundo**.
- **Detalle clave de proyecciones:** como la geometría en el mapa está en `EPSG:3857` (metros), sumar `0.01` directo movería el dron apenas 1 cm. Para moverlo en grados:
  1. Se convierten las coordenadas actuales a grados con `ol.proj.toLonLat(...)`.
  2. Se suma `0.01` a la longitud (`lonLat[0]`).
  3. Se reproyecta a `EPSG:3857` con `ol.proj.fromLonLat(...)` y se actualiza el feature con `dron.setGeometry(new ol.geom.Point(...))`.
- Se guarda el ID del `intervalo` para evitar superponer múltiples intervalos al hacer clic repetidas veces, funcionando como botón *Iniciar / Pausar*.
