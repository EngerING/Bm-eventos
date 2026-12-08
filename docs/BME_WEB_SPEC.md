# BM Eventos (BME) · Especificación de la web

> Documento de referencia para desarrollo. Describe **qué hace y cómo se ve** la versión actual de la web (`bme_web7.html`), sección por sección, para que se pueda reconstruir o migrar (por ejemplo a un framework, a WordPress o a un sitio con backend) sin perder contenido, estilo ni comportamiento.
>
> Fuente: `bme_web7.html` (una sola página, HTML + CSS + JS en línea, sin dependencias externas). Idioma base: español (`lang="es"`), con traducción a inglés en el cliente.

---

## 1. Resumen

| Dato | Valor |
|---|---|
| Marca | BM Eventos (BME) · "High Level Experience in Dom Rep" |
| Lema | "Hacemos que suceda" / "We make it happen" |
| Qué venden | Renta, montaje y operación de **truss, luces, sonido, pantallas y tarimas**, más diseño de iluminación (LD) y de sonido (SD) |
| Clientes | Conciertos, eventos corporativos, bodas, festivales, eventos especiales |
| Plazas | Santiago (base), Santo Domingo, Punta Cana, Orlando FL |
| Teléfono | 809-735-9619 · WhatsApp `18097359619` |
| Web | https://www.bme.com.do |
| Redes | Instagram `@bmeventos` · Facebook `bmeventosrd` · Twitter `bmeventosrd` |
| Tipo de sitio | One‑page con anclas, tema oscuro por defecto (claro opcional), bilingüe ES/EN, modo admin de demostración con `localStorage` |

### Requisitos no funcionales logrados (mantenerlos)
- Lighthouse móvil ~97 de rendimiento, 100 de accesibilidad.
- Sin peticiones a terceros para fuentes (fuentes incrustadas en WOFF2).
- Imágenes en WebP con versión `-sm` (480w) y grande (786w) vía `srcset`.
- Respeta `prefers-reduced-motion` (desactiva animaciones, carrusel y tilt).
- `:focus-visible` visible en todo; `aria-label` en botones de icono.
- Trabajo no urgente diferido con `requestIdleCallback` (`whenIdle`).

---

## 2. Estructura de archivos y assets

```
bme_web7.html
img/
  favicon-32.png, favicon-64.png, apple-touch-icon.png
  logo-bme.webp                 # logo / badge redondo (también incrustado en base64)
  bme-servicios.png             # banner "truss · luces · sonido · pantallas · tarimas" (sección Nosotros)
  iconos/  truss|luces|sonido|pantallas|tarimas .webp   # íconos de servicio (136×140)
  clientes/ sdconcerts|gamal|porsche|puntacana|sti|marypily .webp  # logos redondos 64×64
  hero/   <CODIGO>.webp + <CODIGO>-sm.webp   # fotos del hero con duotono ámbar ya aplicado
  ig/     <CODIGO>.webp + <CODIGO>-sm.webp   # fotos de publicaciones de Instagram (visor + miniatura)
bme_icono_redondo_512.png       # ícono redondo de la marca, 512 px
```

En `bme_web7.html` el logo, los íconos de servicio, los logos de clientes, el banner de Nosotros y las fuentes están **incrustados como data URI**. En una migración, usar los archivos de `img/` en su lugar.

Códigos de Instagram con foto local: `DUbJBLFjnnW, DYfgmt7Jxif, DZDOiB4uXO0, DaiiYn9uOB0, Db05ZBWHJdQ, DeR1-LBR0lG, DeSFKhWHIm2, DfqmPlAtuLT, DgQm4fmxJ2D`.
Fotos del hero: `DeR1-LBR0lG` (inicial, precargada), `Db05ZBWHJdQ`, `DeSFKhWHIm2`, `DaiiYn9uOB0`.

---

## 3. Diseño visual (design tokens)

### 3.1 Colores

| Token | Oscuro (por defecto) | Claro (`html[data-theme="light"]`) | Uso |
|---|---|---|---|
| `--amber` | `#F7B018` | igual | Color de marca: botones, bordes activos, acentos |
| `--yellow` | `#FFCC00` | igual | Hover de botón principal, cifras |
| `--gold` | `#F1C40F` | igual | Reserva |
| `--bg` | `#000` | `#ffffff` | Fondo |
| `--bg2` | `#0b0b0b` | `#f4f3ef` | Fondo alterno de secciones |
| `--card` | `#121212` | `#ffffff` | Tarjetas |
| `--line` | `rgba(255,255,255,.09)` | `rgba(0,0,0,.14)` | Bordes y divisores |
| `--txt` | `#f2f2f2` | `#141414` | Texto |
| `--mut` | `#9b9b9b` | `#555` | Texto secundario |
| `--acc` | `var(--amber)` | `#8A5A00` | Acento de texto (más oscuro en claro por contraste) |
| `--num` | `var(--yellow)` | `#8A5A00` | Cifras |
| `--hi` | `#fff` | `#000` | Texto de máximo contraste |
| `--soft` | `#cfcfcf` | `#333` | Texto suave |
| `--nav` | `rgba(0,0,0,.86)` | `rgba(255,255,255,.92)` | Fondo del header (con `backdrop-filter: blur(12px)`) |
| `--util` | `#0d0d0d` | `#efeee9` | Barra superior |
| `--field` | `#0b0b0b` | `#fff` | Inputs |
| `--hover` | `#0f0c04` | `#fff7e3` | Hover de tarjetas de servicio |

