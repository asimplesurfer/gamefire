// Los cambios al guion que se hacen en el simulador: cómo se llama cada texto, cómo queda el guion
// con los cambios puestos y dónde se guardan. Los textos del juego no se tocan: los cambios se
// pasan después a src/data con tools/guion/aplicar.mjs.
//
// Un cambio es { id, k, cap, escena, antes, quien, ts } y, además, lo que corresponda:
//   campos: { text: { antes, ahora } }     lo que se dice. En una decisión, también titulo, nota,
//                                          opcion_<v>_name y opcion_<v>_text
//   quita: true, iguales: 1                la línea no se dice más (iguales: cuántas había así en la escena)
//   nueva: { who, text }                   una línea que se agrega después de k (who '' si es una acotación)
//   apunte: '…'                            algo que se le pide a Claude sobre esa línea
// k es el nombre del texto: capítulo.escena.número, charla-, cruce- o grito- según de dónde salga, o
// elenco.<id>.cae, duelo-cae, duelo-capsula o reproche. antes es lo que decía: si el guion del juego
// cambió y los números se corrieron, el texto se vuelve a encontrar por ahí.

const limpia = s => s.replace(/[^A-Za-z0-9_.~:@+-]/g, '+');

// Recorre todo lo que se puede cambiar: ver(k, objeto, { cap, escena, campo, lineas, i, quien }).
// campo es dónde guarda ese objeto lo que se dice; lineas e i, de qué tanda es (si es de una).
export function recorrer(datos, ver) {
  for (const cap of datos.capitulos) {
    const juntas = new Map();                               // la que se escribió una vez y se dice en varias escenas, un solo nombre
    const tanda = (escena, lineas) => lineas.forEach((l, i) => {
      let k = limpia(`${cap.id}.${escena}.${i}`);
      if (l.junta) { if (juntas.has(l.text)) k = juntas.get(l.text); else juntas.set(l.text, k); }
      ver(k, l, { cap: cap.id, escena, campo: 'text', lineas, i, quien: [].concat(l.who || [])[0] || '' });
    });
    for (const [escena, lineas] of Object.entries(cap.guion)) tanda(escena, lineas);
    for (const ch of cap.charlas || []) tanda(`charla-${ch.id}`, ch.lineas);
    for (const [par, x] of Object.entries(cap.motin?.cruces || {})) for (const [como, lineas] of Object.entries(x)) tanda(`cruce-${par}-${como}`, lineas);
    for (const [id, x] of Object.entries(cap.motin?.gritos || {})) for (const como of Object.keys(x)) ver(`${cap.id}.grito-${id}-${como}`, x, { cap: cap.id, escena: 'gritos', campo: como, quien: id });
  }
  for (const [id, el] of Object.entries(datos.elenco)) {
    const de = (k, obj, campo, quien) => { if (obj?.[campo]) ver(`elenco.${id}.${k}`, obj, { cap: 'elenco', escena: id, campo, quien }); };
    de('cae', el, 'cae', id);
    de('duelo-cae', el.duelo, 'cae', el.duelo?.who);
    de('duelo-capsula', el.duelo, 'capsula', el.duelo?.who);
    de('reproche', el.duelo?.reproche, 'text', el.duelo?.who);
  }
}

// Lo que dice un campo de un texto, y cómo ponerle otra cosa.
function casilla(t, campo) {
  const m = /^opcion_(.+)_(name|text)$/.exec(campo);
  if (m) {
    const o = (t.obj.opciones || []).find(x => String(x.v) === m[1]);
    return o ? [o, m[2]] : null;
  }
  return [t.obj, campo === 'text' ? t.campo : campo];
}
export function leer(t, campo = 'text') {
  const c = casilla(t, campo);
  return c ? c[0][c[1]] ?? '' : '';
}

// Lo que identifica a una línea: lo que dice, o lo que pregunta.
const principal = t => leer(t) || t.obj.titulo || '';
export const campoPrincipal = t => leer(t) ? 'text' : t.obj.titulo ? 'titulo' : 'text';

