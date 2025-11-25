#!/usr/bin/env node

/**
 * Generador de Tráfico RUM (Real User Monitoring)
 * Usa Puppeteer para simular usuarios reales navegando la aplicación
 * Esto genera telemetría de frontend que aparecerá en Kibana como "shoe_store_frontend"
 */

const puppeteer = require('puppeteer');

const BASE_URL = 'http://localhost:3000';
const COLORS = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  magenta: '\x1b[35m',
  cyan: '\x1b[36m',
};

function log(user, emoji, message) {
  const color = [COLORS.green, COLORS.yellow, COLORS.blue, COLORS.magenta, COLORS.cyan][user % 5];
  console.log(`${color}[Usuario ${user}] ${emoji} ${message}${COLORS.reset}`);
}

function randomPause(min = 500, max = 2000) {
  return new Promise(resolve => {
    const delay = Math.floor(Math.random() * (max - min + 1)) + min;
    setTimeout(resolve, delay);
  });
}

async function simulateUser(userNum, headless = true) {
  let browser;

  try {
    log(userNum, '🚀', 'Iniciando navegador...');

    browser = await puppeteer.launch({
      headless: headless,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
        '--disable-web-security',
      ]
    });

    const page = await browser.newPage();

    // Configurar viewport
    await page.setViewport({ width: 1366, height: 768 });

    // Escuchar errores de consola
    page.on('console', msg => {
      if (msg.type() === 'error') {
        log(userNum, '❌', `Console Error: ${msg.text()}`);
      } else if (msg.text().includes('APM')) {
        log(userNum, '📊', `APM: ${msg.text()}`);
      }
    });

    // Escuchar requests a APM
    page.on('response', response => {
      const url = response.url();
      if (url.includes('intake/v2/rum/events')) {
        log(userNum, '📤', `RUM data sent: ${response.status()}`);
      }
    });

    // 1. Visitar homepage
    log(userNum, '🏠', 'Visitando página principal...');
    await page.goto(BASE_URL, { waitUntil: 'networkidle2', timeout: 30000 });
    await randomPause(1000, 2000);

    // Verificar que APM RUM se cargó
    const apmLoaded = await page.evaluate(() => {
      return typeof elasticApm !== 'undefined' && elasticApm.isActive();
    });

    if (apmLoaded) {
      log(userNum, '✅', 'Agente RUM cargado y activo!');
    } else {
      log(userNum, '⚠️', 'Agente RUM NO detectado');
    }

    // 2. Ir al catálogo de zapatos
    log(userNum, '👟', 'Navegando al catálogo...');
    await page.click('a[href="/shoes"]');
    await page.waitForNavigation({ waitUntil: 'networkidle2' });
    await randomPause(1000, 2000);

    // 3. Ver detalles de 2-4 zapatos aleatorios
    const numViews = Math.floor(Math.random() * 3) + 2;
    log(userNum, '👀', `Viendo ${numViews} zapatos...`);

    for (let i = 0; i < numViews; i++) {
      const shoeLinks = await page.$$('a[href*="/shoes/"]');
      if (shoeLinks.length > 0) {
        const randomIndex = Math.floor(Math.random() * shoeLinks.length);
        await shoeLinks[randomIndex].click();
        await page.waitForNavigation({ waitUntil: 'networkidle2' });

        const shoeId = await page.url().match(/\/shoes\/(\d+)/)?.[1];
        log(userNum, '🔍', `Viendo detalles del zapato #${shoeId}`);

        await randomPause(800, 1500);

        // Volver al catálogo
        await page.click('a[href="/shoes"]');
        await page.waitForNavigation({ waitUntil: 'networkidle2' });
        await randomPause(500, 1000);
      }
    }

    // 4. 70% de probabilidad de agregar al carrito
    if (Math.random() < 0.7) {
      const numItems = Math.floor(Math.random() * 3) + 1;
      log(userNum, '🛒', `Agregando ${numItems} items al carrito...`);

      for (let i = 0; i < numItems; i++) {
        // Ir a un zapato aleatorio
        const shoeLinks = await page.$$('a[href*="/shoes/"]');
        if (shoeLinks.length > 0) {
          const randomIndex = Math.floor(Math.random() * shoeLinks.length);
          await shoeLinks[randomIndex].click();
          await page.waitForNavigation({ waitUntil: 'networkidle2' });

          // Agregar al carrito
          const addButton = await page.$('form[action*="cart/add"] button, form[action*="cart/add"] input[type="submit"]');
          if (addButton) {
            await addButton.click();
            await page.waitForNavigation({ waitUntil: 'networkidle2' });
            log(userNum, '✅', 'Item agregado al carrito');
            await randomPause(500, 1000);

            // Volver al catálogo
            await page.click('a[href="/shoes"]');
            await page.waitForNavigation({ waitUntil: 'networkidle2' });
          }
        }
      }

      // 5. Ver carrito
      log(userNum, '🛒', 'Viendo carrito...');
      await page.click('a[href="/cart"]');
      await page.waitForNavigation({ waitUntil: 'networkidle2' });
      await randomPause(1500, 2500);

      // 6. 60% de probabilidad de completar pedido
      if (Math.random() < 0.6) {
        log(userNum, '💳', 'Procediendo al checkout...');
        await page.click('a[href="/orders/new"]');
        await page.waitForNavigation({ waitUntil: 'networkidle2' });
        await randomPause(1000, 2000);

        // Llenar formulario
        const names = ['Juan García', 'María López', 'Carlos Rodríguez', 'Ana Martínez', 'Luis Hernández'];
        const name = names[Math.floor(Math.random() * names.length)];
        const email = name.toLowerCase().replace(' ', '.') + '@test.com';

        log(userNum, '✍️', `Creando pedido para: ${name}`);

        await page.type('input[name="order[customer_name]"]', name);
        await page.type('input[name="order[customer_email]"]', email);
        await randomPause(500, 1000);

        // Submit
        await page.click('input[type="submit"]');
        await page.waitForNavigation({ waitUntil: 'networkidle2' });

        log(userNum, '🎉', 'Pedido completado! (Conversión exitosa)');
        await randomPause(2000, 3000);
      } else {
        log(userNum, '❌', 'Abandonó el carrito');
      }
    } else {
      log(userNum, '👀', 'Solo navegó, no agregó nada');
    }

    // Esperar para asegurar que RUM envíe los datos
    log(userNum, '⏳', 'Esperando a que RUM envíe datos...');
    await randomPause(3000, 5000);

  } catch (error) {
    log(userNum, '💥', `Error: ${error.message}`);
  } finally {
    if (browser) {
      await browser.close();
      log(userNum, '✅', 'Sesión finalizada');
    }
  }
}