- La clase `.dark-zone` fuerza la paleta oscura aunque el tema sea claro (se usa en hero, visor, modales y paneles admin).
- Verde WhatsApp: `#25D366`.
- Fondos de sección con brillo ámbar: `radial-gradient(ellipse … rgba(247,176,24,.16) …)` en `#servicios`, `#cobertura`, `#contacto`.
- Los colores `--amber` y `--yellow` se pueden cambiar desde Admin → Ajustes.

### 3.2 Tipografía

| Rol | Pila | Uso |
|---|---|---|
| `--fh` (títulos) | Eurostile Extended → **Michroma** (OFL, incrustada) → fallback Arial con `size-adjust:144%` | `h1–h4`, kickers, botones, menú, etiquetas. Siempre MAYÚSCULAS, `font-weight:400`, `letter-spacing` amplio |
| `--fb` (cuerpo) | Eurostile → **Saira** 300–700 (OFL, incrustada) → fallback Arial `size-adjust:102.5%` | Texto, formularios |

- `line-height` cuerpo 1.6; títulos 1.15.
- H1 hero: `clamp(2rem, 5.2vw, 4.4rem)`, máx. 17ch. H2 de sección: `clamp(1.6rem, 3.4vw, 2.8rem)`, máx. 22ch.
- **Kicker**: Michroma `.7rem`, `letter-spacing:.35em`, color `--acc`, precedido de una raya ámbar de 22×2 px que crece al aparecer.

### 3.3 Layout

- Contenedor `.wrap`: `width: min(1240px, 92vw)`, centrado.
- Secciones: `padding: 110px 0` (80px en móvil).
- Cabecera de sección `.sh`: flex, título a la izquierda y texto o botón a la derecha.
- Esquinas **rectas** (sin `border-radius`) en todo excepto badge, logos de clientes y botones flotantes (círculos).

### 3.4 Botones

| Clase | Estilo |
|---|---|
| `.btn` | Michroma `.72rem`, MAYÚSCULAS, `letter-spacing:.18em`, `padding:1rem 1.7rem`; destello blanco diagonal que cruza al hacer hover |
| `.btn-a` (primario) | Fondo ámbar, texto negro; hover amarillo + `box-shadow: 0 0 40px rgba(247,176,24,.4)` |
| `.btn-o` (contorno) | Transparente, borde `--outline-w`; hover borde y texto ámbar |
| `.chip` | Filtro: borde fino; activo/hover fondo ámbar y texto negro |
| `.tag` | Etiqueta MAYÚSCULAS `.66rem` con borde y texto `--acc` |

### 3.5 Breakpoints

| Ancho | Cambios |
|---|---|
| > 1380 px | Menú con `gap:1.3rem` |
| 1001–1380 px | Menú compacto; a ≤1280 se oculta el botón "Cotizar" del header |
| ≤ 1000 px | Menú hamburguesa desplegable; grids a 2 columnas; fases, nosotros y contacto a 1 columna |
| ≤ 620 px | Todo a 1 columna (servicios, trabajos, cifras, cobertura, sucursales, formularios); oculta textos `.hide-s` de la barra superior; badge 46 px; FAB WhatsApp 50 px; oculta botón "volver arriba" |

---

## 4. Estructura de la página (orden de arriba a abajo)

Cada texto marcado con `[clave]` es **editable** desde el modo admin (atributo `data-edit="clave"`) y tiene traducción en inglés.

### 4.0 Barra de progreso de scroll
Línea fija de 3 px arriba (`#prog`), degradado ámbar → amarillo con brillo, `scaleX` según el scroll.

### 4.1 Barra utilitaria (`.util`)
Altura 38 px.
- Izquierda `[util_txt]`: "High Level Experience in Dom Rep · Punta Cana · Santo Domingo · Santiago · Orlando FL" (oculto en móvil).
- Derecha: 📞 teléfono (`tel:`), "WhatsApp" (`wa.me`), "@bmeventos" (Instagram), botón **Admin**.

### 4.2 Header (`header.nav`)
Sticky, 78 px, fondo translúcido con blur.
- **Marca**: badge redondo 56 px con el logo + anillo cónico ámbar girando (3.6 s) + halo que pulsa (3.2 s); al hover rota −14° y escala 1.1. Texto "BM Eventos / High Level Experience" (oculto en el header, visible en el footer).
- **Menú**: Servicios · Trabajos · Equipos · Cobertura · Sucursales · Nosotros · Contacto. El enlace de la sección visible se marca con subrayado ámbar (scroll‑spy, umbral 160 px).
- **Derecha**: botón idioma `ES / EN`, botón tema ☀/☾ (44×44), botón **Cotizar** → `#contacto`.
- Hamburguesa ☰ en ≤1000 px; se cierra al tocar fuera o al elegir un enlace.

### 4.3 Hero (`#inicio`, `.dark-zone`)
Altura `calc(100vh - 116px)`, contenido abajo a la izquierda.

Capas de fondo (de atrás hacia adelante):
1. **Slideshow** de 4 fotos reales con duotono ámbar (`img/hero/`), opacidad .62, efecto Ken Burns (escala 1.12 → 1.02 en 12 s), fundido de 1.8 s, cambia cada 7 s. Las 3 extra se cargan en idle tras 2.5 s.
2. Trama de puntos (halftone) 5×5 px.
3. **Canvas `#beams`**: 7 haces de luz ámbar desde una barra de truss superior que oscilan y siguen levemente el ratón, 2 haces blancos desde abajo, 120 partículas de polvo subiendo. ~30 fps, se pausa fuera de pantalla o con la pestaña oculta. `mix-blend-mode: screen`.
4. Degradados oscuros izquierda→derecha y abajo→arriba para legibilidad.
5. Línea "scan" ámbar de 3 px que barre el borde inferior (4.5 s).

