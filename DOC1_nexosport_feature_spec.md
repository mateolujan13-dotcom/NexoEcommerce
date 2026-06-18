# NexoSport — Feature Specification Document
## Landing Page v2 · IRONDEV'S · EGI Examen Global Integrador 2025–2026

**Tipo de documento:** Feature Spec — optimizado como prompt para IA
**IDE de desarrollo:** Antigravity (soporte nativo MCP)
**Integración de diseño:** Google Stitch vía stitch-mcp
**Versión:** 2.0.0 · **Fecha:** Junio 2026
**Equipo IRONDEV'S:** Alejandro Díaz · Josué Aguirre · Leonardo Milow · Mateo Luján · Rocío Avezon

---

## 0. CONTEXTO CRÍTICO PARA LA IA — LEER PRIMERO

### Qué es el EGI
El **EGI (Examen Global Integrador)** es la instancia de evaluación final de la asignatura de Bases de Datos en la **ITU Mendoza**, carrera Tecnicatura en Desarrollo de Software. NO es el nombre de la materia.

Durante el EGI el docente:
- Abre la landing en vivo en el navegador
- Navega por todas las secciones en tiempo real
- Hace preguntas orales sobre normalización, DDL, DML, ingeniería inversa
- Pide ejecutar acciones: "mostrame cómo se inserta un registro", "hacé ingeniería inversa", "mostrá las tablas"

**Consecuencia directa para el diseño:** la landing no es solo un showcase estático. Es la herramienta de presentación durante el examen. Cada sección debe funcionar como soporte visual de una explicación oral. La interactividad no es decorativa — es funcional para el EGI.

### Qué es Antigravity
Antigravity es el IDE donde se desarrolla todo el proyecto. Tiene **soporte nativo de MCP** (igual que Cursor o Windsurf), lo que permite conectar el servidor `stitch-mcp` de Google Stitch directamente desde el editor sin configuración externa.

### Stack confirmado
- HTML5 + CSS3 + Vanilla JS (archivo único o modular, sin frameworks)
- GSAP 3 + ScrollTrigger (animaciones)
- Librerías adicionales a integrar (ver Sección 6)
- Google Stitch vía `stitch-mcp` en Antigravity (diseño UI/UX)
- MySQL Workbench (BD, corriendo en paralelo durante el EGI)

### Principio rector de coherencia
**Todo lo que aparece en la landing debe tener lógica y sentido dentro del contexto de NexoSport.** Ningún dato, ejemplo, query, entidad ni número es genérico. Todo pertenece al universo del e-commerce deportivo ficticio. Los registros de ejemplo son de productos deportivos reales (zapatillas, ropa, equipamiento). Las queries reflejan operaciones que un e-commerce real ejecutaría. Los números de las métricas coinciden con la BD real.

---

## 1. VISIÓN GENERAL DEL PRODUCTO

| Campo | Valor |
|---|---|
| Nombre | NexoSport — Base de Datos Relacional |
| Tipo | Landing page showcase · herramienta de apoyo al EGI |
| Propósito dual | Impresionar visualmente + funcionar como guía durante el examen oral |
| Stack | HTML5 · CSS3 · Vanilla JS · GSAP 3 · librerías adicionales |
| Desarrollo | Antigravity IDE con stitch-mcp conectado nativamente |
| Audiencia | Docente evaluador durante EGI · Portfolio de los 5 integrantes |
| Viewport | Desktop-first 1280px+ · responsive hasta 375px |
| BD real | MySQL · 12 tablas · 80+ registros · ejecutable en Workbench |

### 1.1 Qué debe lograr la landing en el contexto del EGI

La landing tiene que permitir que durante el examen oral, al mostrarla en pantalla:

1. El docente entienda el modelo de datos **sin necesidad de abrir el Workbench** en primera instancia
2. Cada sección funcione como **disparador de una explicación oral** (el estudiante señala la pantalla mientras explica)
3. Las queries SQL estén **visibles, copiables y ejecutables** rápidamente si el docente pide una demostración
4. La normalización esté explicada **paso a paso y con ejemplos concretos** de NexoSport
5. El diagrama ER sea **legible e interactivo** para navegar por las relaciones