// Los campos que se pueden cambiar, con su nombre.
export function camposDe(t) {
  if (!t.obj.elige) return [['text', '']];
  return [['titulo', 'La pregunta'], ...(t.obj.nota ? [['nota', 'La aclaración']] : []),
    ...(t.obj.opciones || []).flatMap(o => [[`opcion_${o.v}_name`, 'Opción'], ...(o.text ? [[`opcion_${o.v}_text`, 'Lo que explica']] : [])])];
}

// El guion con los cambios puestos. Devuelve { datos, textos, estados }: textos, cada texto por su
// nombre (con el guion ya cambiado y, en original, lo que dice el juego); estados, por cada cambio,
// { estado, k }: 'puesto', 'hecho' (el juego ya lo dice así) o 'perdido' (el guion del juego cambió
// y ya no se sabe dónde va).
export function conCambios(datos, cambios) {
  const d = structuredClone(datos);
  const textos = new Map();
  recorrer(d, (k, obj, info) => {
    if (info.lineas) obj.k = k;
    if (textos.has(k)) textos.get(k).copias.push(obj);
    else textos.set(k, { k, obj, ...info, copias: [obj], tandas: [], original: structuredClone(obj) });
    if (info.lineas) textos.get(k).tandas.push([info.lineas, obj]);
  });
  const porEscena = new Map();
  for (const t of textos.values()) {
    const e = `${t.cap}.${t.escena}`;
    if (!porEscena.has(e)) porEscena.set(e, []);
    porEscena.get(e).push(t);
  }
  const estados = new Map();
  const nuevas = [];
  for (const c of [...cambios].sort((a, b) => (a.ts || 0) - (b.ts || 0))) {
    if (c.id.startsWith('nota:')) { estados.set(c.id, { estado: 'puesto', k: '' }); continue; }
    const suya = porEscena.get(`${c.cap}.${c.escena}`) || [];
    const dice = (t, texto) => !!texto && principalOriginal(t) === texto;
    let t = textos.get(c.k);
    if (c.quita && !c.campos && suya.length && suya.filter(x => dice(x, c.antes)).length < (c.iguales || 1)) { estados.set(c.id, { estado: 'hecho', k: '' }); continue; }
    const quiso = c.nueva?.text ?? c.campos?.text?.ahora ?? c.campos?.titulo?.ahora;
    if (!t || (c.antes && !dice(t, c.antes))) t = suya.some(x => dice(x, quiso)) ? null : suya.find(x => dice(x, c.antes)) || null;
    if (!t) {
      // no está lo que decía: o ya dice lo nuevo, o se lo quitó, o cambió por otro lado
      const ya = quiso && suya.find(x => dice(x, quiso));
      estados.set(c.id, { estado: ya || (c.quita && !suya.length) ? 'hecho' : 'perdido', k: ya ? ya.k : '' });
      continue;
    }
    if (c.nueva) {
      if (t.lineas?.some(l => l.text === c.nueva.text && !l.nueva)) { estados.set(c.id, { estado: 'hecho', k: t.k }); continue; }
      nuevas.push([c, t]);
      estados.set(c.id, { estado: 'puesto', k: c.id });
      continue;
    }
    let falta = !!c.quita || !!c.apunte, choca = false;
    for (const [campo, x] of Object.entries(c.campos || {})) {
      const dijo = leer({ ...t, obj: t.original }, campo);
      if (dijo === x.ahora) continue;
      if (dijo !== x.antes) { choca = true; continue; }
      falta = true;
      for (const obj of t.copias) { const [o, p] = casilla({ ...t, obj }, campo); o[p] = x.ahora; }
    }
    if (c.quita) for (const obj of t.copias) obj.quitada = true;
    t.cambio = c;
    estados.set(c.id, { estado: falta ? 'puesto' : choca ? 'perdido' : 'hecho', k: t.k });
  }
  // las líneas que se agregan, al final: así los números de las demás no se corren. Si hay varias
  // después de la misma, quedan en el orden en que se escribieron
  for (const [c, t] of nuevas) {
    for (const [lineas, junto] of t.tandas) {
      let i = lineas.indexOf(junto) + 1;
      while (lineas[i]?.nueva && lineas[i].tras === t.k) i++;
      const l = { k: c.id, tras: t.k, nueva: true, text: c.nueva.text, ...(c.nueva.who ? { who: c.nueva.who } : {}), ...(junto.si ? { si: [...junto.si] } : {}) };
      lineas.splice(i, 0, l);
      if (!textos.has(c.id)) textos.set(c.id, { k: c.id, obj: l, cap: t.cap, escena: t.escena, campo: 'text', lineas, quien: c.nueva.who, copias: [], tandas: [], original: null, cambio: c, nueva: true });
      textos.get(c.id).copias.push(l);
    }
  }
  return { datos: d, textos, estados };
}
const principalOriginal = t => principal({ ...t, obj: t.original });