Contenido (entra escalonado con `translateY(40px)` → 0):
- Kicker `[hero_kicker]`: "High Level Experience in Dom Rep"
- H1 `[hero_title]`: "Diseñamos, montamos y operamos **tu escenario**." (las palabras en `<b>` llevan brillo dorado animado)
- Párrafo `[hero_text]`: "Truss, luces, sonido, pantallas y tarimas, más diseño de iluminación (LD) y de sonido (SD), para conciertos, eventos corporativos y bodas en Punta Cana, Santo Domingo, Santiago y Orlando, Florida."
- Tagline `[hero_tag]`: "Diseños que imponen, personal técnico que responde."
- Botones: **Solicitar cotización →** (`#contacto`, primario) · **Ver trabajos** (`#trabajos`, contorno)
- Fila de 5 íconos (54 px) con etiqueta: truss · luces · sonido · pantallas · tarimas. Flotan (bob 3 s escalonado); hover escala y rota.
- Parallax: al hacer scroll, el contenido baja a 0.25× y se desvanece.

### 4.4 Cotización rápida (`.quick`)
Franja ámbar con texto negro, grid de 5 columnas.
- Título "Cotiza en un minuto"
- Campos: Nombre (texto, requerido) · Tipo de evento (select: Concierto, Corporativo, Boda, Festival, Fiesta privada, Otro) · Fecha (date)
- Botón negro "Iniciar cotización" → abre WhatsApp (ver §5.6).

### 4.5 Clientes (`.clients`)
Etiqueta "Han trabajado con nosotros" + **carrusel infinito** (marquee 32 s, se pausa al hover, máscara de fundido en los bordes; la lista se duplica por JS con `aria-hidden`).

| Cliente | Enlace | Logo |
|---|---|---|
| SD Concerts | instagram.com/sdconcerts | `clientes/sdconcerts.webp` |
| Gamal | instagram.com/gamalrd | `clientes/gamal.webp` |
| AZ Films | (sin enlace) | círculo de texto "AZ FILMS" |
| Porsche | instagram.com/porsche | `clientes/porsche.webp` |
| Puntacana Resort | instagram.com/puntacanaresort | `clientes/puntacana.webp` |
| STI Racket Club | instagram.com/stiracketclub | `clientes/sti.webp` |
| Event Studio MaryPily | instagram.com/marypilyeventstudio | `clientes/marypily.webp` |

Logos circulares 56 px (48 en móvil), `grayscale(.35)`; hover: color completo, escala 1.12, rotación −6° y halo ámbar. En móvil se ocultan los nombres.

### 4.6 Servicios (`#servicios`)
- Kicker "Servicios" · H2 `[svc_title]` "Todo el equipo técnico, una sola empresa." · `[svc_text]` "Rentamos, instalamos y operamos el equipo que tu evento necesita, con técnicos propios en cada montaje."
- Grid de 5 tarjetas (`.svc`, separadas por línea de 1 px), ícono 72 px + título + texto. Hover: fondo `--hover` y barra ámbar inferior que se dibuja de izquierda a derecha; además tilt 3D.

| Servicio | Texto |
|---|---|
| Truss `[s1]` | Estructuras de aluminio, torres, parrillas y techos para colgar iluminación, sonido y pantallas con seguridad. |
| Luces `[s2]` | Cabezas móviles, wash, beams, PAR LED, efectos y control DMX con diseño de iluminación a la medida. |
| Sonido `[s3]` | Line arrays, subwoofers, monitores y consolas digitales para eventos de cualquier tamaño. |
| Pantallas `[s4]` | Pantallas LED de interior y exterior, procesamiento de video y operación de contenidos. |
| Tarimas `[s5]` | Escenarios modulares, pasarelas y plataformas a la altura y medida que necesites. |

**Fase "Antes del evento"** (grid 1 : 1.4)
- `[pre_title]` "Planificación técnica" · `[pre_text]` "Visitamos el lugar, diseñamos la iluminación y el sonido, modelamos el montaje en 3D y te entregamos un presupuesto claro antes de cargar el primer equipo."
- 8 ítems con ícono SVG de línea ámbar: Visita técnica · Diseño de luces (LD) · Diseño de sonido (SD) · Diseño 3D del montaje · Presupuesto detallado · Planos y rigging · Previsualización · Pruebas de equipo.

**Fase "Durante el evento"**
- `[on_title]` "Montaje y operación" · `[on_text]` "Nuestro equipo monta, opera y desmonta. Tú te ocupas de tus invitados; nosotros, de que todo funcione."
- 3 ítems: Técnicos propios · Transporte y logística · Operación en vivo.

