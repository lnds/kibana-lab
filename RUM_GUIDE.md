# Guía de Real User Monitoring (RUM)

Esta aplicación incluye RUM completo para monitorear la experiencia del usuario desde el navegador.

## ¿Qué es RUM?

RUM (Real User Monitoring) captura datos de rendimiento y experiencia de usuario directamente desde el navegador de los usuarios reales, incluyendo:

- **Tiempos de carga de página** (Page Load)
- **Interacciones del usuario** (Clicks, navegación)
- **Errores de JavaScript**
- **Llamadas AJAX/Fetch**
- **Métricas de rendimiento** (FCP, LCP, FID, CLS)
- **Contexto del usuario** (ID de sesión, carrito)

## Métricas Capturadas

### 1. Métricas Automáticas

El agente RUM captura automáticamente:

- **Page Load**: Tiempo total de carga de página
- **DOMContentLoaded**: Tiempo hasta que el DOM está listo
- **First Contentful Paint (FCP)**: Primer contenido visible
- **Largest Contentful Paint (LCP)**: Elemento más grande visible
- **First Input Delay (FID)**: Tiempo de respuesta a primera interacción
- **Cumulative Layout Shift (CLS)**: Estabilidad visual

### 2. Eventos Personalizados Rastreados

#### Catálogo de Zapatos (`/`)
- `add-to-cart-click`: Click en "Agregar al Carrito"
  - Contexto: `shoe_id`, `action: 'add_to_cart'`
- `view-shoe-details`: Click en "Ver Detalles"
  - Contexto: `action: 'view_details'`

#### Detalles de Zapato (`/shoes/:id`)
- `add-to-cart-click`: Agregar zapato al carrito
- `view-cart`: Click en "Ver Carrito"

#### Carrito (`/cart`)
- **Transacción**: `cart-view`
- **Contexto personalizado**:
  - `cart_items_count`: Número de items
  - `cart_total`: Total del carrito
  - `unique_products`: Productos únicos
- **Eventos**:
  - `cart-update-quantity`: Actualizar cantidad
  - `cart-remove-item`: Eliminar item
  - `cart-clear`: Vaciar carrito
  - `proceed-to-checkout`: Ir al checkout
    - Contexto: `cart_total`, `items_count`

#### Formulario de Pedido (`/orders/new`)
- **Transacción**: `checkout-form`
- **Contexto**: `page_type: 'checkout'`, `step: 'order_form'`
- **Eventos**:
  - `form-field-focus`: Focus en campo
    - Contexto: `field`, `form: 'order'`
  - `form-field-filled`: Campo completado
  - `order-submit`: Envío del formulario
    - Contexto: `order_total`

#### Confirmación de Pedido (`/orders/:id`)
- **Transacción**: `order-confirmation`
- **Contexto de conversión**:
  - `order_id`: ID del pedido
  - `order_total`: Monto total
  - `order_status`: Estado
  - `conversion: true`
- **Evento**: `order-completed` (marcado como conversión)

### 3. Contexto Global del Usuario

En todas las páginas, el agente RUM envía:
```javascript
{
  id: '<session_id>',           // ID único de sesión
  username: 'guest',            // Tipo de usuario
  cart_items: <número>,         // Items en carrito
  cart_total: <monto>,          // Total del carrito
  tags: {
    application: 'shoe_store',
    platform: 'web'
  }
}
```

## Cómo Ver los Datos RUM en Kibana

### 1. Acceder a APM

1. Abre Kibana: http://localhost:5601
2. Ve a **☰ → Observability → APM**
3. Deberías ver dos servicios:
   - `shoe_store` (Backend Rails)
   - `shoe_store_frontend` (Frontend RUM)

### 2. Explorar Datos del Frontend

Click en `shoe_store_frontend` para ver:

#### **Overview**
- **Throughput**: Número de transacciones por minuto
- **Latency**: P50, P95, P99 de tiempos de respuesta
- **Error Rate**: Porcentaje de errores

#### **Transactions**
Aquí verás todas las transacciones capturadas:
- `page-load` (carga inicial de páginas)
- `route-change` (navegación SPA)
- `cart-view`
- `checkout-form`
- `order-confirmation`

Para cada transacción puedes ver:
- **Timeline**: Breakdown visual del tiempo
- **Metadata**: Contexto personalizado
- **Spans**: Eventos dentro de la transacción

#### **Errors**
Errores de JavaScript capturados automáticamente con:
- Stack trace completo
- Contexto del usuario
- URL donde ocurrió

