// Dos arreglos sobre lo que exporta Godot para navegador. Los aplica tools/godot/web.sh
// después de exportar; si una versión nueva de Godot trae otro código, falla y lo dice.
//
//   node tools/godot/parche-web.mjs docs/jugar
//
// 1. Los números de lo que se crea en la placa (mallas, texturas...) nunca se reutilizan: salen
//    de un contador, y cada tabla se rellena de nulos hasta ese número. Una partida larga crea y
//    borra millones, y las tablas crecen hasta agotar la memoria de la pestaña («¡Vaya!», código
//    de error 5). Con el arreglo, lo que se borra deja su número libre para el que sigue.
// 2. Si el navegador corta la imagen (WebGL context lost: pasa en celulares, por memoria), en
//    vez de un aviso en inglés llama a imagenPerdida(), que está en el encabezado de la página
//    (html/head_include en godot/export_presets.cfg).
import { readFileSync, writeFileSync } from 'node:fs';

const archivo = `${process.argv[2] || 'docs/jugar'}/index.js`;
let js = readFileSync(archivo, 'utf8');

function cambiar(que, por, cuantas, nombre) {
  const hay = js.split(que).length - 1;
  if (hay !== cuantas) throw new Error(`parche-web: ${nombre}: esperaba ${cuantas} y hay ${hay}. ¿Cambió la versión de Godot?`);
  js = js.split(que).join(por);
}

cambiar('getNewId:table=>{var ret=GL.counter++;',
  'soltar:(table,id)=>{if(id&&table[id]){table[id]=null;(table.libres||(table.libres=[])).push(id)}},getNewId:table=>{if(table.libres&&table.libres.length)return table.libres.pop();var ret=GL.counter++;', 1, 'el contador');
for (const tabla of ['buffers', 'vaos', 'textures', 'framebuffers', 'renderbuffers', 'queries', 'syncs']) {
  cambiar(`GL.${tabla}[id]=null`, `GL.soltar(GL.${tabla},id)`, 1, tabla);
}
cambiar('alert("WebGL context lost, please reload the page")', 'imagenPerdida()', 1, 'la imagen cortada');
writeFileSync(archivo, js);
console.log('parche-web: listo');