### 4.7 Trabajos (`#trabajos`, fondo `--bg2`)
- Kicker "Nuestro trabajo" · H2 `[work_title]` "Eventos que hemos hecho realidad." · `[work_text]` "Montajes recientes publicados en nuestro Instagram. Filtra por tipo de evento, servicio, ciudad o año, y toca una foto para verla en grande."
- **Filtros** (chips, multiselección, se generan de los datos): Tipo de evento · Servicio · Ciudad · Año.
- **Buscador** "Buscar artista, cliente o lugar…" (debounce 180 ms, ignora acentos y mayúsculas; busca en título ES/EN, lugar, crédito, descripción, tipo).
- Contador "N de M trabajos" + enlace "Limpiar filtros" cuando hay filtros activos. Vacío: "No hay trabajos con esos filtros."
- **Grid** de 3 columnas de tarjetas, ordenadas por fecha descendente. Cada tarjeta:
  - Foto 16:10 (`cursor: zoom-in`, zoom 1.06 al hover) con `object-position` por trabajo; insignia "Reciente" si la fecha tiene < 45 días; contador "N fotos" si hay más de una.
  - Tags: tipo + servicios.
  - Título, meta "Ciudad · mes año", "Producción / cliente: …".
  - Botón "+ Ver detalles" / "− Ocultar" que despliega la descripción y "Ver en Instagram ↗".
  - Clic en la foto abre el **visor** (§5.4).
  - Si la imagen falla, se genera una imagen SVG de ejemplo (escenario con haces) como respaldo.

Datos iniciales (`REAL`), ver §6.1.

### 4.8 Equipos (`#equipos`)
- Kicker "Equipos" · H2 `[eq_title]` "Inventario para renta." · botón "Solicitar cotización".
- Lista en 2 columnas, cada ítem con título ámbar en MAYÚSCULAS y texto:

| Categoría | Texto |
|---|---|
| Iluminación `[e1]` | Cabezas móviles beam, spot y wash, PAR LED RGBW, barras LED, strobes, máquinas de humo y haze, consolas DMX. |
| Truss y rigging `[e2]` | Truss cuadrado y triangular, torres con elevador, bases, motores y accesorios de carga certificados. |
| Sonido `[e3]` | Sistemas line array, subwoofers, monitores de piso, microfonía inalámbrica y consolas digitales. |
| Pantallas LED `[e4]` | Módulos LED de interior y exterior, procesadores de video, switchers y servidores de medios. |
| Tarimas `[e5]` | Plataformas modulares de altura regulable, pasarelas, escaleras, faldones y barandas. |
| Energía y cableado `[e6]` | Distribución eléctrica, cableado de señal y planta de respaldo según el tamaño del evento. |

### 4.9 Cifras (sin id, `padding-top:0`)
4 bloques con contador animado (1.6 s, easing cúbico, formato `es-DO` / `en-US`) al entrar en pantalla. Borde superior ámbar degradado.

| Cifra | Etiqueta |
|---|---|
| 30 `[n0]` | Años en escenarios (desde los 90) `[n0l]` |
| 1497 `[n1]` | Eventos organizados |
| 1821 `[n2]` | Clientes satisfechos |
| 14100 `[n3]` | Seguidores en Instagram `[n3l]` |

### 4.10 Cobertura (`#cobertura`)
- Kicker "Cobertura" · H2 `[loc_title]` "Donde estés, montamos." · `[loc_text]` "Equipos y personal técnico en las principales plazas del país, y presencia en Florida para producciones en Estados Unidos."
- 4 columnas:

| Etiqueta | Ciudad | Texto |
|---|---|---|
| Base | Santiago | `[l1]` Donde nació BME. Arcángel, Rawayana y Pádel por una Causa en 2026. |
| Capital | Santo Domingo | `[l2]` Lanzamientos corporativos, conciertos y grandes eventos nacionales. |
| Este | Punta Cana | `[l3]` Bodas de destino, resorts y eventos especiales como el Owners Weekend en Puntacana Resort. |
| EE. UU. | Orlando, FL | `[l4]` Producción técnica para eventos en Florida. |

- **Premio** (caja con borde izquierdo ámbar, 🏆): `[aw_title]` "Mejor Producción Técnica para Eventos Masivos · 2026" · `[aw_text]` "Premio de los Latin American Wedding & MICE Awards (LAWA), capítulo República Dominicana, Región Norte. Un reflejo de la pasión y el compromiso de todo nuestro equipo." · botón "Ver publicación" → https://www.instagram.com/p/DZDOiB4uXO0/

### 4.11 Sucursales (`#sucursales`, fondo `--bg2`)
- Kicker "Sucursales" · H2 `[br_title]` "Visítanos. Te llevamos con GPS." · `[br_text]` "Toca el botón y abre la dirección en Google Maps, Waze, Apple Maps o cualquier app de mapas de tu celular."
- Grid de tarjetas (columnas = nº de sucursales, máx. 3). Cada tarjeta:
  - **Mapa** Google embebido (iframe lazy, 16:10, borde inferior ámbar).
  - "Sucursal" · nombre de ciudad · dirección con pin.
  - Botón grande "**Abrir en mi app de mapas**" con halo pulsante.
  - Enlaces directos: Google Maps · Waze · Apple Maps · Uber (si hay coordenadas).
  - Acciones: "Compartir ubicación" · "Copiar dirección".
- En modo admin, si hay < 3 sucursales aparece una tarjeta punteada "+ Agregar sucursal" que abre Ajustes.

Datos y enlaces: §6.3 y §5.5.

### 4.12 Instagram (`#instagram`, fondo `--bg2`)
- Kicker "@bmeventos" · H2 `[ig_title]` "Lo último en Instagram." · botón "Seguir en Instagram".
- Grid 4×2 de miniaturas cuadradas (2 columnas en ≤1000 px). Hover: zoom, oscurece y muestra el título; ▶ en las que son reels. Cada una enlaza a la publicación (nueva pestaña). Datos en §6.2.

