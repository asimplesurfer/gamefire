// Mapa del capítulo 1: casillas, unidades y agua. Lo escribe el editor de mapas del
// juego (botón «Exportar»); para dejar fijo un mapa editado, reemplazá este archivo.
// La leyenda de las casillas está en src/data/terrain.js.

export default {
  rows: [
    'eea##EEE#########',
    'wwo.........Dpppp',
    'wwo.........Dpppp',
    'wwa.........Dpppp',
    'wwa#.....####pppp',
    'wwa#.....####pppp',
    'wwa#.....####pppp',
    'wwa#.....####pppp',
    'wwa.......###pppp',
    'wwa.......###pppp',
    'wwa.......sg#pppp',
    'wwa.......sg#pppp',
    'wwa.......sgDpppp',
    'wwa.......sg#pppp',
    'wwa.......###pppp',
    'wwa.......###pppp',
    'wwa.......c##pppp',
    'wwa.......###pppp',
    'wwa.......sg#pppp',
    'wwa.......sg#pppp',
    'wwa.......sgDpppp',
    'wLa.......sg#pppp',
    '###.......###pppp',
    '###.......c##pppp',
    '###.......cc#pppp',
    '##c.......###pppp',
    '#cc.......###pppp',
    '###.......c##pppp',
    '###.......###pppp',
    '##c.......###pppp',
    'ccc.......cc#pppp',
    '###.......###pppp'
  ],
  fallPerTurn: 2,   // filas que se sueltan del fondo al final de cada turno
  npcNeeded: 6,     // vecinos que tienen que escapar
  // por dónde corre el agua cuando Lena tira de la palanca
  flood: {
    turns: 2, damage: 6, stun: 2,
    deep: { x0: 3, y0: 1, x1: 11, y1: 7 },
    shallow: { x0: 3, y0: 8, x1: 9, y1: 12 },
    push: [0, 0, 0, 5, 5, 4, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]   // casillas de arrastre según la columna
  },
  units: [
    { id: 'lena', cls: 'cartografa', team: 'player', name: 'Lena', x: 0, y: 8, look: 'lena' },
    { id: 'cayo', cls: 'lider', team: 'player', name: 'Cayo', x: 6, y: 26, look: 'cayo' },
    { id: 'pia', cls: 'curandera', team: 'player', name: 'Pía', x: 6, y: 27, look: 'pia' },
    { id: 'urraca', cls: 'ladrona', team: 'player', name: 'Urraca', x: 13, y: 26, look: 'urraca' },
    { cls: 'civil', team: 'ally', name: 'Rosa', x: 3, y: 25, look: 'civilA', ai: 'civil' },
    { cls: 'civil', team: 'ally', name: 'Bruno', x: 5, y: 28, look: 'civilB', ai: 'civil' },
    { cls: 'civil', team: 'ally', name: 'Elvira', x: 8, y: 24, look: 'civilC', ai: 'civil' },
    { cls: 'civil', team: 'ally', name: 'Nico', x: 9, y: 27, look: 'civilB', ai: 'civil' },
    { cls: 'civil', team: 'ally', name: 'Simón', x: 4, y: 29, look: 'civilC', ai: 'civil' },
    { cls: 'civil', team: 'ally', name: 'Greta', x: 7, y: 29, look: 'civilA', ai: 'civil' },
    { cls: 'miliciano', team: 'ally', name: 'Tacho', x: 14, y: 28, look: 'miliA', ai: 'milicia' },
    { cls: 'miliciano', team: 'ally', name: 'Vera', x: 16, y: 26, look: 'miliB', ai: 'milicia' },
    { cls: 'miliciano', team: 'ally', name: 'Lobo', x: 13, y: 29, look: 'miliA', ai: 'milicia' },
    { cls: 'miliciano', team: 'ally', name: 'Mirta', x: 15, y: 24, look: 'miliB', ai: 'milicia' },
    { cls: 'lancero', team: 'enemy', x: 4, y: 5, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 5, y: 5, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 6, y: 5, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 7, y: 5, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 8, y: 5, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 4, y: 6, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 5, y: 6, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 6, y: 6, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 7, y: 6, ai: 'wall' },
    { cls: 'lancero', team: 'enemy', x: 8, y: 6, ai: 'wall' },
    { cls: 'arquero', team: 'enemy', x: 4, y: 3, ai: 'support', leash: 4 },
    { cls: 'arquero', team: 'enemy', x: 5, y: 3, ai: 'support', leash: 4 },
    { cls: 'arquero', team: 'enemy', x: 7, y: 3, ai: 'support', leash: 4 },
    { cls: 'arquero', team: 'enemy', x: 8, y: 3, ai: 'support', leash: 4 },
    { cls: 'arqueroGaleria', team: 'enemy', x: 11, y: 11, ai: 'guard' },
    { cls: 'arqueroGaleria', team: 'enemy', x: 11, y: 12, ai: 'guard' },
    { cls: 'arqueroGaleria', team: 'enemy', x: 11, y: 19, ai: 'guard' },
    { cls: 'arqueroGaleria', team: 'enemy', x: 11, y: 20, ai: 'guard' }
  ]
};
