// Sólo para una instalación dev nueva y desechable. Crea datos de prueba.
import assert from 'node:assert/strict';

const web = `http://127.0.0.1:${process.env.WEB_PORT || 8080}`;
const cms = `http://127.0.0.1:${process.env.CMS_PORT || 8081}`;
let token;

async function directus(path, body) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(`${cms}${path}`, {
    method: body === undefined ? 'GET' : 'POST',
    headers,
    body: JSON.stringify(body),
  });
  if (!res.ok) {
    const payload = await res.json().catch(() => null);
    const code = payload?.errors?.[0]?.extensions?.code;
    assert.fail(`${path}: HTTP ${res.status}${code ? ` (${code})` : ''}`);
  }
  return (await res.json()).data;
}

assert.match(await (await fetch(web)).text(), /Pulso.*Local/);
const demoFixture = await fetch(`${web}/demo.json`);
assert.equal(demoFixture.status, 200, 'Caddy sirve el fixture de la demo local');
assert.ok((await demoFixture.json()).data.length > 0);
assert.equal((await fetch(`${web}/api/server/health`)).status, 404);
assert.equal((await fetch(`${web}/api/noticias`, { method: 'POST' })).status, 404);

const login = await directus('/auth/login', {
  email: process.env.DIRECTUS_ADMIN_EMAIL,
  password: process.env.DIRECTUS_ADMIN_PASSWORD,
  mode: 'json',
});
token = login.access_token;
assert.ok(token);
const field = (name, type) => ({ field: name, type, schema: {}, meta: {} });
const campos = [field('titulo', 'string'), field('resumen', 'text'), field('tipo', 'string'),
  field('barrio', 'string'), field('fecha', 'date')];
await directus('/collections', { collection: 'noticias_publicadas', meta: {}, schema: {}, fields: campos });
await directus('/collections', { collection: 'noticias_borradores', meta: {}, schema: {},
  fields: [...campos, field('nota_interna', 'string')] });
const policies = await directus('/policies?filter[name][_eq]=%24t%3Apublic_label');
assert.equal(policies.length, 1);
await directus('/permissions', {
  policy: policies[0].id,
  collection: 'noticias_publicadas',
  action: 'read',
  fields: ['*'],
});
const base = { resumen: 'Texto editorial de prueba.', tipo: 'noticia', barrio: 'Centro', fecha: '2026-12-10' };
const publicado = await directus('/items/noticias_publicadas', { ...base, titulo: 'Artículo público' });
await directus('/items/noticias_borradores', { ...base, titulo: 'Artículo pendiente', nota_interna: 'Nota no pública' });

const cmsPublico = await fetch(`${cms}/items/noticias_publicadas?fields=*`);
assert.equal(cmsPublico.status, 200, 'Lectura anónima de noticias en Directus');
const { data: resultadosCms } = await cmsPublico.json();
assert.deepEqual(resultadosCms.map(({ id }) => id), [publicado.id]);
assert.equal('nota_interna' in resultadosCms[0], false);
const cmsPrivado = await fetch(`${cms}/items/noticias_borradores`);
assert.equal(cmsPrivado.status, 403, 'Los borradores no son visibles sin sesión');

const resultado = await fetch(`${web}/api/noticias?fields=*&limit=0&access_token=${encodeURIComponent(token)}`, {
  headers: { Authorization: `Bearer ${token}`, Cookie: `directus_session_token=${token}` },
});
assert.equal(resultado.status, 200, 'Lectura de noticias desde Caddy');
assert.match(resultado.headers.get('content-security-policy'), /frame-ancestors 'none'/);
assert.deepEqual((await resultado.json()).data, [{ id: publicado.id, titulo: publicado.titulo, ...base }]);
console.log('OK: portal, API de sólo lectura y moderación de borradores');