### 4.13 Nosotros (`#nosotros`, fondo `--bg2`)
Grid 2 columnas: imagen `bme-servicios.png` (1639×267) | texto.
- Kicker "Nosotros" · H2 `[ab_title]` "Crecemos al ritmo del entretenimiento en vivo."
- `[ab_p1]` Empezamos como DJs en Santiago de los Caballeros a mediados de los 90. Lo que comenzó como pasión se convirtió en empresa, con una meta clara: tener el mejor equipo de la isla.
- `[ab_p2]` Hoy BME acompaña conciertos, eventos corporativos y bodas con truss, luces, sonido, pantallas y tarimas, más diseño de iluminación y sonido, desde Santiago, Santo Domingo, Punta Cana y Orlando, Florida.
- `[ab_p3]` Detrás de cada montaje hay un equipo comprometido y orgulloso de representar el talento dominicano: el corazón de BM Eventos.
- Tagline `[ab_tag]` "BM Eventos · Hacemos que suceda."

### 4.14 Contacto (`#contacto`)
Grid 1 : 1.2.
- Izquierda: Kicker "Cotiza tu evento" · H2 `[ct_title]` "Hablemos de tu próximo evento." · teléfono grande en ámbar (`tel:`) · `[ct_text]` "Llámanos o escríbenos por WhatsApp. Respondemos con una propuesta técnica y presupuesto." · botones **WhatsApp** y **Llamar**.
- Derecha: formulario `#quoteForm`:
  - Nombre* · Teléfono* (tel)
  - Tipo de evento* (select) · Fecha* (date)
  - Lugar / ciudad · Cantidad de personas (number ≥1)
  - Servicios: checkboxes con estilo de chip (Truss, Luces, Sonido, Pantallas, Tarimas), marcado = fondo ámbar
  - Detalles del evento (textarea 3 filas)
  - Botón "**Enviar por WhatsApp**"

### 4.15 Footer
Badge 64 px + "BM Eventos / Hacemos que suceda" · "Tel. 809-735-9619 · Sucursales · Punta Cana · Santo Domingo · Santiago · Orlando FL · bme.com.do" · redes: Facebook · Instagram · Twitter.

### 4.16 Elementos flotantes
- **FAB WhatsApp**: círculo verde 56 px abajo a la derecha, onda pulsante (2.8 s), hover escala 1.1.
- **Volver arriba** ↑: círculo ámbar 44 px encima del de WhatsApp, aparece tras bajar una pantalla (oculto en móvil).
- **Toast**: aviso ámbar centrado abajo, 2.6 s.

---

## 5. Comportamiento e interacciones

### 5.1 Tema claro / oscuro
- Por defecto según `prefers-color-scheme`; se guarda en `localStorage.bme_theme`.
- Cambia `html[data-theme]`, el ícono (☀ en oscuro, ☾ en claro), `aria-pressed` y `meta[name=theme-color]`.

### 5.2 Idioma ES / EN
- Se guarda en `localStorage.bme_lang`; cambia `html[lang]` y `document.title` (ES: "BME — Truss · Luces · Sonido · Pantallas · Tarimas", EN: "BME — Truss · Lighting · Audio · Screens · Staging").
- Textos fijos: diccionario `EN` (español → inglés) aplicado a nodos de texto y a `placeholder`, `aria-label`, `title`, `alt`.
- Textos editables: diccionario `EN_EDIT` por clave `data-edit` (ver §7).
- Trabajos: usan `titulo_en` / `desc_en` si existen. Fechas con `toLocaleDateString('es-DO' | 'en-US')`.

### 5.3 Animaciones
- **Reveal**: elementos `.reveal` entran (opacidad 0 → 1, `translateY(30px)` → 0, 0.9 s) al cruzar 20 % de visibilidad; sus hijos entran escalonados (80 ms).
- **Tilt 3D** (solo dispositivos con hover): tarjetas de trabajo, servicio y sucursal se inclinan hasta ±3° siguiendo el cursor, con un foco de luz ámbar radial bajo el puntero.
- Todo se desactiva con `prefers-reduced-motion: reduce`.

### 5.4 Visor de fotos (`#lb`)
Pantalla completa negra 94 %. Flechas ‹ ›, teclado (←, →, Esc), deslizar en móvil (> 50 px), clic fuera para cerrar. Pie: "Título · i/N".

### 5.5 Sucursales y mapas
Para cada sucursal, con `q = coordenadas` si existen o `dirección + ", República Dominicana"`:

| Destino | URL |
|---|---|
| Mapa embebido | `https://maps.google.com/maps?q={q}&z=16&hl={lang}&output=embed` |
| Google Maps (ruta) | `https://www.google.com/maps/dir/?api=1&destination={q}` |
| Waze | `https://waze.com/ul?ll={lat,lng}&navigate=yes` (o `?q={dirección}&navigate=yes`) |
| Apple Maps | `https://maps.apple.com/?daddr={q}&dirflg=d` |
| Android (cualquier app) | `geo:{lat,lng}?q={lat,lng}(BM Eventos {ciudad})` |
| Uber | `https://m.uber.com/ul/?action=setPickup&pickup=my_location&dropoff[latitude]=…&dropoff[longitude]=…&dropoff[nickname]=BM Eventos {ciudad}` |
| Compartir | `https://www.google.com/maps/search/?api=1&query={q}` |