// El cambio que queda al ponerle a un texto lo que se escribió. null si quedó como estaba: no hay
// nada que guardar.
export function cambioDe(t, { campos = {}, quita, apunte }, ts) {
  const c = structuredClone(t.cambio || { id: t.k, k: t.k, cap: t.cap, escena: t.escena, quien: t.quien, antes: principalOriginal(t) });
  if (t.nueva) {
    if (campos.text !== undefined) c.nueva.text = campos.text;
    if (campos.who !== undefined) c.nueva.who = campos.who;
    if (apunte !== undefined) { if (apunte) c.apunte = apunte; else delete c.apunte; }
    c.ts = c.ts || ts;
    return c;
  }
  for (const [campo, ahora] of Object.entries(campos)) {
    const antes = leer({ ...t, obj: t.original }, campo);
    c.campos = c.campos || {};
    if (ahora === antes) delete c.campos[campo]; else c.campos[campo] = { antes, ahora };
  }
  if (c.campos && !Object.keys(c.campos).length) delete c.campos;
  if (quita !== undefined) { if (quita) { delete c.campos; c.quita = true; c.iguales = new Set((t.lineas || []).filter(l => l.text === t.obj.text && !l.nueva).map(l => l.k)).size || 1; } else { delete c.quita; delete c.iguales; } }
  if (apunte !== undefined) { if (apunte) c.apunte = apunte; else delete c.apunte; }
  c.ts = ts;
  return c.campos || c.quita || c.apunte ? c : null;
}

export function lineaNueva(t, who, text, ts) {
  const base = t.nueva ? t.cambio : { k: t.k, cap: t.cap, escena: t.escena, antes: principalOriginal(t) };
  return { id: limpia(`${base.k}+${ts.toString(36)}`), k: base.k, cap: base.cap, escena: base.escena, antes: base.antes, quien: who, nueva: { who, text }, ts };
}

// Las formas rioplatenses que se escapan al escribir: los diálogos de la nave van en español neutro.
const VOSEO = /(^|[^\p{L}])(acá|allá|vos|ustedes|tenés|tenéis|podés|querés|sabés|sos|mirá|andá|vení|hacé|decí|poné|dale|che|dejá|esperá|escuchá|fijate|quedate|callate)(?![\p{L}])/iu;
export function voseo(texto) {
  return VOSEO.exec(texto || '')?.[2] || '';
}

// ---------- todo junto, para pasarlo por el chat ----------

export function enTexto(cambios, elenco, titulos) {
  const quien = id => elenco[id]?.nombre || (id?.[0] === '@' ? 'Según la partida' : '');
  const partes = [];
  for (const c of cambios) {
    const renglon = [`${titulos(c)}${quien(c.quien) ? ` · ${quien(c.quien)}` : ''}`];
    if (c.nueva) renglon.push(`  línea nueva, después de «${c.antes}»: «${c.nueva.text}»`);
    for (const x of Object.values(c.campos || {})) renglon.push(`  antes: «${x.antes}»`, `  ahora: «${x.ahora}»`);
    if (c.quita) renglon.push(`  se quita: «${c.antes}»`);
    if (c.apunte) renglon.push(`  nota: ${c.apunte}`);
    partes.push(renglon.join('\n'));
  }
  return `Cambios al guion de Cimbel (${cambios.length})\n\n${partes.join('\n\n')}\n\nPara tools/guion/aplicar.mjs:\n\`\`\`json\n${JSON.stringify(cambios)}\n\`\`\`\n`;
}