---

## 2. DESIGN SYSTEM — MANTENER EN TODA LA V2

### 2.1 Tokens de Color

```css
:root {
  --accent:        #E8FF00;              /* Amarillo neón — CTA, highlights principales */
  --accent2:       #00E5FF;              /* Cyan — highlights secundarios, badges info */
  --bg:            #0A0A0F;              /* Fondo base — negro espacial */
  --bg2:           #111118;              /* Cards nivel 1 */
  --bg3:           #1A1A24;              /* Cards nivel 2 / hover */
  --bg4:           #222233;              /* Elementos elevados */
  --border:        rgba(255,255,255,0.08);
  --border-accent: rgba(232,255,0,0.3);
  --text:          #F0F0F8;              /* Texto principal */
  --muted:         #7A7A95;              /* Texto secundario */
  --danger:        #FF4D6D;              /* DELETE / errores */
  --success:       #00E096;              /* INSERT / positivos */
  --warning:       #FFB347;              /* UPDATE / advertencias */
}
```

### 2.2 Tipografía

| Rol | Familia | Peso | Uso |
|---|---|---|---|
| Display / Hero | Barlow Condensed | 800–900 | Títulos grandes, logo nav |
| Monospace | JetBrains Mono | 400–600 | Todo el código SQL |
| Body | Inter | 400–600 | Texto corrido, labels, descripciones |

### 2.3 Efectos Globales de Fondo (mantener de v1)
- Noise overlay SVG fractalNoise opacity 0.03
- Grid CSS 40×40px en `rgba(232,255,0,0.02)`
- Scrollbar: thumb `--accent`, track `--bg2`

### 2.4 Reglas de Animación
- Solo animar `transform` y `opacity` (GPU-acelerado, sin jank)
- Easing estándar GSAP: `Power2.out` para reveals, `none` para scrub parallax
- Duración base: 0.6s UI · 1.2s reveals de sección
- **Siempre** incluir bloque `prefers-reduced-motion`

---

## 3. ARQUITECTURA DE SECCIONES — v2

```
┌──────────────────────────────────────────┐
│  00 · NAV     Fija, glassmorphism        │
├──────────────────────────────────────────┤
│  01 · HERO    Pantalla completa          │
├──────────────────────────────────────────┤
│  02 · CONTEXTO    Qué es NexoSport       │
├──────────────────────────────────────────┤
│  03 · ENTIDADES   Diagrama ER + cards    │
├──────────────────────────────────────────┤
│  04 · NORMALIZACIÓN   1FN → 2FN → 3FN   │
├──────────────────────────────────────────┤
│  05 · DDL     CREATE TABLE / índices     │
├──────────────────────────────────────────┤
│  06 · DML     SELECT / INSERT / UPDATE / DELETE │
├──────────────────────────────────────────┤
│  07 · VISUALIZACIONES   Charts de la BD │
├──────────────────────────────────────────┤
│  08 · EQUIPO  IRONDEV'S · 5 integrantes  │
├──────────────────────────────────────────┤
│  09 · FOOTER                             │
└──────────────────────────────────────────┘
```

**Secciones nuevas respecto a v1:** 07 Visualizaciones · 08 Equipo
**Secciones mejoradas:** todas las existentes con GSAP + features interactivas

---

## 4. FEATURES DETALLADAS POR SECCIÓN

---

### [F-00] NAV — Barra de Navegación

**Descripción:** Navbar fixed top que cambia de estado con el scroll. Durante el EGI permite saltar entre secciones con un click.

**Links de navegación:**
`Contexto` · `Entidades` · `Normalización` · `DDL` · `DML` · `Visualizaciones` · `Equipo`

**Features v2:**

