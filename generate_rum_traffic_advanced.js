#!/usr/bin/env node

/**
 * Generador Avanzado de Tráfico RUM
 * Simula usuarios desde diferentes países, con diferentes OS y tipos de cliente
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

// Configuración de países con IPs reales
const COUNTRIES = {
  'USA': { ip: '8.8.8.8', flag: '🇺🇸', lang: 'en-US,en;q=0.9' },
  'Mexico': { ip: '187.190.255.1', flag: '🇲🇽', lang: 'es-MX,es;q=0.9' },
  'Brasil': { ip: '200.160.2.3', flag: '🇧🇷', lang: 'pt-BR,pt;q=0.9' },
  'España': { ip: '83.36.255.1', flag: '🇪🇸', lang: 'es-ES,es;q=0.9' },
  'UK': { ip: '80.169.255.1', flag: '🇬🇧', lang: 'en-GB,en;q=0.9' },
  'Alemania': { ip: '85.25.255.1', flag: '🇩🇪', lang: 'de-DE,de;q=0.9' },
  'Francia': { ip: '80.12.255.1', flag: '🇫🇷', lang: 'fr-FR,fr;q=0.9' },
  'Japón': { ip: '133.1.255.1', flag: '🇯🇵', lang: 'ja-JP,ja;q=0.9' },
  'China': { ip: '121.48.255.1', flag: '🇨🇳', lang: 'zh-CN,zh;q=0.9' },
  'India': { ip: '106.51.255.1', flag: '🇮🇳', lang: 'hi-IN,hi;q=0.9,en;q=0.8' },
  'Australia': { ip: '1.128.255.1', flag: '🇦🇺', lang: 'en-AU,en;q=0.9' },
  'Canada': { ip: '24.156.255.1', flag: '🇨🇦', lang: 'en-CA,en;q=0.9,fr;q=0.8' },
};

// User Agents por sistema operativo y dispositivo
const USER_AGENTS = {
  'Windows': [
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36 Edg/119.0.0.0',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:120.0) Gecko/20100101 Firefox/120.0',
  ],
  'macOS': [
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1 Safari/605.1.15',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:120.0) Gecko/20100101 Firefox/120.0',
  ],
  'Linux': [
    'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:120.0) Gecko/20100101 Firefox/120.0',
  ],
  'Android': [
    'Mozilla/5.0 (Linux; Android 13; SM-S918B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
  ],
  'iOS': [
    'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1 Mobile/15E148 Safari/604.1',
    'Mozilla/5.0 (iPad; CPU OS 17_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1 Mobile/15E148 Safari/604.1',
  ],
};

// Tipos de clientes con comportamientos diferentes
const CUSTOMER_TYPES = {
  VIP: {
    emoji: '💎',
    names: ['Elizabeth Windsor', 'Robert Vanderbilt', 'Catherine Sterling'],
    viewProducts: [5, 8],      // Ve 5-8 productos
    cartProbability: 0.85,     // 85% agrega al carrito
    itemsRange: [3, 5],        // Compra 3-5 items
    checkoutProbability: 0.90, // 90% completa
    pauseRange: [300, 800],    // Rápido
    preferExpensive: true,
  },
  Regular: {
    emoji: '👤',
    names: ['John Smith', 'Mary Johnson', 'James Williams', 'Patricia Brown'],
    viewProducts: [3, 5],
    cartProbability: 0.65,
    itemsRange: [1, 3],
    checkoutProbability: 0.70,
    pauseRange: [500, 1200],
    preferExpensive: false,
  },
  New: {
    emoji: '🆕',
    names: ['Alex Turner', 'Sam Morgan', 'Taylor Reed', 'Jordan Lee'],
    viewProducts: [2, 3],
    cartProbability: 0.35,
    itemsRange: [1, 2],
    checkoutProbability: 0.40,
    pauseRange: [800, 1800],   // Más lento
    preferExpensive: false,
  },
  Browser: {
    emoji: '👁️',
    names: ['Curious Visitor', 'Window Shopper', 'Just Looking'],
    viewProducts: [4, 7],
    cartProbability: 0.10,
    itemsRange: [1, 1],
    checkoutProbability: 0.20,
    pauseRange: [200, 500],    // Muy rápido
    preferExpensive: false,
  },
};

function log(user, emoji, message) {
  const color = [COLORS.green, COLORS.yellow, COLORS.blue, COLORS.magenta, COLORS.cyan][user % 5];
  console.log(`${color}[Usuario ${user}] ${emoji} ${message}${COLORS.reset}`);
}

function randomPause(min, max) {
  return new Promise(resolve => {
    const delay = Math.floor(Math.random() * (max - min + 1)) + min;
    setTimeout(resolve, delay);
  });
}

function randomChoice(array) {
  return array[Math.floor(Math.random() * array.length)];
}

function randomRange(min, max) {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}

async function simulateUser(userNum, config = {}) {
  let browser;

  try {
    // Seleccionar país, OS y tipo de cliente aleatorios
    const country = randomChoice(Object.keys(COUNTRIES));
    const countryData = COUNTRIES[country];
    const os = randomChoice(Object.keys(USER_AGENTS));
    const userAgent = randomChoice(USER_AGENTS[os]);
    const customerType = randomChoice(Object.keys(CUSTOMER_TYPES));
    const customer = CUSTOMER_TYPES[customerType];
    const customerName = randomChoice(customer.names);

    log(userNum, '🌍', `${countryData.flag} ${country} | ${os} | ${customer.emoji} ${customerType}`);

    browser = await puppeteer.launch({
      headless: config.headless !== false,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
      ]
    });

    const page = await browser.newPage();

    // Configurar viewport según dispositivo
    const isMobile = os === 'Android' || os === 'iOS';
    await page.setViewport(
      isMobile
        ? { width: 375, height: 812, isMobile: true }
        : { width: 1366, height: 768 }
    );

    // Configurar User-Agent y headers geográficos
    await page.setUserAgent(userAgent);
    await page.setExtraHTTPHeaders({
      'Accept-Language': countryData.lang,
      'X-Forwarded-For': countryData.ip,
      'X-Real-IP': countryData.ip,
      'X-Customer-Type': customerType,
    });

    // Silenciar algunos logs
    let rumSent = false;
    page.on('response', response => {
      const url = response.url();
      if (url.includes('intake/v2/rum/events') && response.status() === 202 && !rumSent) {
        log(userNum, '📤', `RUM data sent successfully! (${response.status()})`);
        rumSent = true;
      }
    });

    // 1. Homepage
    log(userNum, '🏠', 'Visitando homepage...');
    await page.goto(BASE_URL, { waitUntil: 'domcontentloaded', timeout: 15000 });
    await randomPause(...customer.pauseRange);

    // Verificar APM
    const apmActive = await page.evaluate(() => {
      return typeof elasticApm !== 'undefined' && elasticApm.isActive();
    }).catch(() => false);

    if (apmActive) {
      log(userNum, '✅', 'RUM Agent activo');
    }

    // 2. Ir a catálogo
    log(userNum, '👟', 'Navegando al catálogo...');
    await Promise.race([
      page.click('a[href="/shoes"]'),
      randomPause(1000)
    ]);
    await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 15000 }).catch(() => {});
    await randomPause(...customer.pauseRange);

    // 3. Ver productos
    const numViews = randomRange(...customer.viewProducts);
    log(userNum, '👀', `Viendo ${numViews} productos...`);

    for (let i = 0; i < numViews; i++) {
      const shoeLinks = await page.$$('a[href*="/shoes/"]');
      if (shoeLinks.length > 0) {
        const link = randomChoice(shoeLinks);
        await link.click().catch(() => {});
        await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
        await randomPause(...customer.pauseRange);

        // Volver al catálogo
        await page.click('a[href="/shoes"]').catch(() => {});
        await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
        await randomPause(300, 600);
      }
    }

    // 4. Agregar al carrito?
    if (Math.random() < customer.cartProbability) {
      const numItems = randomRange(...customer.itemsRange);
      log(userNum, '🛒', `Agregando ${numItems} items...`);

      for (let i = 0; i < numItems; i++) {
        const shoeLinks = await page.$$('a[href*="/shoes/"]');
        if (shoeLinks.length > 0) {
          const link = randomChoice(shoeLinks);
          await link.click().catch(() => {});
          await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});

          const addButton = await page.$('form[action*="cart/add"] button, form[action*="cart/add"] input[type="submit"]');
          if (addButton) {
            await addButton.click().catch(() => {});
            await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
            await randomPause(...customer.pauseRange);

            await page.click('a[href="/shoes"]').catch(() => {});
            await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
          }
        }
      }

      // 5. Ver carrito
      log(userNum, '🛒', 'Viendo carrito...');
      await page.click('a[href="/cart"]').catch(() => {});
      await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
      await randomPause(customer.pauseRange[0] * 2, customer.pauseRange[1] * 2);

      // 6. Checkout?
      if (Math.random() < customer.checkoutProbability) {
        log(userNum, '💳', 'Procediendo al checkout...');
        await page.click('a[href="/orders/new"]').catch(() => {});
        await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
        await randomPause(...customer.pauseRange);

        const email = customerName.toLowerCase().replace(/ /g, '.') + '@' + customerType.toLowerCase() + '.com';

        await page.type('input[name="order[customer_name]"]', customerName).catch(() => {});
        await page.type('input[name="order[customer_email]"]', email).catch(() => {});
        await randomPause(500, 1000);

        await page.click('input[type="submit"]').catch(() => {});
        await page.waitForNavigation({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});

        log(userNum, '🎉', `${customer.emoji} Conversión exitosa!`);
        await randomPause(2000, 3000);
      } else {
        log(userNum, '❌', 'Abandonó carrito');
      }
    } else {
      log(userNum, '👀', 'Solo navegó');
    }

    // Esperar para que RUM envíe datos
    await randomPause(2000, 4000);

  } catch (error) {
    log(userNum, '💥', `Error: ${error.message.substring(0, 50)}`);
  } finally {
    if (browser) {
      await browser.close();
      log(userNum, '✅', 'Finalizado\n');
    }
  }
}

async function main() {
  const args = process.argv.slice(2);
  const numUsers = parseInt(args[0]) || 10;
  const parallel = args.includes('--parallel') ? 3 : 1;
  const headless = !args.includes('--visible');

  console.log('\n' + COLORS.bright + '='.repeat(60));
  console.log('  Generador Avanzado de Tráfico RUM');
  console.log('  Multi-País | Multi-OS | Multi-Cliente');
  console.log('='.repeat(60) + COLORS.reset + '\n');

  console.log(`📊 Configuración:`);
  console.log(`   - Usuarios: ${numUsers}`);
  console.log(`   - Modo: ${headless ? 'Headless' : 'Visible'}`);
  console.log(`   - Países: ${Object.keys(COUNTRIES).length}`);
  console.log(`   - Sistemas: ${Object.keys(USER_AGENTS).length}`);
  console.log(`   - Tipos de cliente: ${Object.keys(CUSTOMER_TYPES).length}\n`);

  const startTime = Date.now();

  for (let i = 0; i < numUsers; i += parallel) {
    const batch = [];
    for (let j = 0; j < parallel && (i + j) < numUsers; j++) {
      batch.push(simulateUser(i + j + 1, { headless }));
    }
    await Promise.all(batch);
  }

  const duration = ((Date.now() - startTime) / 1000).toFixed(1);

  console.log('\n' + COLORS.bright + '='.repeat(60));
  console.log('  Tráfico RUM Avanzado Generado!');
  console.log('='.repeat(60) + COLORS.reset + '\n');

  console.log(`⏱️  Duración: ${duration}s\n`);
  console.log('📊 Ver en Kibana (espera 30-60s):\n');
  console.log('  http://localhost:5601/app/apm/services/shoe_store_frontend\n');
  console.log('  KQL útiles:');
  console.log('  - service.name: "shoe_store_frontend"');
  console.log('  - service.name: "shoe_store_frontend" AND user_agent.os.name: *');
  console.log('  - service.name: "shoe_store_frontend" AND client.geo.country_name: *\n');
}

process.on('SIGINT', () => {
  console.log('\n\n👋 Deteniendo...\n');
  process.exit(0);
});

main().catch(error => {
  console.error('Error fatal:', error);
  process.exit(1);
});
