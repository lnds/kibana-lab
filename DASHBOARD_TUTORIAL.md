# 📊 Tutorial: Crear Dashboard de Ventas en Kibana

Tutorial paso a paso para crear un dashboard completo de ventas usando los datos de tu aplicación Shoe Store.

---

## 🎯 Objetivo

Crear un dashboard que muestre:
- Total de ventas
- Ventas por día/hora
- Tasa de conversión
- Productos más vendidos
- Rendimiento por país
- Análisis de clientes

---

## 📋 Requisitos Previos

1. ✅ Kibana corriendo: http://localhost:5601
2. ✅ Datos de telemetría generados (backend y/o frontend)
3. ✅ Tiempo suficiente para que los datos se indexen (espera 1-2 minutos después de generar tráfico)

---

## 🚀 Parte 1: Preparación - Verificar Datos

### Paso 1.1: Abrir Kibana

1. Abre tu navegador
2. Ve a: `http://localhost:5601`
3. Si pide login, usa las credenciales del `.env`:
   - Usuario: `elastic`
   - Contraseña: `pass123`

### Paso 1.2: Ir a Discover

1. Click en el menú **☰** (hamburguesa) arriba a la izquierda
2. Click en **Analytics**
3. Click en **Discover**

### Paso 1.3: Seleccionar Data View

1. En la parte superior izquierda, verás un dropdown (probablemente dice "logs-*" o similar)
2. Click en el dropdown
3. Busca y selecciona: **`traces-apm*`** o **`apm-*`**

### Paso 1.4: Ajustar Rango de Tiempo

1. En la esquina superior derecha, verás algo como "Last 15 minutes"
2. Click ahí
3. Selecciona **"Last 1 hour"** o **"Last 24 hours"**
4. Click **"Update"** o **"Refresh"**

### Paso 1.5: Verificar que hay datos

1. En la barra de búsqueda, escribe:
   ```kql
   service.name: "shoe_store"
   ```
2. Presiona **Enter**
3. Deberías ver eventos/transacciones en la tabla de abajo
4. Si no ves datos, espera 1-2 minutos más o genera más tráfico

---

## 📊 Parte 2: Crear el Dashboard

### Paso 2.1: Ir a Dashboards

1. Click en el menú **☰**
2. Click en **Analytics**
3. Click en **Dashboards**
4. Click en el botón azul **"Create dashboard"** (arriba a la derecha)

---

## 📈 Parte 3: Visualización 1 - Total de Ventas (Métrica Grande)

### Paso 3.1: Agregar Primera Visualización

1. Click en **"Create visualization"** (botón azul)
2. Se abrirá Lens (el editor de visualizaciones)

### Paso 3.2: Filtrar por Pedidos Creados

1. En la barra de búsqueda superior (donde dice "Add a filter"), escribe:
   ```kql
   service.name: "shoe_store" AND transaction.name: "OrdersController#create"
   ```
2. Esto filtrará solo las transacciones de creación de pedidos

### Paso 3.3: Configurar como Métrica

1. En el panel derecho, bajo **"Visualization type"**, debería estar seleccionado **"Metric"**
2. Si no, click en **"Metric"** (ícono con número grande)

### Paso 3.4: Configurar el Valor

1. En el panel central, verás **"Vertical axis"** o **"Primary metric"**
2. Si dice "Count of records", déjalo así (esto cuenta el número de pedidos)
3. Deberías ver un número grande mostrando el total de pedidos

### Paso 3.5: Personalizar

1. En el panel derecho, busca **"Metric subtitle"** o similar
2. Escribe: `"Total de Pedidos"`
3. Cambia el color si quieres (opcional)

### Paso 3.6: Guardar

1. Click en **"Save and return"** (arriba a la derecha)
2. La visualización aparecerá en tu dashboard

---

## 📉 Parte 4: Visualización 2 - Ventas por Tiempo (Gráfica de Línea)

### Paso 4.1: Agregar Nueva Visualización

1. En el dashboard, click en **"Create visualization"** otra vez

### Paso 4.2: Filtrar Datos

1. Usa el mismo filtro:
   ```kql
   service.name: "shoe_store" AND transaction.name: "OrdersController#create"
   ```

### Paso 4.3: Cambiar a Gráfica de Línea

1. En el panel derecho, bajo **"Visualization type"**
2. Click en **"Line"** (gráfica de línea)

### Paso 4.4: Configurar Eje X (Tiempo)

1. En el área de trabajo verás opciones para arrastrar campos
2. Busca la sección **"Horizontal axis"** o **"X-axis"**
3. Arrastra el campo **`@timestamp`** a esa sección
   - O click en el botón "+" y selecciona `@timestamp`
4. Se creará automáticamente como **"Date histogram"**
5. Configura el intervalo:
   - Click en el campo `@timestamp` que acabas de agregar
   - Cambia **"Minimum interval"** a **"1 hour"** o **"1 day"** según tu rango de tiempo

### Paso 4.5: Configurar Eje Y (Cantidad)