`[F-00-A]` **Progress bar de scroll** — línea de 1px en `--accent` en el borde inferior del nav que refleja el porcentaje de página scrolleada.

`[F-00-B]` **Glitch hover en links** — al hacer hover, el link aplica `text-shadow: 1px 0 var(--accent2), -1px 0 var(--danger)` durante 150ms creando efecto glitch cromático sutil.

`[F-00-C]` **Sección activa** — el link de la sección visible se resalta con underline en `--accent`, actualizado con `IntersectionObserver`.

`[F-00-D]` **Mobile drawer** — en ≤768px el nav collapsa en hamburger con drawer lateral y overlay backdrop.

**Criterios de aceptación:**
- [ ] Scroll smooth al clickear cualquier link (esencial para el EGI — el docente navegará con clicks)
- [ ] Progress bar llega exactamente al 100% en el footer
- [ ] Sección activa siempre correcta mientras se navega
- [ ] Funcional en mobile por si el docente usa tablet

---

### [F-01] HERO — Sección de Impacto

**Descripción:** Primera pantalla. Establece la identidad visual y los datos clave del proyecto. Es lo primero que ve el docente.

**Contenido (coherente con la BD real):**
- Badge: `EGI · IRONDEV'S · ITU Mendoza · 2025B`
- Título: `NEXO / SPORT / BASE DE DATOS`
- Subtítulo: descripción del sistema NexoSport como e-commerce deportivo
- Stats reales de la BD: `12 Tablas` · `80+ Registros` · `8 Queries` · `3FN Normalización`

**Features v2:**

`[F-01-A]` **Parallax multicapa con GSAP ScrollTrigger**
- Título: `yPercent: -30` al scrollear (velocidad 0.3x)
- Glows de fondo: `yPercent: -15` (velocidad 0.15x)
- Badge y stats: `yPercent: -50, opacity: 0` (desaparecen primero)
- Resultado: sensación de profundidad en 3 capas Z

`[F-01-B]` **Contadores animados desde 0** al entrar en viewport
- 0 → 12 (tablas), 0 → 80 (registros), 0 → 8 (queries)
- Duración 1.5s, easing `Power2.out`
- Trigger: `IntersectionObserver` o `ScrollTrigger`

`[F-01-C]` **Typewriter en subtítulo** — escribe letra por letra a 40ms/carácter con cursor parpadeante en `--accent` al terminar

`[F-01-D]` **Glow cursor follower** — círculo difuso 300px en `--accent` al 5% opacity que sigue al cursor, solo dentro del hero, solo desktop

---

### [F-02] CONTEXTO — Narrativa del Proyecto

**Descripción:** Explica qué es NexoSport, para qué sirve la BD y cuál es el alcance del sistema. Texto coherente con el universo del e-commerce deportivo.

**Contenido:**
- Descripción de NexoSport: tienda online de artículos deportivos (ropa, calzado, equipamiento)
- Alcance del sistema: gestión de productos, clientes, pedidos, envíos, inventario, cupones
- Fuera del alcance: pagos online, autenticación real, integraciones externas
- Métricas del proyecto: tiempo de desarrollo, integrantes, decisiones de diseño clave

**Features v2:**

`[F-02-A]` **Scroll-triggered reveal** — cada bloque de texto entra con `gsap.from({ opacity:0, y:40 })` al llegar al viewport, stagger 0.1s

`[F-02-B]` **Cards de alcance con iconos** — dos columnas: "✓ Incluye" (verde) / "✗ No incluye" (rojo), con íconos Unicode y animación de entrada

`[F-02-C]` **Número decorativo de sección** — "02" gigante semitransparente en fondo hace parallax lento (0.1x), solo decorativo

---

### [F-03] ENTIDADES — Diagrama ER + Cards

**Descripción:** Corazón técnico de la presentación. El docente va a pedir ver las entidades, sus campos y relaciones. Esta sección debe soportar una explicación oral completa del modelo de datos.

