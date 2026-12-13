#!/usr/bin/env node
/**
 * Servidor local para previsualizar el sitio y regenerar el manifiesto
 * automáticamente cuando cambia un archivo de bootcamps/.
 */

import http from 'node:http';
import path from 'node:path';
import { createReadStream, promises as fs, watch } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { buildManifest } from './build-manifest.mjs';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const BOOTCAMPS_DIR = path.join(ROOT, 'bootcamps');
const SITE_FILE = path.join(ROOT, 'site.json');
const PORT = Number(process.env.PORT) || 4173;
const HOST = process.env.HOST || '127.0.0.1';

const MIME_TYPES = new Map([
  ['.html', 'text/html; charset=utf-8'],
  ['.css', 'text/css; charset=utf-8'],
  ['.js', 'text/javascript; charset=utf-8'],
  ['.mjs', 'text/javascript; charset=utf-8'],
  ['.json', 'application/json; charset=utf-8'],
  ['.md', 'text/markdown; charset=utf-8'],
  ['.markdown', 'text/markdown; charset=utf-8'],
  ['.svg', 'image/svg+xml'],
  ['.png', 'image/png'],
  ['.jpg', 'image/jpeg'],
  ['.jpeg', 'image/jpeg'],
  ['.gif', 'image/gif'],
  ['.webp', 'image/webp'],
  ['.avif', 'image/avif'],
  ['.ico', 'image/x-icon'],
  ['.woff', 'font/woff'],
  ['.woff2', 'font/woff2'],
  ['.ttf', 'font/ttf'],
  ['.otf', 'font/otf'],
  ['.pdf', 'application/pdf'],
  ['.txt', 'text/plain; charset=utf-8'],
  ['.xml', 'application/xml; charset=utf-8'],
  ['.webmanifest', 'application/manifest+json; charset=utf-8'],
]);

const ASSET_TOKEN = '__ASSET_VERSION__';

function sendText(response, statusCode, text) {
  response.writeHead(statusCode, {
    'Content-Type': 'text/plain; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  response.end(text);
}

/** Versión legible basada en la fecha de la última modificación de los recursos. */
async function assetVersion() {
  let newest = 0;
  for (const file of ['index.html', 'assets/app.css', 'assets/app.js']) {
    try {
      const info = await fs.stat(path.join(ROOT, file));
      newest = Math.max(newest, info.mtimeMs);
    } catch {
      // Si falta un recurso, se ignora.
    }
  }
  return Math.round(newest).toString(36);
}

const server = http.createServer(async (request, response) => {
  try {
    const url = new URL(request.url || '/', `http://${request.headers.host || 'localhost'}`);
    let pathname = decodeURIComponent(url.pathname);
    if (pathname.endsWith('/')) pathname += 'index.html';

    const relative = pathname.replace(/^\/+/, '');
    let filePath = path.resolve(ROOT, relative);

    if (filePath !== ROOT && !filePath.startsWith(`${ROOT}${path.sep}`)) {
      sendText(response, 403, 'Acceso denegado');
      return;
    }

    let stat;
    try {
      stat = await fs.stat(filePath);
    } catch {
      sendText(response, 404, 'Archivo no encontrado');
      return;
    }

    if (stat.isDirectory()) {
      filePath = path.join(filePath, 'index.html');
      try {
        stat = await fs.stat(filePath);
      } catch {
        sendText(response, 404, 'Directorio sin index.html');
        return;
      }
    }

    const extension = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES.get(extension) || 'application/octet-stream';
    const headers = {
      'Content-Type': contentType,
      'Cache-Control': 'no-store, max-age=0',
      'X-Content-Type-Options': 'nosniff',
    };

    // Sustituye el sello de versión de los recursos en las páginas HTML.
    if (extension === '.html') {
      let html = await fs.readFile(filePath, 'utf8');
      if (html.includes(ASSET_TOKEN)) {
        html = html.replaceAll(ASSET_TOKEN, await assetVersion());
      }
      const body = Buffer.from(html, 'utf8');
      response.writeHead(200, { ...headers, 'Content-Length': body.length });
      if (request.method === 'HEAD') {
        response.end();
        return;
      }
      response.end(body);
      return;
    }

    response.writeHead(200, { ...headers, 'Content-Length': stat.size });

    if (request.method === 'HEAD') {
      response.end();
      return;
    }

    const stream = createReadStream(filePath);
    stream.on('error', () => {
      if (!response.headersSent) sendText(response, 500, 'Error leyendo el archivo');
      else response.destroy();
    });
    stream.pipe(response);
  } catch (error) {
    console.error(error);
    sendText(response, 500, 'Error interno del servidor');
  }
});

let rebuildTimer = null;
let rebuilding = false;
let rebuildQueued = false;

async function rebuild(reason) {
  if (rebuilding) {
    rebuildQueued = true;
    return;
  }
  rebuilding = true;
  try {
    const result = await buildManifest({ quiet: true });
    const stamp = new Date().toLocaleTimeString('es', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    console.log(
      `↻ ${stamp} manifiesto actualizado (${reason}) · ${result.lessonCount} lecciones`,
    );
  } catch (error) {
    console.error('  ! Error regenerando el manifiesto:', error.message);
  } finally {
    rebuilding = false;
    if (rebuildQueued) {
      rebuildQueued = false;
      scheduleRebuild('cambios pendientes');
    }
  }
}

function scheduleRebuild(reason) {
  clearTimeout(rebuildTimer);
  rebuildTimer = setTimeout(() => rebuild(reason), 350);
}

try {
  watch(BOOTCAMPS_DIR, { recursive: true }, (_event, filename) => {
    if (!filename || /\.(md|markdown|json)$/i.test(String(filename))) {
      scheduleRebuild(String(filename || 'bootcamps'));
    }
  });
} catch (error) {
  console.warn(`! No se pudo vigilar bootcamps/: ${error.message}`);
}

try {
  watch(SITE_FILE, () => scheduleRebuild('site.json'));
} catch {
  // site.json es opcional.
}

const initial = await buildManifest({ quiet: true });
console.log('');
console.log(`  ${initial.manifest.site.title} · servidor local`);
console.log(`  ${initial.bootcamps.length} bootcamps · ${initial.lessonCount} lecciones`);
console.log('');
console.log(`  →  http://${HOST === '0.0.0.0' ? 'localhost' : HOST}:${PORT}`);
console.log('  Los cambios en bootcamps/ se indexan automáticamente.');
console.log('  Ctrl+C para detener.\n');

server.on('error', (error) => {
  if (error.code === 'EADDRINUSE') {
    console.error(`\nEl puerto ${PORT} está ocupado. Prueba con: $env:PORT=4174; npm run dev\n`);
  } else {
    console.error(error);
  }
  process.exitCode = 1;
});

server.listen(PORT, HOST);

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.on(signal, () => {
    server.close(() => process.exit(0));
  });
}