1. En **"Vertical axis"** o **"Y-axis"**
2. Debería estar **"Count of records"**
3. Esto contará pedidos por cada intervalo de tiempo

### Paso 4.6: Personalizar

1. Dale un título descriptivo: **"Pedidos por Hora"** o **"Tendencia de Ventas"**
2. Puedes cambiar el color de la línea en el panel derecho

### Paso 4.7: Guardar

1. Click en **"Save and return"**

---

## 🗺️ Parte 5: Visualización 3 - Ventas por País (Mapa de Calor)

### Paso 5.1: Crear Visualización de Tabla

1. Click en **"Create visualization"**
2. Usa el filtro:
   ```kql
   service.name: "shoe_store" AND transaction.name: "OrdersController#create"
   ```

### Paso 5.2: Cambiar a Tabla

1. Selecciona tipo de visualización: **"Table"** (tabla)

### Paso 5.3: Configurar Columnas

1. **Primera columna - País:**
   - Arrastra o agrega el campo **`client.geo.country_name`**
   - Si no existe, usa **`client.ip`** y luego creamos un lookup

2. **Segunda columna - Cantidad:**
   - Agrega **"Count of records"** como métrica
   - Esto contará pedidos por país

### Paso 5.4: Ordenar

1. Click en la columna de cantidad
2. Selecciona **"Sort descending"** (de mayor a menor)

### Paso 5.5: Guardar

1. Dale título: **"Ventas por País"**
2. Click en **"Save and return"**

---

## 🛒 Parte 6: Visualización 4 - Embudo de Conversión

### Paso 6.1: Crear Visualización

1. Click en **"Create visualization"**

### Paso 6.2: Cambiar a Gráfica de Barras Horizontal

1. Selecciona tipo: **"Bar horizontal"**

### Paso 6.3: Configurar Categorías del Embudo

Necesitamos contar diferentes acciones. Haremos una barra por cada paso:

1. Filtro principal:
   ```kql
   service.name: "shoe_store"
   ```

2. En **"Vertical axis"** (categorías), agrega **`transaction.name`**
   - Esto mostrará diferentes transacciones

3. En **"Horizontal axis"** (valores), usa **"Count of records"**

### Paso 6.4: Filtrar Solo Acciones Importantes

1. Click en el filtro de arriba
2. Modifica para incluir solo acciones del embudo:
   ```kql
   service.name: "shoe_store" AND (
     transaction.name: "ShoesController#index" OR
     transaction.name: "ShoesController#show" OR
     transaction.name: "CartController#add_item" OR
     transaction.name: "CartController#show" OR
     transaction.name: "OrdersController#new" OR
     transaction.name: "OrdersController#create"
   )
   ```

### Paso 6.5: Guardar

1. Título: **"Embudo de Conversión"**
2. **"Save and return"**

---

## 🎨 Parte 7: Visualización 5 - Productos Más Vistos (Gráfica de Barras)

### Paso 7.1: Crear Visualización

1. Click en **"Create visualization"**

### Paso 7.2: Filtrar por Vistas de Producto

```kql
service.name: "shoe_store" AND transaction.name: "ShoesController#show"
```

### Paso 7.3: Configurar Gráfica de Barras

1. Tipo: **"Bar vertical"**
2. **Horizontal axis**: Agrega el campo **`url.path`**
   - Esto mostrará las URLs de productos visitados
   - O usa **"Top values of url.path"**
3. **Vertical axis**: **"Count of records"**

### Paso 7.4: Limitar a Top 10

1. Click en el campo `url.path`
2. En **"Number of values"** o **"Size"**, pon **10**
3. Ordena por **"Metric: Count descending"**

### Paso 7.5: Guardar

1. Título: **"Top 10 Productos Más Vistos"**
2. **"Save and return"**

---

## ⏱️ Parte 8: Visualización 6 - Tiempo Promedio de Transacciones

### Paso 8.1: Crear Visualización

1. **"Create visualization"**

### Paso 8.2: Filtrar

```kql
service.name: "shoe_store"
```

### Paso 8.3: Configurar Métrica

1. Tipo: **"Metric"**
2. En la métrica principal:
   - Click en **"Count of records"**
   - Cámbialo a **"Average"**
   - Selecciona el campo **`transaction.duration.us`**
   - Esto calcula el tiempo promedio de transacciones

### Paso 8.4: Convertir a Milisegundos

1. Click en la métrica **"Average of transaction.duration.us"**
2. En **"Value format"** o **"Format"**, selecciona **"Number"**
3. O agrega una fórmula para dividir entre 1000 (microsegundos a ms)

### Paso 8.5: Guardar

1. Título: **"Tiempo Promedio de Respuesta"**
2. Subtítulo: **"(microsegundos)"**
3. **"Save and return"**

---

## 🎯 Parte 9: Organizar el Dashboard

### Paso 9.1: Redimensionar Visualizaciones