**Las 12 entidades de NexoSport (coherentes con la BD):**
`usuarios` · `clientes` · `productos` · `categorias` · `proveedores` · `pedidos` · `detalle_pedidos` · `carritos` · `inventario` · `cupones_descuento` · `empresas_transporte` · `seguimiento_envios`

**Features v2:**

`[F-03-A]` **Diagrama ER SVG interactivo**
- Visualización de las 12 entidades con sus relaciones (1:N, N:M, 1:1)
- Hover en entidad: se ilumina en `--accent`, sus entidades relacionadas en `--accent2`, las demás bajan a `opacity: 0.3`
- Click en entidad: panel lateral con sus campos (PK, FK, tipos de dato)
- Líneas de relación coloreadas por tipo: 1:N cyan · N:M amarillo · 1:1 blanco

`[F-03-B]` **Filtro por tipo de relación**
- Botones: `Todas` · `1:N` · `N:M` · `1:1`
- Al filtrar, las relaciones no seleccionadas bajan a `opacity: 0.15`

`[F-03-C]` **Cards de entidades**
- Mantener las cards existentes de la v1
- Agregar badge de color por categoría: Core (amarillo) · Comercial (cyan) · Logística (naranja)
- Reveal escalonado con GSAP al entrar en viewport

`[F-03-D]` **Animación de entrada del diagrama**
- Las entidades entran con stagger desde el centro hacia afuera
- Las líneas de relación se "dibujan" con animación `stroke-dashoffset`

---

### [F-04] NORMALIZACIÓN — 1FN → 2FN → 3FN

**Descripción:** Explicación del proceso de normalización aplicado a NexoSport. El docente preguntará sobre esto — la sección debe funcionar como pizarrón visual durante la respuesta oral.

**Contenido (basado en datos reales de NexoSport):**
- Tabla desnormalizada inicial: pedido con datos de cliente, producto y envío mezclados
- 1FN: eliminar grupos repetitivos, definir PK
- 2FN: eliminar dependencias parciales (separar productos de detalle_pedidos)
- 3FN: eliminar dependencias transitivas (separar clientes de usuarios)

**Features v2:**

`[F-04-A]` **Stepper visual 1FN → 2FN → 3FN**
- Progress bar horizontal con nodos clickeables
- Al hacer click en un paso, hace scroll suave a esa sub-sección
- Nodo activo animado con pulse en `--accent`

`[F-04-B]` **Tabla diff visual (antes/después)**
- Columnas eliminadas: texto tachado en `--danger`
- Columnas nuevas: texto en `--success` con fondo sutil
- Transición animada con GSAP crossfade al cambiar de forma normal

`[F-04-C]` **Tab switcher mejorado** (mantener de v1, mejorar animación)
- Al cambiar de tab: slide horizontal de la tabla, no fade simple

`[F-04-D]` **Tooltips de definición formal**
- Hover sobre "1FN", "2FN", "3FN": tooltip con la definición técnica completa
- Animación: `scale(0.8) opacity(0)` → `scale(1) opacity(1)` en 0.2s

---

### [F-05] DDL — Scripts de Creación

**Descripción:** Código SQL de `CREATE TABLE`, constraints, índices y relaciones. El docente puede pedir que expliquen cualquier tabla en vivo.

**Contenido:**
- CREATE TABLE de las 12 tablas en orden de dependencia (primero tablas sin FK, luego con FK)
- Constraints: PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, DEFAULT, CHECK
- Índices creados para optimización
- Comentarios en español explicando cada decisión

**Features v2:**

`[F-05-A]` **Copy to clipboard** — botón por card, feedback visual de 2s con borde `--success`

`[F-05-B]` **Búsqueda de tablas** — input que filtra las cards por nombre de tabla o keyword del código

`[F-05-C]` **Orden de creación visual** — mini-diagrama de dependencias que muestra en qué orden deben ejecutarse los CREATE TABLE respetando las FK. Implementar con D3.js (ver Sección 6).