- **"Abrir en mi app de mapas"**: en Android navega a `geo:` (el sistema ofrece todas las apps instaladas). En el resto abre una **hoja inferior** (`#mapSheet`, centrada en escritorio) "Elige tu app de mapas" con Google Maps, Waze, Apple Maps, Uber, Compartir ubicación y Copiar dirección. Cierra con ×, Esc o clic fuera.
- **Compartir**: `navigator.share` y, si no existe, copia.
- **Copiar**: copia "BM Eventos · Ciudad · Dirección\n{enlace}" al portapapeles y muestra el toast "Dirección copiada".

### 5.6 Cotización por WhatsApp
Ambos formularios abren `https://wa.me/{wa}?text=…` en una pestaña nueva con un mensaje por líneas (se omiten las vacías):
```
Hola BME, quiero cotizar un evento.
Nombre: …
Teléfono: …        (solo formulario completo)
Tipo: …
Fecha: …
Lugar: …
Personas: …
Servicios: Truss, Luces, …
Detalles: …
```
En inglés las etiquetas se traducen ("Hi BME, I would like a quote for an event.", "Name", "Phone", …).

### 5.7 Teléfono y WhatsApp
Todo elemento `.js-phone` muestra el teléfono; `.js-tel` enlaza a `tel:+{wa}`; `.js-wa` a `https://wa.me/{wa}`. Ambos se configuran en Ajustes.

### 5.8 SEO
- `<meta name="description">`: "BM Eventos: truss, luces, sonido, pantallas y tarimas en Punta Cana, Santo Domingo, Santiago y Orlando FL."
- JSON‑LD `LocalBusiness` "BM Eventos (BME)" con teléfono `+1-809-735-9619`, `sameAs` Instagram y Facebook, y dos `department` (Santiago con `geo` y Punta Cana).
- Favicons 32/64 px y `apple-touch-icon`. `theme-color` #000 / #fff según tema.
- Preload de la imagen hero inicial con `fetchpriority="high"`.

---

## 6. Datos

### 6.1 Trabajos (`REAL`)

| id | Título | Tipo | Fecha | Ciudad | Crédito | Servicios | Instagram |
|---|---|---|---|---|---|---|---|
| ig-arcangel | Arcángel en concierto | Conciertos | 2026-11-12 | Santiago | SD Concerts | Truss, Luces, Sonido, Pantallas, Tarimas | /p/DfqmPlAtuLT (+ /p/Dfql-UhNynh) |
| ig-rawayana | Rawayana en Santiago | Conciertos | 2026-10-09 | Santiago | Gamal RD | Truss, Luces, Sonido, Pantallas | /reel/DeR1-LBR0lG |
| ig-rawayana-after | After de Rawayana | Eventos especiales | 2026-10-09 | Santiago | Gamal RD | Luces, Sonido | /p/DeSFKhWHIm2 (+ /p/DeR13Wjh5X4) |
| ig-juegos | Juegos Centroamericanos y del Caribe 2026 | Eventos especiales | 2026-08-09 | Santo Domingo | AZ Films · Alberto Zayas | Truss, Luces, Sonido, Pantallas, Tarimas | /p/Db05ZBWHJdQ |
| ig-mundial | Owners Weekend · FIFA Edition 2026 | Eventos especiales | 2026-07-08 | Punta Cana | Event Studio MaryPily · Puntacana Resort | Luces, Sonido, Pantallas | /marypilyeventstudio/reel/DaiiYn9uOB0 |
| ig-porsche | Lanzamiento del nuevo Porsche 911 | Corporativos | 2026-05-18 | — | Porsche | Truss, Luces, Sonido, Pantallas | /reel/DYfgmt7Jxif |
| ig-padel | Pádel por una Causa | Corporativos | 2026-02-06 | Santiago | STI Racket Club | Truss, Sonido, Pantallas, Tarimas | /reel/DUbJBLFjnnW |

Descripciones (ES / EN):
- **Arcángel**: Una noche de energía y euforia junto a Arcángel en Santiago. Tecnología, innovación y un equipo comprometido para que el escenario cobrara vida. Gracias a SD Concerts por la confianza. / *A night of energy and euphoria with Arcángel in Santiago. Technology, innovation and a committed team brought the stage to life. Thanks to SD Concerts for their trust.*
- **Rawayana**: Santiago vibró al ritmo de Rawayana: una noche de música y emociones en Santiago de los Caballeros. Producción general de Gamal RD, con BM Eventos a cargo de la parte técnica. / *Santiago moved to the rhythm of Rawayana: a night of music and emotion in Santiago de los Caballeros. Overall production by Gamal RD, with BM Eventos in charge of the technical side.*
- **After de Rawayana**: La fiesta posterior al concierto de Rawayana, junto a Rawayana y Gamal RD. BM Eventos: hacemos que suceda. / *The party after the Rawayana concert, with Rawayana and Gamal RD. BM Eventos: we make it happen.*
- **Juegos 2026**: Parte de la ceremonia de los Juegos 2026, un momento histórico para el país, junto a AZ Films y Alberto Zayas. Un equipo orgulloso de representar el talento dominicano en cada jornada. / *Part of the 2026 Games ceremony, a historic moment for the country, alongside AZ Films and Alberto Zayas. A team proud to represent Dominican talent every single day.*
- **Owners Weekend**: Escenario con techo en truss, iluminación, pantalla LED y cancha temática en la arena para vivir la emoción del Mundial en Puntacana Resort, junto a Event Studio MaryPily. / *Stage with truss roof, lighting, LED screen and a themed pitch on the sand to live the World Cup excitement at Puntacana Resort, with Event Studio MaryPily.*
- **Porsche 911**: Innovación, elegancia y tecnología de alto nivel: cada detalle técnico, audiovisual y estructural pensado a la altura de una marca icónica. / *Innovation, elegance and high-end technology: every technical, audiovisual and structural detail designed to match an iconic brand.*
- **Pádel por una Causa**: Montaje para Pádel por una Causa, del 6 al 8 de febrero de 2026 en el STI Racket Club de Santiago: un evento donde el deporte y el compromiso social se encuentran. / *Production for Pádel por una Causa, February 6–8, 2026 at STI Racket Club in Santiago: an event where sport and social commitment meet.*