1. Cada panel tiene esquinas que puedes arrastrar
2. Arrastra las esquinas para hacer los paneles más grandes/pequeños
3. Sugerencia de layout:
   ```
   ┌─────────────┬─────────────┬─────────────┐
   │  Total      │  Ventas por │  Tiempo     │
   │  Ventas     │  País       │  Promedio   │
   │  (grande)   │  (tabla)    │  (métrica)  │
   ├─────────────┴─────────────┴─────────────┤
   │  Tendencia de Ventas (línea - ancho)    │
   ├─────────────┬─────────────────────────── ┤
   │  Embudo de  │  Top 10 Productos         │
   │  Conversión │  (barras)                 │
   └─────────────┴───────────────────────────┘
   ```

### Paso 9.2: Mover Paneles

1. Arrastra los paneles por su título para moverlos
2. Organízalos de forma lógica

---

## 💾 Parte 10: Guardar el Dashboard

### Paso 10.1: Dar Nombre

1. En la parte superior, verás un campo que dice **"New Dashboard"**
2. Click ahí y escribe: **"Dashboard de Ventas - Shoe Store"**

### Paso 10.2: Guardar

1. Click en el botón **"Save"** (arriba a la derecha)
2. Aparecerá un diálogo
3. Confirma el nombre: **"Dashboard de Ventas - Shoe Store"**
4. Marca las opciones:
   - ✅ **"Store time with dashboard"** (guardar rango de tiempo)
   - Puedes dejar las demás como están
5. Click en **"Save"**

---

## 🔄 Parte 11: Configurar Auto-Refresh

### Paso 11.1: Activar Actualización Automática

1. En la esquina superior derecha, junto al selector de tiempo
2. Verás un ícono de **"Auto refresh"** (⟳) o un selector
3. Click ahí
4. Selecciona un intervalo, por ejemplo:
   - **"10 seconds"** para ver cambios en tiempo real
   - **"1 minute"** para producción
5. El dashboard se actualizará automáticamente

---

## 📱 Parte 12: Agregar Filtros Interactivos

### Paso 12.1: Agregar Control de Filtro de Tiempo

Ya está disponible arriba a la derecha, pero puedes personalizarlo:

1. Click en **"Edit"** (arriba a la derecha)
2. Click en **"Controls"** (si está disponible)
3. Agrega filtros como:
   - Selector de rango de tiempo personalizado
   - Filtro por tipo de cliente
   - Filtro por país

---

## 🎉 ¡Dashboard Completo!

Tu dashboard ahora tiene:

✅ Métrica de total de ventas
✅ Gráfica de tendencia temporal
✅ Análisis geográfico
✅ Embudo de conversión
✅ Productos más populares
✅ Métricas de rendimiento

---

## 📊 KQL Útiles para Análisis Adicional

### Ventas Completadas vs Pendientes

```kql
service.name: "shoe_store" AND transaction.name: "OrdersController#show"
```

Agrupa por **`labels.order_status`** o similar

### Análisis de Errores

```kql
service.name: "shoe_store" AND error.exception: *
```

### Performance por Endpoint

```kql
service.name: "shoe_store" AND transaction.duration.us > 1000000
```
(transacciones que toman más de 1 segundo)

### Tasa de Conversión

Formula manual:
```
(Pedidos Completados / Visitas al Catálogo) * 100
```

Puedes crear esto como visualización calculada usando **"Formula"** en Lens.

---

## 🔧 Troubleshooting

### No veo datos en las visualizaciones

1. **Verifica el rango de tiempo**: Asegúrate de que incluye cuando se generó el tráfico
2. **Verifica el filtro KQL**: Asegúrate de usar `service.name: "shoe_store"`
3. **Espera unos minutos**: Los datos pueden tardar en indexarse
4. **Genera más tráfico**: Usa los scripts de generación

### Las visualizaciones están vacías

1. Click en **"Inspect"** en la visualización
2. Ve a la pestaña **"Requests"**
3. Revisa la query de Elasticsearch
4. Verifica que los campos existen en tus datos

### El dashboard se ve mal en móvil

1. Kibana es responsive, pero está optimizado para desktop
2. Usa la vista de escritorio en tu navegador móvil

---

## 📚 Próximos Pasos

1. **Agregar más visualizaciones**:
   - Gráfica de pastel para distribución de categorías
   - Mapa de calor por horas del día
   - Comparación mes a mes

2. **Crear alertas**:
   - Ve a **Stack Management → Rules and Connectors**
   - Crea alertas cuando las ventas bajen
   - Alerta cuando los errores aumenten

3. **Exportar reportes**:
   - Click en **"Share"** → **"CSV Report"** o **"PDF Report"**

4. **Crear dashboard de RUM**:
   - Repite el proceso pero usa `service.name: "shoe_store_frontend"`
   - Agrega métricas de experiencia de usuario (FCP, LCP, etc.)

---

## 🎓 Recursos Adicionales

- [Documentación oficial de Kibana](https://www.elastic.co/guide/en/kibana/current/index.html)
- [Kibana Lens Tutorial](https://www.elastic.co/guide/en/kibana/current/lens.html)
- [KQL Query Language](https://www.elastic.co/guide/en/kibana/current/kuery-query.html)

---

¡Felicidades! Ahora tienes un dashboard completo de ventas. 🎉