// ---------- dónde se guardan ----------

const CLAVE = 'cimbel.cambios.v1';

// En el artefacto de Claude, en la base de la página (ahí los puede leer Claude); en cualquier otro
// lado, en el navegador. Siempre queda además una copia en el navegador, y lo que no se llegó a
// mandar se manda la próxima vez. avisar() se llama cada vez que cambia algo.
export function crearAlmacen(avisar) {
  const a = { docs: {}, modo: 'navegador', error: '', guardando: false };
  let sinMandar = {};                                       // por id, lo que falta mandar a la base (null: borrar)
  let db = null, llego = false, andando = false;
  try {
    const g = JSON.parse(localStorage.getItem(CLAVE) || 'null');
    if (g?.docs) for (const [id, c] of Object.entries(g.docs)) if (sano(id, c)) a.docs[id] = c;
    if (g?.sinMandar) sinMandar = g.sinMandar;
  } catch { /* sin dónde guardar */ }
  const copia = () => { try { localStorage.setItem(CLAVE, JSON.stringify({ docs: a.docs, sinMandar })); } catch { /* igual */ } };

  async function mandar() {
    if (!db || !llego || andando) return;
    andando = true;
    while (Object.keys(sinMandar).length) {
      const id = Object.keys(sinMandar)[0], c = sinMandar[id];
      a.guardando = true; avisar();
      try {
        if (c) await db.doc(`cambios/${id}`).set(c); else await db.doc(`cambios/${id}`).delete();
        a.error = '';
        if (sinMandar[id] === c) delete sinMandar[id];
      } catch (e) {
        a.error = 'No se pudo guardar. Queda una copia en este navegador, y se reintenta con el próximo cambio.';
        break;
      }
    }
    andando = false; a.guardando = false;
    copia(); avisar();
  }

  a.poner = c => { a.docs = { ...a.docs, [c.id]: c }; sinMandar[c.id] = c; copia(); avisar(); mandar(); };
  a.sacar = id => { const { [id]: _, ...resto } = a.docs; a.docs = resto; sinMandar[id] = null; copia(); avisar(); mandar(); };
  a.lista = () => Object.values(a.docs).sort((x, y) => (x.ts || 0) - (y.ts || 0));
  a.conectar = async () => {
    if (!globalThis.claude?.use) return;
    a.modo = 'conectando'; avisar();
    const demora = setTimeout(() => { if (!llego) { a.error = 'La página tarda en responder: por ahora los cambios quedan en este navegador.'; avisar(); } }, 10000);
    try { db = await globalThis.claude.use('db'); } catch { db = null; }
    if (!db) { clearTimeout(demora); a.modo = 'navegador'; a.error = ''; avisar(); return; }
    db.collection('cambios').onSnapshot(snap => {
      if (!llego) {
        if (snap.metadata?.fromCache && !snap.docs.length) return;
        llego = true; a.modo = 'artefacto'; a.error = ''; clearTimeout(demora);
      }
      const docs = {};
      for (const x of snap.docs) { const c = structuredClone(x.data()); if (sano(x.id, c)) docs[x.id] = c; }
      for (const [id, c] of Object.entries(sinMandar)) { if (c) docs[id] = c; else delete docs[id]; }
      a.docs = docs;
      copia(); avisar(); mandar();
    }, () => { clearTimeout(demora); a.error = 'Se cortó la conexión con la página: los cambios quedan en este navegador.'; avisar(); });
  };
  return a;
}

function sano(id, c) {
  return !!c && typeof c === 'object' && c.id === id && typeof c.k === 'string' && typeof c.antes === 'string'
    && Object.values(c.campos || {}).every(x => typeof x?.antes === 'string' && typeof x?.ahora === 'string')
    && (!c.nueva || (typeof c.nueva.text === 'string' && typeof c.nueva.who === 'string')) && (!c.apunte || typeof c.apunte === 'string');
}