`[F-05-D]` **Badge de tipo de constraint** — cada card muestra tags de los constraints que usa: `PK` · `FK` · `UNIQUE` · `CHECK` · `DEFAULT`

---

### [F-06] DML — Queries Avanzadas

**Descripción:** Las 8 queries representativas del sistema. Esta es la sección más crítica del EGI — el docente va a pedir que expliquen, ejecuten o modifiquen queries en vivo.

**Las 8 queries (coherentes con operaciones reales de NexoSport):**
1. SELECT con múltiples JOINs — pedidos activos con info de cliente y envío
2. SELECT con GROUP BY — impacto de cupones de descuento en ventas
3. SELECT con subconsulta — productos con stock bajo mínimo
4. SELECT con HAVING — categorías con más de X ventas
5. INSERT — nueva empresa de transporte + producto con LAST_INSERT_ID()
6. UPDATE — ajuste de precios por categoría (inflación 12%)
7. DELETE — limpieza de carritos abandonados y cupones vencidos con Safe Updates
8. Ingeniería inversa — SHOW CREATE TABLE / DESCRIBE

**Features v2:**

`[F-06-A]` **Filtro por tipo de operación**
- Tabs: `Todos` · `SELECT` · `INSERT` · `UPDATE` · `DELETE`
- Colores: SELECT cyan · INSERT success · UPDATE warning · DELETE danger

`[F-06-B]` **Explicación inline en español**
- Toggle "Explicar" por cada query
- Al activar: debajo del código aparece la explicación cláusula por cláusula
- Animación: slide down con GSAP, 0.4s

`[F-06-C]` **Resultado esperado (Mock table)**
- Para los SELECT: botón "Ver resultado"
- Muestra tabla HTML con 3-5 filas de datos reales de NexoSport
- Los datos son coherentes: productos deportivos, nombres argentinos, precios en ARS

`[F-06-D]` **Highlight de cláusulas al hover**
- Al pasar el cursor sobre una línea del código, esa cláusula se resalta con fondo sutil
- Útil durante la explicación oral al docente

`[F-06-E]` **Query de ingeniería inversa destacada**
- La query de ingeniería inversa (SHOW CREATE TABLE / DESCRIBE) tiene sección propia con explicación de para qué sirve
- El docente explícitamente pide esto en el EGI

---

### [F-07] VISUALIZACIONES — Charts Interactivos de la BD ⭐ NUEVA

**Descripción:** Sección nueva que usa librerías de visualización para mostrar los datos de la BD de forma gráfica. Altamente impactante durante el EGI — convierte datos en imágenes instantáneas.

**Propósito en el EGI:** cuando el docente pregunta "¿cómo están distribuidas las categorías?" o "¿cuántos productos tiene cada proveedor?", en lugar de responder solo de palabra, señalás la pantalla con el gráfico ya cargado.

**Visualizaciones incluidas:**

`[F-07-A]` **Distribución de productos por categoría** — Donut chart (Chart.js)
- Categorías: Natación · Running · Ciclismo · Fútbol · Otros
- Colores del design system
- Hover: tooltip con cantidad y porcentaje

`[F-07-B]` **Stock actual vs. stock mínimo por producto** — Bar chart horizontal (Chart.js)
- Top 8 productos con stock más crítico
- Barras en dos colores: azul (stock actual) vs rojo (stock mínimo)
- Línea de referencia del mínimo

`[F-07-C]` **Relaciones entre tablas — grafo de dependencias** — D3.js force-directed graph
- Nodos: las 12 tablas
- Aristas: FK entre tablas
- Interactivo: arrastrar nodos, hover para ver el nombre de la FK
- Colores por grupo: Core (amarillo) · Comercial (cyan) · Logística (naranja)

`[F-07-D]` **Timeline de pedidos por estado** — Gantt simplificado o área chart (Chart.js)
- Muestra la distribución de pedidos por estado: pendiente · en_tránsito · entregado · cancelado
- Datos de los 80+ registros de la BD

