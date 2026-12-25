import http from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import path from 'node:path';

const root = process.cwd();
const types = {'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.glb':'model/gltf-binary','.gltf':'model/gltf+json','.png':'image/png','.jpg':'image/jpeg','.jpeg':'image/jpeg','.mp3':'audio/mpeg','.wav':'audio/wav','.ogg':'audio/ogg'};
http.createServer(async (req,res)=>{
  try {
    const url = new URL(req.url, 'http://localhost');
    let file = path.join(root, url.pathname === '/' ? 'public/index.html' : 'public'+decodeURIComponent(url.pathname));
    if ((await stat(file)).isDirectory()) file = path.join(file,'index.html');
    const data = await readFile(file);
    res.writeHead(200, {'Content-Type':types[path.extname(file)]||'application/octet-stream','Cache-Control':'no-cache'});
    res.end(data);
  } catch (e) { res.writeHead(404); res.end('Not found'); }
}).listen(process.env.PORT || 3002, '0.0.0.0', ()=>console.log('Server: http://localhost:'+(process.env.PORT || 3002)));
