import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
const root=path.resolve('build/web');
const types={'.html':'text/html','.js':'application/javascript','.mjs':'application/javascript','.wasm':'application/wasm','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.css':'text/css','.ttf':'font/ttf','.woff2':'font/woff2'};
http.createServer((req,res)=>{
 const fail=code=>{res.writeHead(code);res.end()};
 if(req.headers.host!=='127.0.0.1:8090')return fail(403);
 if(req.url.startsWith('/api/')){
 const upstream=http.request({host:'127.0.0.1',port:8080,path:req.url,method:req.method,headers:{...req.headers,host:'127.0.0.1:8080'}},r=>{res.writeHead(r.statusCode,r.headers);r.pipe(res)});
 upstream.on('error',()=>fail(502));req.pipe(upstream);return;
 }
 let file;
 try{file=path.resolve(root,'.'+decodeURIComponent(req.url.split('?')[0]));}catch{return fail(400)}
 if(file===root)file=path.join(root,'index.html');
 if(!file.startsWith(root+path.sep)||!fs.statSync(file,{throwIfNoEntry:false})?.isFile())return fail(404);
 res.setHeader('Content-Type',types[path.extname(file)]||'application/octet-stream');
 res.setHeader('Cache-Control','no-cache');
 fs.createReadStream(file).pipe(res);
}).listen(8090,'127.0.0.1',()=>console.log('Travely http://127.0.0.1:8090'));