`[F-07-E]` **Métricas resumen en cards animadas**
- Total de registros por tabla (sparkline miniatura debajo de cada número)
- Implementar con Chart.js Sparkline o Recharts si se usa React en esta sección

---

### [F-08] EQUIPO — IRONDEV'S

**Descripción:** Presentación de los 5 integrantes con sus roles reales en el proyecto.

**Integrantes y roles (asignar según contribución real del equipo):**
| Integrante | Rol sugerido | Área |
|---|---|---|
| Alejandro Díaz | Diseño de BD | Modelado de entidades y relaciones |
| Josué Aguirre | DDL | Scripts de creación y constraints |
| Leonardo Milow | DML | Queries avanzadas y JOINs |
| Mateo Luján | Frontend | Landing page y visualizaciones |
| Rocío Avezon | Normalización | 1FN → 2FN → 3FN y documentación |

**Features v2:**

`[F-08-A]` **Grid de 5 cards** — desktop: 5 col · tablet: 3 col · mobile: 2 col / 1 col

`[F-08-B]` **Tilt 3D en hover** — efecto `perspective + rotateX/Y` máximo ±10°, solo desktop

`[F-08-C]` **Reveal staggered con GSAP** — las 5 cards entran con stagger 0.1s desde abajo

`[F-08-D]` **Badge de rol coloreado** — cada rol tiene su color del design system

---

### [F-09] FOOTER

**Mantener de v1 + agregar:**
- `[F-09-A]` Botón "Volver al inicio" con scroll smooth
- `[F-09-B]` Línea separadora animada (gradient que se expande del centro al entrar en viewport)
- Mantener: logo · metadata del proyecto · badge IRONDEV'S

---

## 5. FEATURES TRANSVERSALES

### [F-GLOBAL-01] Transiciones Cinematográficas entre Secciones
- Al clickear un link del nav: fade out (0.25s) → scroll instantáneo → fade in (0.4s)
- Overlay negro que cubre y descubre
- Implementar con GSAP timeline + overlay div

### [F-GLOBAL-02] Cursor Personalizado (desktop)
- Círculo 12px en `--accent` reemplaza al cursor nativo
- Hover sobre interactivos: escala a 32px, outline
- Click: escala a 8px con efecto pulse

### [F-GLOBAL-03] Progress Bar de Scroll
- Línea de 2px en borde derecho de pantalla
- Indica progreso dentro de la sección actual (no global)

### [F-GLOBAL-04] Reveal Animations con GSAP Batch
- Clase `.reveal` en todos los elementos que deben animarse
- `ScrollTrigger.batch` con `opacity: 0, y: 40`, stagger 0.08s

### [F-GLOBAL-05] Prefers-Reduced-Motion
- Si el usuario lo tiene activo: desactivar parallax, cursor custom, reducir durations a 0.01s

---

## 6. LIBRERÍAS ADICIONALES — NUEVAS EN V2

Estas librerías se integran porque agregan valor técnico real a la presentación de la BD, no son solo decorativas.

### 6.1 Chart.js (v4)
**Por qué:** es la librería de charts más liviana y compatible con Vanilla JS. Perfecta para visualizar los datos de la BD sin backend.
**CDN:** `https://cdn.jsdelivr.net/npm/chart.js`
**Uso:** Sección F-07 — donut, bar horizontal, área

### 6.2 D3.js (v7)
**Por qué:** para el grafo de dependencias de FK (force-directed graph) no hay mejor opción. También para el diagrama de orden de CREATE TABLE (F-05-C).
**CDN:** `https://d3js.org/d3.v7.min.js`
**Uso:** F-07-C (grafo ER) · F-05-C (árbol de dependencias DDL)

### 6.3 Prism.js
**Por qué:** reemplaza el syntax highlighting manual CSS de la v1 por uno automático, más correcto y más fácil de mantener.
**CDN:** `https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/prism.min.js` + CSS theme `okaidia`
**Uso:** Todas las secciones DDL y DML