async function main() {
  const args = process.argv.slice(2);
  const numUsers = parseInt(args[0]) || 5;
  const headless = !args.includes('--visible');
  const parallel = args.includes('--parallel') ? 3 : 1;

  console.log('\n' + COLORS.bright + '=' .repeat(50));
  console.log('  Generador de Tráfico RUM - Frontend');
  console.log('  Shoe Store - Real User Monitoring');
  console.log('=' .repeat(50) + COLORS.reset + '\n');

  console.log(`📊 Configuración:`);
  console.log(`   - Usuarios a simular: ${numUsers}`);
  console.log(`   - Modo: ${headless ? 'Headless' : 'Visible'}`);
  console.log(`   - Concurrencia: ${parallel}`);
  console.log('');

  if (!headless) {
    console.log('💡 Tip: Verás el navegador en acción. Usa --headless para ocultar.');
    console.log('');
  }

  const startTime = Date.now();

  // Ejecutar usuarios en grupos paralelos
  for (let i = 0; i < numUsers; i += parallel) {
    const batch = [];
    for (let j = 0; j < parallel && (i + j) < numUsers; j++) {
      batch.push(simulateUser(i + j + 1, headless));
    }
    await Promise.all(batch);
  }

  const duration = ((Date.now() - startTime) / 1000).toFixed(1);

  console.log('\n' + COLORS.bright + '=' .repeat(50));
  console.log('  Tráfico RUM generado exitosamente!');
  console.log('=' .repeat(50) + COLORS.reset + '\n');

  console.log(`⏱️  Duración: ${duration} segundos\n`);
  console.log('📊 Verifica los datos en Kibana:\n');
  console.log('  1. APM Frontend (RUM):');
  console.log('     http://localhost:5601/app/apm/services/shoe_store_frontend\n');
  console.log('  2. Discover con KQL:');
  console.log('     service.name: "shoe_store_frontend"\n');
  console.log('  3. Espera 30-60 segundos para que los datos aparezcan');
  console.log('');
}

// Handle Ctrl+C gracefully
process.on('SIGINT', () => {
  console.log('\n\n👋 Deteniendo generador de tráfico...\n');
  process.exit(0);
});

main().catch(error => {
  console.error('Error fatal:', error);
  process.exit(1);
});