Modelo de un trabajo:
```ts
type Trabajo = {
  id: string;
  titulo: string; titulo_en?: string;
  desc: string;   desc_en?: string;
  mercado: string;            // tipo de evento (ver MARKETS)
  anio: number; fecha?: string; // 'YYYY-MM-DD'
  lugar?: string; credito?: string;
  servicios: ('Truss'|'Luces'|'Sonido'|'Pantallas'|'Tarimas')[];
  ig?: string; igExtra?: string[]; // URLs de Instagram; su foto sale de img/ig/<codigo>.webp
  fotos: string[];            // fotos subidas (data URL JPEG ≤1400 px, calidad .78)
  pos?: string;               // object-position de la portada, p. ej. 'center 72%'
};
```
Portada: primera foto subida; si no hay, miniatura `img/ig/<codigo>-sm.webp`; si no, imagen SVG de ejemplo. El visor usa las versiones grandes.

### 6.2 Feed de Instagram (`IG_FEED`, en este orden)

| Publicación | Título ES | Título EN | Reel |
|---|---|---|---|
| /reel/DgQm4fmxJ2D | Sorteo: 2 boletas VIP para el Festival Presidente 2026 | Giveaway: 2 VIP tickets to Festival Presidente 2026 | ✔ |
| /p/DfqmPlAtuLT | Arcángel en Santiago · SD Concerts | Arcángel in Santiago · SD Concerts | |
| /marypilyeventstudio/reel/DaiiYn9uOB0 | Owners Weekend FIFA Edition · Puntacana Resort | (igual) | ✔ |
| /reel/DUbJBLFjnnW | Pádel por una Causa · Santiago | (igual) | ✔ |
| /reel/DeR1-LBR0lG | Rawayana en Santiago · Gamal RD | Rawayana in Santiago · Gamal RD | ✔ |
| /p/DeSFKhWHIm2 | After de Rawayana | Rawayana after-party | |
| /p/Db05ZBWHJdQ | Juegos Centroamericanos 2026 · BME Team | Central American Games 2026 · BME Team | |
| /p/DZDOiB4uXO0 | Premio LAWA 2026: Mejor Producción Técnica | LAWA 2026 award: Best Technical Production | |

Instagram no permite mostrar sus imágenes desde otro sitio sin API: por eso las fotos están descargadas en `img/ig/`.

### 6.3 Sucursales (`BRANCHES_DEFAULT`)

| Ciudad | Dirección | Coordenadas |
|---|---|---|
| Santiago | F82F+968 Residencial Luigi II, Av. República de Argentina 8, Santiago de los Caballeros 51000 | 19.450913, -70.676922 |
| Punta Cana | Av. Barceló Km 5, Punta Cana 23000 | 18.627077, -68.39364 |
| *(tercera, vacía)* | pendiente | — |

Una sucursal con dirección vacía no se muestra. Máximo 3.

### 6.4 Constantes
```js
PHONE_DEFAULT = '809-735-9619'
WA_DEFAULT    = '18097359619'
MARKETS_DEFAULT = ['Conciertos','Corporativos','Bodas','Eventos especiales']
SERVICES = ['Truss','Luces','Sonido','Pantallas','Tarimas']
COLORES por defecto: c1 '#F7B018' (principal), c2 '#FFCC00' (cifras)
```

---

## 7. Textos editables y su traducción (EN_EDIT)