### 6.4 Typed.js
**Por qué:** implementación robusta del efecto typewriter (F-01-C) con soporte para múltiples strings, backspace y loop.
**CDN:** `https://unpkg.com/typed.js@2.1.0/dist/typed.umd.js`
**Uso:** Hero subtítulo

### 6.5 Splitting.js
**Por qué:** permite animar texto letra por letra o palabra por palabra con GSAP. Para el título del hero en la animación de entrada inicial (no typewriter — esto es otra cosa, es revelar el título dividiendo en caracteres).
**CDN:** `https://unpkg.com/splitting/dist/splitting.min.js`
**Uso:** Título hero al cargar la página por primera vez

### 6.6 Lenis (Smooth Scroll)
**Por qué:** reemplaza el scroll nativo por uno suave e inercial que hace que toda la página se sienta premium. Compatible con GSAP ScrollTrigger.
**CDN:** `https://unpkg.com/lenis@1.1.14/dist/lenis.min.js`
**Uso:** Global — toda la página

### 6.7 CountUp.js (alternativa a GSAP counters)
**Por qué:** más simple que implementar los contadores con GSAP. Soporta decimales, prefijos, sufijos y easing custom.
**CDN:** `https://unpkg.com/countup.js@2.8.0/dist/countUp.umd.js`
**Uso:** F-01-B stats del hero · F-07-E métricas de tablas

### Tabla Resumen de Librerías

| Librería | Versión | Propósito | Secciones |
|---|---|---|---|
| GSAP + ScrollTrigger | 3.12.5 | Animaciones principales, parallax | Global |
| Chart.js | 4.x | Charts de datos de la BD | F-07 |
| D3.js | 7.x | Grafo FK, árbol DDL | F-07-C, F-05-C |
| Prism.js | 1.29 | Syntax highlighting SQL | F-05, F-06 |
| Typed.js | 2.1 | Typewriter hero | F-01-C |
| Splitting.js | latest | Animación de título letra a letra | F-01 |
| Lenis | 1.1.14 | Smooth scroll global | Global |
| CountUp.js | 2.8 | Contadores animados | F-01-B, F-07-E |

**Peso total estimado (CDN, cacheado):** ~380KB — aceptable para una presentación local

---

## 7. INTEGRACIÓN GOOGLE STITCH + ANTIGRAVITY

### 7.1 Setup en Antigravity (soporte nativo MCP)

Antigravity tiene soporte nativo de MCP. No requiere configuración externa ni archivo JSON separado. El servidor `stitch-mcp` se conecta desde el panel de MCP del IDE.

```
En Antigravity:
1. Ir a Settings → MCP Servers
2. Agregar nuevo server: "stitch"
3. Command: npx stitch-mcp
4. Guardar y reiniciar el servidor MCP
5. Verificar: el tool "build_site" y "get_screen_code" deben aparecer disponibles
```

### 7.2 Workflow Stitch → Antigravity → HTML

```
PASO 1 — Diseñar en Stitch
├── Tomar screenshot de la sección actual (v1)
├── Usar "Redesign mode" en Stitch con la screenshot
├── Indicar: paleta oscura, amarillo neón #E8FF00, cyan #00E5FF
└── Exportar el diseño mejorado

PASO 2 — Obtener el código desde Antigravity
├── Usar el tool get_screen_code del MCP de Stitch
├── Stitch devuelve HTML + Tailwind CSS
└── El código aparece directamente en el contexto de Antigravity

PASO 3 — Traducir Tailwind → CSS Custom NexoSport
├── bg-[#0A0A0F]         → var(--bg)
├── text-[#E8FF00]       → var(--accent)
├── border-white/[0.08]  → var(--border)
└── (ver tabla completa en DOC2 Implementación)

PASO 4 — Integrar GSAP sobre el HTML de Stitch
└── El HTML de Stitch es la estructura — GSAP agrega el movimiento
```

### 7.3 Prompts para Stitch desde Antigravity

