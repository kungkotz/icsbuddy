// Copies the web app from the repo root into app/www for Capacitor.
import { cpSync, mkdirSync, rmSync, existsSync } from 'node:fs';
const root = new URL('../../', import.meta.url), www = new URL('../www/', import.meta.url);
rmSync(www, { recursive: true, force: true });
mkdirSync(www, { recursive: true });
for (const f of ['index.html', 'manifest.json', 'icon-180.png', 'icon-192.png', 'icon-512.png', 'vendor']) {
  const src = new URL(f, root);
  if (existsSync(src)) cpSync(src, new URL(f, www), { recursive: true });
}
console.log('www ready');
