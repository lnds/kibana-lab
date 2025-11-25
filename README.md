# Kibana Lab - Tienda de Zapatos con Telemetría

Este proyecto incluye una aplicación Ruby on Rails de una tienda de zapatos integrada con Elasticsearch, Kibana y APM para monitoreo y telemetría.

## Componentes

- **Elasticsearch Cluster**: 3 nodos (es01, es02, es03)
- **Kibana**: Interfaz web para visualización
- **APM Server**: Servidor de monitoreo de rendimiento de aplicaciones
- **PostgreSQL**: Base de datos para la aplicación Rails
- **Shoe Store**: Aplicación Rails de tienda de zapatos

## Requisitos

- Docker
- Docker Compose

## Inicio Rápido

### 1. Primero, si ya intentaste levantar los servicios antes, limpia el estado anterior

```bash
docker-compose down -v
```

### 2. Levantar todos los servicios

```bash
docker-compose up -d
```

Este comando levantará todos los servicios en el siguiente orden:

1. Setup (configuración de certificados)
2. Elasticsearch (es01, es02, es03)
3. Kibana
4. APM Server
5. PostgreSQL
6. Aplicación Rails (Shoe Store)

**IMPORTANTE**: La primera vez puede tardar 5-10 minutos en iniciar todos los servicios. Puedes ver el progreso con:

```bash
docker-compose logs -f
```

### 3. Verificar que todos los servicios estén corriendo

```bash
docker-compose ps
```

Deberías ver todos los servicios en estado "running" y "healthy".

### 4. Acceder a los servicios

- **Aplicación Rails**: <http://localhost:3000>
- **Kibana**: <http://localhost:5601>
- **Elasticsearch**: <https://localhost:9200>
- **APM Server**: <http://localhost:8200>

### 5. Credenciales

Configuradas en el archivo `.env` (si lo copias de env.sample son estos valores):

- Usuario Elasticsearch: `elastic`
- Contraseña Elasticsearch: `pass123`
- Usuario Kibana: `kibana_system`
- Contraseña Kibana: `pass123`

## Telemetría y Monitoreo

### Backend APM (Rails)

La aplicación Rails está configurada con Elastic APM que envía automáticamente:

- **Transacciones HTTP**: Todas las peticiones a los controladores
- **Queries de Base de Datos**: Rendimiento de consultas PostgreSQL
- **Errores**: Excepciones y errores capturados
- **Contexto Personalizado**: Información específica de cada transacción

### Frontend RUM (Real User Monitoring)

El navegador envía automáticamente métricas de experiencia de usuario:

- **Page Load Metrics**: Tiempos de carga, FCP, LCP, FID, CLS
- **User Interactions**: Clicks en botones, navegación, eventos del carrito
- **JavaScript Errors**: Errores capturados automáticamente con stack traces
- **AJAX Calls**: Tiempos de respuesta de peticiones fetch/xhr
- **User Context**: Sesión, items en carrito, acciones realizadas
- **Business Metrics**: Conversiones, abandonos de carrito, funnel de compra

**Eventos RUM rastreados**:

- Agregar al carrito
- Ver detalles de zapato
- Actualizar cantidad en carrito
- Eliminar del carrito
- Proceder al checkout
- Completar pedido (conversión)

Ver guía completa en: [RUM_GUIDE.md](RUM_GUIDE.md)

### Eventos de Telemetría en la Aplicación

1. **Listado de Zapatos** (`GET /shoes`)
   - Registra el número de zapatos en el catálogo
   - Mide el tiempo de carga de datos

2. **Ver Detalle de Zapato** (`GET /shoes/:id`)
   - Registra el ID y nombre del zapato
   - Captura errores si el zapato no existe

3. **Crear Pedido** (`POST /orders`)
   - Registra el email del cliente
   - Envía mensaje personalizado al crear un pedido

### Ver Telemetría en Kibana

1. Accede a Kibana en <http://localhost:5601>
2. Ve a **Observability** → **APM**
3. Verás dos servicios:
   - **`shoe_store`**: Backend Rails (server-side)
   - **`shoe_store_frontend`**: Frontend RUM (browser-side)

#### Backend (shoe_store)

- **Transactions**: Rendimiento de endpoints Rails
- **Errors**: Excepciones del servidor
- **Metrics**: Uso de memoria, CPU, etc.
- **Service Map**: Visualización de dependencias

#### Frontend (shoe_store_frontend)

- **Page Load Metrics**: FCP, LCP, FID, CLS
- **User Interactions**: Clicks, navegación, eventos
- **JavaScript Errors**: Errores del navegador
- **Conversions**: Pedidos completados, ventas
- **User Journey**: Seguimiento de sesiones completas

**Nota**: Los datos RUM aparecen en Kibana 10-30 segundos después de la interacción del usuario.