| Clave | Español | English |
|---|---|---|
| hero_title | Diseñamos, montamos y operamos **tu escenario**. | We design, build and run **your stage**. |
| hero_text | (ver §4.3) | Truss, lighting, audio, video screens and staging, plus lighting design (LD) and sound design (SD), for concerts, corporate events and weddings in Punta Cana, Santo Domingo, Santiago and Orlando, Florida. |
| hero_tag | Diseños que imponen, personal técnico que responde. | Designs that command the stage, a crew that delivers. |
| svc_title / svc_text | (ver §4.6) | All the technical gear, one company. / We rent, install and run the equipment your event needs, with our own technicians on every job. |
| s1–s5 | (ver §4.6) | Aluminum structures, towers, grids and roofs to safely fly lighting, audio and screens. / Moving heads, wash, beams, LED PARs, effects and DMX control with custom lighting design. / Line arrays, subwoofers, monitors and digital consoles for events of any size. / Indoor and outdoor LED screens, video processing and content playback. / Modular stages, runways and platforms at the height and size you need. |
| pre_title / pre_text | (ver §4.6) | Technical planning / We survey the venue, design the lighting and sound, model the stage in 3D and give you a clear budget before the first case is loaded. |
| on_title / on_text | (ver §4.6) | Load-in and operation / Our crew builds, runs and strikes the show. You take care of your guests; we make sure everything works. |
| work_title / work_text | (ver §4.7) | Events we have brought to life. / Recent shows from our Instagram. Filter by event type, service, city or year, and tap a photo to see it full size. |
| eq_title, e1–e6 | (ver §4.8) | Rental inventory. / Beam, spot and wash moving heads, RGBW LED PARs, LED bars, strobes, smoke and haze machines, DMX consoles. / Box and triangle truss, crank-up towers, bases, motors and certified rigging hardware. / Line array systems, subwoofers, floor wedges, wireless mics and digital consoles. / Indoor and outdoor LED panels, video processors, switchers and media servers. / Height-adjustable modular platforms, runways, stairs, skirting and railings. / Power distribution, signal cabling and backup generators sized to your event. |
| n0l / n3l | (ver §4.9) | Years on stage (since the 90s) / Instagram followers |
| loc_title / loc_text | (ver §4.10) | Wherever you are, we build. / Gear and technical crew in the country's main cities, plus a presence in Florida for productions in the United States. |
| l1–l4 | (ver §4.10) | Where BME was born. Arcángel, Rawayana and Pádel por una Causa in 2026. / Corporate launches, concerts and major national events. / Destination weddings, resorts and special events like Owners Weekend at Puntacana Resort. / Technical production for events in Florida. |
| aw_title / aw_text | (ver §4.10) | Best Technical Production for Mass Events · 2026 / Awarded by the Latin American Wedding & MICE Awards (LAWA), Dominican Republic chapter, Northern Region. A reflection of our whole team's passion and commitment. |
| ig_title | Lo último en Instagram. | Latest on Instagram. |
| br_title / br_text | (ver §4.11) | Visit us. GPS gets you here. / Tap the button and open the address in Google Maps, Waze, Apple Maps or any maps app on your phone. |
| ab_title, ab_p1–p3, ab_tag | (ver §4.13) | Growing to the rhythm of live entertainment. / We started as DJs in Santiago de los Caballeros in the mid-90s. What began as a passion became a company with one clear goal: to have the best gear on the island. / Today BME supports concerts, corporate events and weddings with truss, lighting, audio, screens and staging, plus lighting and sound design, from Santiago, Santo Domingo, Punta Cana and Orlando, Florida. / Behind every show is a committed team, proud to represent Dominican talent: the heart of BM Eventos. / BM Eventos · We make it happen. |
| ct_title / ct_text | (ver §4.14) | Let's talk about your next event. / Call us or message us on WhatsApp. We reply with a technical proposal and a quote. |

Claves sin traducción propia (se muestran igual en EN salvo edición): `util_txt`, `hero_kicker`, `n0`–`n3`.

Etiquetas fijas más usadas (ES → EN): Servicios → Services · Trabajos → Work · Equipos → Equipment · Cobertura → Coverage · Sucursales → Locations · Nosotros → About · Contacto → Contact · Cotizar → Get a quote · Luces → Lighting · Sonido → Audio · Pantallas → Video screens · Tarimas → Staging · Conciertos → Concerts · Corporativos → Corporate · Bodas → Weddings · Eventos especiales → Special events · Abrir en mi app de mapas → Open in my maps app · Compartir ubicación → Share location · Copiar dirección → Copy address · Enviar por WhatsApp → Send via WhatsApp. El diccionario completo está en la constante `EN` del HTML.

---

## 8. Modo administrador (demo)

> **Solo demostración.** Las credenciales están en el código y todo se guarda en el navegador del visitante. En producción hay que reemplazarlo por autenticación real y un backend o CMS.

- Botón **Admin** en la barra superior → modal "Acceso administrador" (usuario `admin`, contraseña `bme2026`). La sesión se guarda en `sessionStorage.bme_admin`.
- Barra fija inferior "MODO ADMIN" con:
  - **✎ Editar textos**: vuelve `contentEditable` todos los `[data-edit]` (contorno punteado ámbar). Al terminar guarda en `S.texts` (ES) o `S.textsEn` (EN, según el idioma activo).
  - **🖼 Trabajos y fotos**: panel lateral con formulario (nombre, tipo, año, ciudad con sugerencias, fecha, crédito, enlace de Instagram, servicios, descripción, nombre y descripción en inglés, fotos con reducción automática a 1400 px JPEG .78) y lista de trabajos con Editar / Borrar.
  - **⚙ Ajustes**: teléfono visible, número de WhatsApp, 3 sucursales (ciudad, dirección, coordenadas opcionales), color principal y de cifras (al cambiar el principal el hero aplica un filtro duotono SVG con ese color), tipos de evento separados por coma, **Exportar / Importar respaldo** JSON y **Restablecer todo**.
  - **Salir**.
- Persistencia: `localStorage['bme_site_v2']` = `{ texts, textsEn, projects, settings }` (≈5 MB de límite; si se llena muestra "Sin espacio…").

---

## 9. Pendientes y notas para la siguiente versión

- **Tercera sucursal**: falta dirección (y coordenadas). Punta Cana necesita confirmar el enlace exacto de Google Maps.
- El **admin** no protege nada en un sitio publicado: migrar a backend/CMS (p. ej. WordPress, Supabase, Firebase) para que los cambios los vean todos los visitantes.
- Las fotos de Instagram son copias locales: actualizar `img/ig/` y `IG_FEED` a mano, o integrar la API de Instagram.
- Las cifras (eventos, clientes, seguidores) son fijas: actualizarlas periódicamente.
- Twitter enlaza a `twitter.com/bmeventosrd`: confirmar que la cuenta sigue activa.
- Mantener las puntuaciones de Lighthouse (rendimiento ≥ 95, accesibilidad 100) en cualquier reescritura.