**Hero v2:**
```
Rediseñá el hero de NexoSport. Dark theme #0A0A0F.
Acento principal #E8FF00, acento secundario #00E5FF.
Tipografía display: Barlow Condensed 900.
Tres líneas de título gigante. Badge superior. Row de 4 stats debajo.
Agregar profundidad visual con glows difusos en capas.
Estilo: brutalist tech editorial. Sin gradientes morados.
```

**Sección Visualizaciones:**
```
Diseñá una sección de data visualization para una BD de e-commerce deportivo.
Dark theme. 4 charts en grid 2x2.
Donut chart para categorías. Bar chart horizontal para stock.
Grafo de nodos para relaciones. Cards de métricas.
Usar colores: amarillo #E8FF00, cyan #00E5FF, verde #00E096, naranja #FFB347.
```

---

## 8. PRIORIDAD PARA EL EGI

### Tier 1 — Crítico (sin esto el EGI sufre)
- F-03: Diagrama ER interactivo — el docente SIEMPRE pregunta por las relaciones
- F-06: DML con explicación inline — el docente SIEMPRE pide que expliquen queries
- F-04: Normalización con diff visual — el docente SIEMPRE pregunta por 1FN/2FN/3FN
- F-06-E: Ingeniería inversa destacada — está explícitamente en los requisitos del EGI
- F-05-A: Copy to clipboard — para poder ejecutar queries en Workbench rápidamente

### Tier 2 — Alto impacto visual (diferencia entre "aprobado" y "sobresaliente")
- F-07: Visualizaciones con Chart.js y D3 — nadie más va a tener esto
- F-01-A: Parallax GSAP en hero
- F-GLOBAL-01: Transiciones cinematográficas
- F-GLOBAL: Lenis smooth scroll
- Prism.js en DDL/DML

### Tier 3 — Acabado profesional
- F-01-C/D: Typewriter + glow cursor
- F-08: Sección equipo con tilt 3D
- F-GLOBAL-02: Cursor custom
- Splitting.js en título hero

---

## 9. COHERENCIA DE DATOS — REGLA DE ORO

**Todo dato en la landing debe ser real o coherente con la BD de NexoSport.**

| Elemento | Regla |
|---|---|
| Nombre de productos | Artículos deportivos reales: "Zapatillas Running Nike", "Remera Adidas Dri-Fit", "Pelota de Fútbol Molten" |
| Nombres de clientes | Nombres argentinos: Valentina Gómez, Rodrigo Pereyra, Sofía Molina |
| Precios | En pesos argentinos (ARS), valores realistas: $85.000, $145.000 |
| Categorías | Las mismas de la BD: Natación · Running · Ciclismo · Fútbol · Atletismo |
| Empresas de transporte | Andreani, OCA, Correo Argentino, Mercado Envíos |
| Códigos tracking | Formato real: AND-9988776655 |
| Cupones | Códigos lógicos: VERANO2025, IRONDEV10 |
| Métricas del hero | Exactas con la BD: 12 tablas, número real de registros, número real de queries |

---

## 10. GLOSARIO

| Término | Significado |
|---|---|
| EGI | Examen Global Integrador — instancia de evaluación final de la materia BD |
| IRONDEV'S | Equipo de desarrollo académico (5 integrantes) |
| NexoSport | E-commerce deportivo ficticio — contexto de la BD del proyecto |
| ITU Mendoza | Instituto Tecnológico Universitario Mendoza |
| Antigravity | IDE de desarrollo — tiene soporte nativo MCP |
| stitch-mcp | Servidor MCP de Google Stitch, conectado desde Antigravity |
| v1 | Versión actual: `nexosport-bd-presentacion.html` (archivo único) |
| v2 | Versión objetivo de este documento |
| Design Token | Variable CSS del design system (--accent, --bg, etc.) |
| Ingeniería inversa | SHOW CREATE TABLE / DESCRIBE — requisito explícito del EGI |