## Datos de Prueba

La aplicación incluye datos de prueba (seeds) que se cargan automáticamente:

- **4 Categorías**: Deportivos, Casuales, Formales, Botas
- **16 Zapatos**: 4 zapatos por categoría con diferentes marcas
- **3 Pedidos**: Pedidos de ejemplo con diferentes estados

## Comandos Útiles

### Ver logs de un servicio específico

```bash
# Rails
docker-compose logs -f shoe_store

# Kibana
docker-compose logs -f kibana

# APM Server
docker-compose logs -f apm-server

# PostgreSQL
docker-compose logs -f postgres
```

### Reiniciar un servicio

```bash
docker-compose restart shoe_store
```

### Acceder al contenedor de Rails

```bash
docker-compose exec shoe_store bash
```

### Ejecutar comandos Rails

```bash
# Consola Rails
docker-compose exec shoe_store bundle exec rails console

# Migraciones
docker-compose exec shoe_store bundle exec rails db:migrate

# Recargar seeds
docker-compose exec shoe_store bundle exec rails db:seed
```

### Detener todos los servicios

```bash
docker-compose down
```

### Limpiar todo (incluyendo volúmenes)

```bash
docker-compose down -v
```

## Estructura de la Aplicación Rails

```
shoe_store/
├── app/
│   ├── controllers/
│   │   ├── shoes_controller.rb      # Catálogo de zapatos
│   │   └── orders_controller.rb     # Gestión de pedidos
│   ├── models/
│   │   ├── category.rb              # Categorías de zapatos
│   │   ├── shoe.rb                  # Modelo de zapato
│   │   └── order.rb                 # Modelo de pedido
│   └── views/
│       ├── shoes/                   # Vistas del catálogo
│       └── orders/                  # Vistas de pedidos
├── config/
│   ├── database.yml                 # Configuración PostgreSQL
│   └── initializers/
│       └── elastic_apm.rb           # Configuración APM
└── db/
    ├── migrate/                     # Migraciones
    └── seeds.rb                     # Datos de prueba
```

## Troubleshooting

### Si los servicios fallan al iniciar

1. **Primero detén todo y limpia**:

   ```bash
   docker-compose down -v
   ```

2. **Verifica que los archivos necesarios existan**:
   - `docker-compose.yml`
   - `.env`
   - `apm-server.yml`
   - `shoe_store/` (directorio)

3. **Vuelve a levantar los servicios**:

   ```bash
   docker-compose up -d
   ```

4. **Monitorea los logs**:

   ```bash
   docker-compose logs -f
   ```

### La aplicación Rails no inicia

1. Verifica que PostgreSQL esté corriendo:

   ```bash
   docker-compose ps postgres
   ```

2. Revisa los logs:

   ```bash
   docker-compose logs shoe_store
   ```

3. Si dice que la base de datos no existe, conéctate y créala manualmente:

   ```bash
   docker-compose exec postgres psql -U shoe_store -d postgres -c "CREATE DATABASE shoe_store_development;"
   docker-compose restart shoe_store
   ```

### APM Server falla con "unknown command"

Este error ya está corregido. Si lo ves:

1. Verifica que existe el archivo `apm-server.yml` en el directorio raíz
2. Ejecuta `docker-compose down -v` y vuelve a levantar los servicios

### No veo telemetría en Kibana

1. Verifica que APM Server esté corriendo:

   ```bash
   docker-compose ps apm-server
   ```

2. Genera tráfico visitando la aplicación en <http://localhost:3000>

3. Espera 30-60 segundos (APM necesita tiempo para procesar)

4. En Kibana, ve a **Observability** → **APM** → **Services**

### Error de conexión a Elasticsearch

1. Verifica que los 3 nodos estén saludables:

   ```bash
   docker-compose ps es01 es02 es03
   ```

2. Los servicios pueden tardar 5-10 minutos en iniciar la primera vez

3. Si algún nodo está "unhealthy", revisa los logs:

   ```bash
   docker-compose logs es01
   ```

### Error "invalid_index_template_exception" en Kibana

Este es un warning conocido de Kibana 9.x con synthetics. Puedes ignorarlo, no afecta el funcionamiento de APM.

## Desarrollo

Para hacer cambios en la aplicación Rails:

1. Edita los archivos en `shoe_store/`
2. Los cambios se reflejan automáticamente (el volumen está montado)
3. Si cambias el Gemfile, reconstruye:

   ```bash
   docker-compose build shoe_store
   docker-compose up -d shoe_store
   ```

## Stack Versions

- Ruby: 3.2.0
- Rails: 7.1.x
- PostgreSQL: 15
- Elasticsearch: 9.2.0
- Kibana: 9.2.0
- APM Server: 9.2.0
