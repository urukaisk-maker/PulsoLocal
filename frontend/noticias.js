'use strict';

const soloDemo = document.documentElement.dataset.mode === 'pages';
const demo = soloDemo || new URLSearchParams(location.search).get('demo') === '1';
const estado = document.querySelector('#estado');
const publicaciones = document.querySelector('#publicaciones');
const filtros = document.querySelector('.filtros');
const botones = [...filtros.querySelectorAll('button')];
const fechaLocal = new Intl.DateTimeFormat('es-ES', { dateStyle: 'medium', timeZone: 'UTC' });
let noticias = [];

function texto(tag, contenido, clase) {
  const elemento = document.createElement(tag);
  elemento.textContent = contenido;
  if (clase) elemento.className = clase;
  return elemento;
}

function mostrar(tipo) {
  const visibles = noticias.filter(noticia => tipo === 'all' || tipo === noticia.tipo);
  publicaciones.replaceChildren(...visibles.map(noticia => {
    const articulo = document.createElement('article');
    const datos = document.createElement('div');
    const aviso = noticia.tipo === 'aviso';
    datos.className = 'metadatos';
    datos.append(texto('span', aviso ? 'Aviso' : 'Noticia', aviso ? 'etiqueta aviso-tipo' : 'etiqueta'));
    if (noticia.barrio) datos.append(texto('span', noticia.barrio));
    const fecha = new Date(`${noticia.fecha}T00:00:00Z`);
    if (/^\d{4}-\d{2}-\d{2}$/.test(noticia.fecha) && !Number.isNaN(fecha.valueOf())) {
      const time = texto('time', fechaLocal.format(fecha));
      time.dateTime = noticia.fecha;
      datos.append(time);
    }
    articulo.append(datos, texto('h3', noticia.titulo), texto('p', noticia.resumen));
    return articulo;
  }));
  estado.textContent = visibles.length ? '' : tipo === 'all'
    ? 'Aún no hay publicaciones.' : 'No hay publicaciones de este tipo.';
}

if (demo && !soloDemo) {
  document.querySelector('#modo-demo').hidden = false;
  const enlace = document.querySelector('#enlace-modo');
  enlace.textContent = 'Salir de la demostración';
  enlace.href = './';
}

botones.forEach(boton => boton.addEventListener('click', () => {
  botones.forEach(item => item.setAttribute('aria-pressed', String(item === boton)));
  mostrar(boton.dataset.tipo);
}));

estado.textContent = 'Cargando publicaciones…';
fetch(demo ? './demo.json' : document.documentElement.dataset.feed)
  .then(respuesta => {
    if (!respuesta.ok) throw new Error('Servicio no disponible');
    return respuesta.json();
  })
  .then(respuesta => {
    if (!Array.isArray(respuesta.data)) throw new Error('Respuesta inesperada');
    noticias = respuesta.data.filter(noticia => noticia && ['aviso', 'noticia'].includes(noticia.tipo)
      && typeof noticia.titulo === 'string' && typeof noticia.resumen === 'string');
    filtros.hidden = !noticias.length;
    mostrar('all');
  })
  .catch(() => {
    estado.textContent = demo
      ? 'No se pudo abrir la demostración.'
      : 'La actualidad no está disponible en este momento.';
  });
