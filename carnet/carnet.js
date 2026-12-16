/* BM Eventos · carnet de empleado
   Los datos del empleado NO se guardan en el servidor: viajan dentro del código QR
   (en la parte "#" de la dirección, que el navegador no envía a ningún servidor).
   Solo quien escanea el QR del carnet puede verlos. */
const BME = {
  nombre: 'BM Eventos (BME)',
  lema: 'Hacemos que suceda',
  sub: 'High Level Experience in Dom Rep',
  servicios: 'Truss · Diseño · Luces · Sonido · Pantallas · Tarimas',
  tel: '809-735-9619',
  wa: '18097359619',
  web: 'https://www.bme.com.do',
  ig: 'https://www.instagram.com/bmeventos/',
  fb: 'https://www.facebook.com/bmeventosrd/',
  sucursales: [
    { city: 'Santiago', addr: 'Calle Parada Vieja 54, Santiago de los Caballeros 51000' },
    { city: 'Punta Cana', addr: 'Av. Barceló Km 5, Punta Cana 23000' },
    { city: 'Orlando, FL', addr: 'Producción técnica para eventos en Florida' }
  ]
};

/* campos del carnet: clave corta (va dentro del QR) → etiqueta */
const CAMPOS = [
  ['n', 'Nombre completo'],
  ['c', 'Cargo'],
  ['a', 'Área'],
  ['id', 'Código de empleado'],
  ['ced', 'Cédula'],
  ['t', 'Teléfono'],
  ['s', 'Tipo de sangre'],
  ['en', 'Contacto de emergencia'],
  ['et', 'Teléfono de emergencia'],
  ['em', 'Fecha de emisión'],
  ['v', 'Válido hasta'],
  ['f', 'Foto (enlace, opcional)']
];

function b64urlEncode(str) {
  const bytes = new TextEncoder().encode(str);
  let bin = '';
  bytes.forEach(b => { bin += String.fromCharCode(b); });
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}
function b64urlDecode(s) {
  s = s.replace(/-/g, '+').replace(/_/g, '/');
  while (s.length % 4) s += '=';
  const bin = atob(s);
  const bytes = Uint8Array.from(bin, c => c.charCodeAt(0));
  return new TextDecoder().decode(bytes);
}
/* formato compacto: "1~valor~valor~…" en el orden de CAMPOS, para que el QR sea pequeño y fácil de leer */
function encodeEmpleado(d) {
  const vals = CAMPOS.map(([k]) => String(d[k] || '').replace(/~/g, '-').trim());
  while (vals.length && !vals[vals.length - 1]) vals.pop();
  return b64urlEncode('1~' + vals.join('~'));
}
function decodeEmpleado(s) {
  try {
    const parts = b64urlDecode(s).split('~');
    if (parts.shift() !== '1') return null;
    const o = {};
    CAMPOS.forEach(([k], i) => { if (parts[i]) o[k] = parts[i]; });
    return o.n ? o : null;
  } catch (e) { return null; }
}
function carnetBase(custom) {
  if (custom) return custom.replace(/#.*$/, '').replace(/\/?$/, '/');
  return new URL('./', location.href).href;
}
function urlEmpleado(d, base) { return carnetBase(base) + '#e=' + encodeEmpleado(d); }
function urlEmpresa(base) { return carnetBase(base) + '#empresa'; }

/* QR como SVG (librería qrcode-generator, MIT) */
function qrSvg(text, ec) {
  const q = qrcode(0, ec || 'M');
  q.addData(text);
  q.make();
  const n = q.getModuleCount(), m = 2;
  let d = '';
  for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) if (q.isDark(r, c)) d += `M${c + m} ${r + m}h1v1h-1z`;
  const S = n + m * 2;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${S} ${S}" shape-rendering="crispEdges"><rect width="${S}" height="${S}" fill="#fff"/><path d="${d}" fill="#000"/></svg>`;
}
const esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const iniciales = n => String(n || '').trim().split(/\s+/).filter(Boolean).slice(0, 2).map(w => w[0].toUpperCase()).join('');
const fmtFecha = v => { if (!/^\d{4}-\d{2}-\d{2}$/.test(v || '')) return v || ''; const [y, m, d] = v.split('-'); return `${d}/${m}/${y}`; };