#### **Metrics**
- **Page Load Metrics**: FCP, LCP, FID, CLS
- **Browser Metrics**: Uso de memoria, CPU
- **User Experience Score**: Apdex score

### 3. Crear Dashboards Personalizados

#### Dashboard de Conversión

1. Ve a **Analytics → Dashboard**
2. Crea nuevo dashboard
3. Agrega visualizaciones:

**Embudo de Conversión**:
```
1. Visitas a catálogo (page-load)
2. Ver detalles (view-shoe-details)
3. Agregar al carrito (add-to-cart-click)
4. Ver carrito (cart-view)
5. Checkout (checkout-form)
6. Conversión (order-completed)
```

**Total de Ventas RUM**:
```
Filtro: event.action: "order-completed"
Aggregation: sum(labels.order_value)
```

**Carrito Promedio**:
```
Filtro: transaction.type: "cart-view"
Aggregation: avg(context.custom.cart_total)
```

### 4. Alertas Útiles

Puedes crear alertas para:

- **Error Rate Alto**: Si errores > 5% en 5 minutos
- **Page Load Lento**: Si LCP > 2.5s
- **Abandonos de Carrito**: Si cart-view sin order-completed
- **Conversión Baja**: Si conversiones/día < umbral

## Análisis Avanzado

### Segmentación de Usuarios

Filtra por:
- **user.id**: Ver sesiones individuales
- **labels.action**: Tipo de acción específica
- **context.custom.cart_items**: Usuarios con X items en carrito

### Análisis de Performance

Compara tiempos de carga por:
- **Tipo de página**: Catálogo vs Detalles vs Carrito
- **Hora del día**: Picos de tráfico
- **Navegador/OS**: Problemas específicos de plataforma

### Journey Mapping

Sigue el viaje completo de un usuario:
1. Busca por `user.id` en APM
2. Ve a **Trace sample**
3. Verás todas las transacciones de esa sesión en orden cronológico

## Eventos de Negocio Clave

### Conversiones
```
Event: order-completed
Type: conversion
Labels:
  - conversion: true
  - order_value: <monto>
  - order_id: <id>
```

### Agregar al Carrito
```
Event: add-to-cart-click
Labels:
  - shoe_id: <id>
  - action: add_to_cart
```

### Abandonos
Puedes detectar abandonos comparando:
- `cart-view` sin `proceed-to-checkout`
- `checkout-form` sin `order-completed`

## Troubleshooting

### No veo datos RUM en Kibana

1. **Verifica APM Server**:
   ```bash
   docker compose logs apm-server
   ```
   Deberías ver logs de datos RUM llegando

2. **Verifica en el navegador**:
   - Abre DevTools → Console
   - Busca errores del agente RUM
   - Ve a Network → Filtra por "intake/v2/rum"
   - Deberías ver requests POST con status 202

3. **Verifica configuración CORS**:
   El APM Server debe permitir requests desde localhost:3000

### Los eventos no aparecen

1. Espera 10-30 segundos después de la interacción
2. Refresca Kibana
3. Verifica que el rango de tiempo incluya "Now"

### Errores CORS

Si ves errores CORS en la consola:
```
Access to XMLHttpRequest at 'http://localhost:8200/intake/v2/rum/events'
from origin 'http://localhost:3000' has been blocked by CORS policy
```

Verifica que `apm-server.yml` tenga:
```yaml
rum:
  enabled: true
  allow_origins: ['*']
  allow_headers: ['*']
```

## Mejores Prácticas

1. **No sobrecargues con eventos**: Solo trackea acciones importantes
2. **Usa contexto significativo**: Agrega datos útiles para análisis
3. **Marca conversiones claramente**: Usa labels consistentes
4. **Filtra datos sensibles**: No envíes información personal
5. **Monitorea el volumen**: RUM puede generar muchos datos

## Costo de RUM

RUM genera más datos que APM backend:
- 1 pageview = ~1-5 KB de datos
- 1 interacción = ~0.5-2 KB de datos

Para 1000 usuarios/día con 10 pageviews cada uno:
- ~10,000 transacciones
- ~50-100 MB de datos/día

## Próximos Pasos

1. **Crear dashboards de negocio**
2. **Configurar alertas**
3. **Analizar embudos de conversión**
4. **Optimizar páginas lentas**
5. **Reducir errores de JavaScript**

## Referencias

- [Elastic APM RUM Documentation](https://www.elastic.co/guide/en/apm/agent/rum-js/current/index.html)
- [Web Vitals](https://web.dev/vitals/)
- [APM Server RUM Configuration](https://www.elastic.co/guide/en/apm/server/current/configuration-rum.html)
