// Serves a finished web build locally. Unknown paths get index.html, as on Vercel.
// Usage: node tool/serve.mjs <folder> <port>
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { extname, join, normalize, resolve } from 'node:path';

const root = resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
  '.png': 'image/png', '.wasm': 'application/wasm', '.ttf': 'font/ttf', '.otf': 'font/otf',
};
createServer(async (req, res) => {
  const path = normalize(decodeURIComponent(new URL(req.url, 'http://x').pathname));
  const file = join(root, path);
  const send = (body, name) =>
    res.writeHead(200, { 'Content-Type': types[extname(name)] ?? 'application/octet-stream' }).end(body);
  try {
    if (!file.startsWith(root)) throw new Error('outside');
    send(await readFile(file), file);
  } catch {
    send(await readFile(join(root, 'index.html')), 'index.html');
  }
}).listen(port, '127.0.0.1', () => console.log(`http://localhost:${port}`));
