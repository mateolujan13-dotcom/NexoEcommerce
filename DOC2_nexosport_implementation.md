# NexoSport — Implementation Document
## Landing Page v2 · IRONDEV'S · EGI Examen Global Integrador 2025–2026

**Tipo de documento:** Guía de Implementación Técnica — optimizado como prompt para IA
**IDE:** Antigravity (MCP nativo) · **Diseño UI:** Google Stitch vía stitch-mcp
**Versión:** 2.0.0 · **Fecha:** Junio 2026
**Equipo:** Alejandro Díaz · Josué Aguirre · Leonardo Milow · Mateo Luján · Rocío Avezon

---

## 0. INSTRUCCIONES DE USO COMO PROMPT

**Cómo usar este documento en Antigravity:**

Pegá este documento en el contexto de Antigravity junto con el archivo `nexosport-bd-presentacion.html` (v1). Luego pedí features por ID:

```
"Implementá F-01-A (parallax GSAP en hero) sobre el HTML existente.
Usar GSAP 3.12.5 + ScrollTrigger desde CDN.
Design system: --accent #E8FF00, --bg #0A0A0F.
Incluir prefers-reduced-motion. No romper nada de la v1."
```

```
"Implementá F-07-C (grafo D3 de dependencias FK) para las 12 tablas de NexoSport.
Las FK están definidas en el DDL de la BD.
Colores del design system. Interactivo: drag + hover con nombre de FK."
```

**Regla de oro al generar código:** nunca usar datos genéricos. Todo ejemplo, dato de muestra o registro debe pertenecer al universo NexoSport (productos deportivos, clientes argentinos, precios en ARS).

---

## 1. ESTRUCTURA DE ARCHIVOS OBJETIVO

### 1.1 Estado actual (v1)

```
nexosport-bd-presentacion.html    ← Todo en un archivo único
```

### 1.2 Estructura objetivo (v2)

```
nexosport-v2/
├── index.html                        ← HTML semántico limpio
├── assets/
│   ├── css/
│   │   ├── base.css                  ← Reset, variables, tipografía, scrollbar, noise/grid
│   │   ├── nav.css                   ← Navbar + progress bar + mobile drawer
│   │   ├── hero.css                  ← Hero section
│   │   ├── sections.css              ← Contexto, Entidades, Normalización
│   │   ├── sql.css                   ← DDL y DML code cards (Prism theme override)
│   │   ├── visualizations.css        ← Charts y grafos (F-07)
│   │   ├── team.css                  ← Sección equipo
│   │   ├── footer.css
│   │   ├── animations.css            ← Keyframes CSS, clases .reveal
│   │   └── responsive.css            ← Media queries
│   └── js/
│       ├── main.js                   ← Init, nav scroll, IntersectionObserver
│       ├── gsap-animations.js        ← Toda la lógica GSAP
│       ├── transitions.js            ← Transiciones cinematográficas entre secciones
│       ├── cursor.js                 ← Cursor personalizado desktop
│       ├── sql-features.js           ← Copy clipboard, search, filtros, explicación inline
│       ├── er-diagram.js             ← Diagrama ER SVG interactivo (sin D3)
│       ├── charts.js                 ← Chart.js visualizaciones (F-07-A, B, D, E)
│       └── d3-graph.js               ← D3 force graph relaciones FK (F-07-C)
└── stitch-exports/                   ← HTML+Tailwind de Stitch antes de traducir
    ├── hero-v2.html
    ├── visualizations-section.html
    └── team-section.html
```

---

## 2. TODOS LOS CDN EN ORDEN CORRECTO

```html
<!-- En <head> de index.html — ORDEN IMPORTA -->

<!-- 1. Fonts -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@400;600;700;800;900&family=JetBrains+Mono:wght@400;600&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">

<!-- 2. Prism.js CSS (syntax highlighting) — va en head -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/themes/prism-okaidia.min.css">

<!-- Antes de </body> — scripts en este orden: -->

<!-- 3. Lenis (smooth scroll — va primero, antes de GSAP) -->
<script src="https://unpkg.com/lenis@1.1.14/dist/lenis.min.js"></script>

<!-- 4. GSAP Core -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>

<!-- 5. GSAP ScrollTrigger -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/ScrollTrigger.min.js"></script>

<!-- 6. Splitting.js (animación de texto por letra) -->
<script src="https://unpkg.com/splitting/dist/splitting.min.js"></script>

<!-- 7. Typed.js (typewriter) -->
<script src="https://unpkg.com/typed.js@2.1.0/dist/typed.umd.js"></script>

<!-- 8. CountUp.js (contadores animados) -->
<script src="https://unpkg.com/countup.js@2.8.0/dist/countUp.umd.js"></script>

<!-- 9. Chart.js (charts de la BD) -->
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<!-- 10. D3.js (grafo de FK) -->
<script src="https://d3js.org/d3.v7.min.js"></script>

<!-- 11. Prism.js JS (syntax highlight — va después de D3) -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/prism.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/components/prism-sql.min.js"></script>

<!-- 12. Archivos propios — siempre al final -->
<script src="assets/js/main.js" defer></script>
<script src="assets/js/gsap-animations.js" defer></script>
<script src="assets/js/transitions.js" defer></script>
<script src="assets/js/cursor.js" defer></script>
<script src="assets/js/sql-features.js" defer></script>
<script src="assets/js/er-diagram.js" defer></script>
<script src="assets/js/charts.js" defer></script>
<script src="assets/js/d3-graph.js" defer></script>
```

---

## 3. IMPLEMENTACIÓN DETALLADA

---

### [IMPL-GLOBAL] Inicialización Principal (main.js)

```javascript
// main.js — punto de entrada, inicializa todo en orden

window.addEventListener('load', () => {
  // 1. Verificar dependencias críticas
  const checks = {
    gsap: typeof gsap !== 'undefined',
    ScrollTrigger: typeof ScrollTrigger !== 'undefined',
    Lenis: typeof Lenis !== 'undefined',
    Chart: typeof Chart !== 'undefined',
    d3: typeof d3 !== 'undefined',
  };

  Object.entries(checks).forEach(([lib, ok]) => {
    if (!ok) console.warn(`⚠️ NexoSport: ${lib} no cargó. Verificar CDN.`);
  });

  // 2. Smooth scroll con Lenis
  if (checks.Lenis) initLenis();

  // 3. Registrar plugin GSAP
  if (checks.gsap && checks.ScrollTrigger) {
    gsap.registerPlugin(ScrollTrigger);
    initRevealAnimations();
    initHeroParallax();
  } else {
    // Fallback CSS puro
    document.querySelectorAll('.reveal').forEach(el => el.classList.add('visible'));
  }

  // 4. Features individuales
  initNavScroll();
  initNavActiveSection();
  initCounters();
  initTypewriter();
  initHeroSplitting();
  initTiltCards();
  initCopyButtons();
  initDMLFilters();
  initNormalizacionTabs();
  if (checks.Chart) initCharts();
  if (checks.d3) initD3Graph();

  // 5. Cursor (solo desktop)
  if (window.innerWidth > 768 && !window.matchMedia('(hover: none)').matches) {
    initCursor();
  }

  console.log('✓ NexoSport v2 — IRONDEV\'S — EGI 2025B — Todas las features inicializadas.');
});
```

---

### [IMPL-LENIS] Smooth Scroll Global

```javascript
// En main.js

function initLenis() {
  const lenis = new Lenis({
    duration: 1.2,
    easing: t => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
    direction: 'vertical',
    smooth: true,
  });

  // Conectar Lenis con GSAP ScrollTrigger
  lenis.on('scroll', ScrollTrigger.update);

  gsap.ticker.add(time => lenis.raf(time * 1000));
  gsap.ticker.lagSmoothing(0);

  // Guardar referencia global para usar en transiciones
  window._lenis = lenis;
}
```

---

### [IMPL-F-00] NAV

```javascript
// En main.js

function initNavScroll() {
  const nav = document.getElementById('main-nav');
  const progressBar = document.getElementById('nav-progress');

  window.addEventListener('scroll', () => {
    // Estado scrolled
    nav.classList.toggle('scrolled', window.scrollY > 60);

    // Progress bar
    const max = document.documentElement.scrollHeight - window.innerHeight;
    progressBar.style.width = `${(window.scrollY / max) * 100}%`;
  }, { passive: true });
}

function initNavActiveSection() {
  const sections = document.querySelectorAll('section[id]');
  const links = document.querySelectorAll('.nav-links a[data-section]');

  const obs = new IntersectionObserver(entries => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        links.forEach(a => a.classList.remove('active'));
        const match = document.querySelector(
          `.nav-links a[data-section="${entry.target.id}"]`
        );
        if (match) match.classList.add('active');
      }
    });
  }, { threshold: 0.35 });

  sections.forEach(s => obs.observe(s));
}
```

```css
/* nav.css */
#main-nav {
  position: fixed; top: 0; left: 0; right: 0; z-index: 100;
  padding: 0 2rem; height: 60px;
  display: flex; align-items: center; justify-content: space-between;
  transition: background 0.3s ease, border-color 0.3s ease;
}
#main-nav.scrolled {
  background: rgba(10,10,15,0.92);
  backdrop-filter: blur(20px);
  border-bottom: 1px solid var(--border);
}
.nav-progress {
  position: absolute; bottom: -1px; left: 0;
  height: 2px; background: var(--accent);
  width: 0%; transition: width 0.1s linear;
}
.nav-links a { color: var(--muted); text-decoration: none; transition: all 0.2s; }
.nav-links a:hover {
  color: var(--accent);
  text-shadow: 1px 0 var(--accent2), -1px 0 var(--danger);
}
.nav-links a.active {
  color: var(--accent);
  border-bottom: 1px solid var(--accent);
}
```

---

### [IMPL-F-01-A] Parallax Hero con GSAP

```javascript
// En gsap-animations.js

function initHeroParallax() {
  const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (prefersReduced) return;

  gsap.timeline({
    scrollTrigger: {
      trigger: '#hero',
      start: 'top top',
      end: 'bottom top',
      scrub: true
    }
  })
  .to('.hero-glow',  { yPercent: -15, ease: 'none' }, 0)
  .to('.hero-glow2', { yPercent: -10, ease: 'none' }, 0)
  .to('.hero-tag',   { yPercent: -50, opacity: 0, ease: 'none' }, 0)
  .to('.hero-title', { yPercent: -30, ease: 'none' }, 0)
  .to('.hero-sub',   { yPercent: -40, opacity: 0, ease: 'none' }, 0)
  .to('.hero-stats', { yPercent: -50, opacity: 0, ease: 'none' }, 0);
}
```

---

### [IMPL-F-01-B] Contadores con CountUp.js

```html
<!-- HTML: agregar data-target y data-suffix a los stats del hero -->
<span class="hero-stat-num" id="counter-tablas">12</span>
<span class="hero-stat-num" id="counter-registros">80</span>
<span class="hero-stat-num" id="counter-queries">8</span>
```

```javascript
// En main.js

function initCounters() {
  const options = { duration: 1.5, useEasing: true, useGrouping: false };

  ScrollTrigger.create({
    trigger: '.hero-stats',
    start: 'top 80%',
    once: true,
    onEnter: () => {
      new countUp.CountUp('counter-tablas', 12, options).start();
      new countUp.CountUp('counter-registros', 80, { ...options, suffix: '+' }).start();
      new countUp.CountUp('counter-queries', 8, options).start();
    }
  });
}
```

---

### [IMPL-F-01-C] Typewriter con Typed.js

```javascript
// En main.js

function initTypewriter() {
  new Typed('.hero-sub', {
    strings: [
      'Sistema de base de datos relacional para un e-commerce deportivo. Diseñado, normalizado e implementado por IRONDEV\'S.',
    ],
    typeSpeed: 30,
    showCursor: true,
    cursorChar: '|',
    onComplete: (self) => {
      // El cursor queda parpadeando al terminar — Typed.js lo maneja solo
    }
  });
}
```

---

### [IMPL-F-01-SPLITTING] Animación de Título con Splitting.js

```javascript
// En main.js — anima el título del hero dividiendo en caracteres al cargar

function initHeroSplitting() {
  const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (prefersReduced) return;

  Splitting({ target: '.hero-title', by: 'chars' });

  gsap.from('.hero-title .char', {
    opacity: 0,
    y: 60,
    rotationX: -90,
    stagger: 0.025,
    duration: 0.8,
    ease: 'Power3.out',
    delay: 0.3
  });
}
```

```css
/* animations.css — necesario para Splitting */
.hero-title .char { display: inline-block; }
```

---

### [IMPL-F-04] NORMALIZACIÓN — Tabs con Diff Visual

```javascript
// En main.js

function initNormalizacionTabs() {
  const tabs = document.querySelectorAll('.tab-btn');
  const panels = document.querySelectorAll('.tab-panel');

  tabs.forEach(tab => {
    tab.addEventListener('click', () => {
      const target = tab.dataset.tab;

      tabs.forEach(t => t.classList.remove('active'));
      tab.classList.add('active');

      panels.forEach(panel => {
        if (panel.id === `tab-${target}`) {
          gsap.fromTo(panel,
            { opacity: 0, x: 20 },
            { opacity: 1, x: 0, duration: 0.4, ease: 'Power2.out',
              onStart: () => panel.classList.add('active')
            }
          );
        } else {
          panel.classList.remove('active');
        }
      });
    });
  });
}
```

```html
<!-- Ejemplo de tabla diff para la sección normalización -->
<!-- Los datos son coherentes con NexoSport -->

<!-- Tabla desnormalizada (antes de 1FN) -->
<table class="diff-table">
  <thead>
    <tr>
      <th>id_pedido</th>
      <th>cliente_nombre</th>  <!-- se va en 2FN -->
      <th>producto1</th>       <!-- grupo repetitivo — se elimina en 1FN -->
      <th>producto2</th>       <!-- grupo repetitivo — se elimina en 1FN -->
      <th>ciudad_envio</th>    <!-- dependencia transitiva — se va en 3FN -->
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>1001</td>
      <td>Valentina Gómez</td>
      <td class="diff-remove">Zapatillas Nike Running</td>
      <td class="diff-remove">Remera Adidas Dri-Fit</td>
      <td class="diff-warn">Mendoza</td>
    </tr>
  </tbody>
</table>
```

```css
/* sections.css */
.diff-remove {
  text-decoration: line-through;
  color: var(--danger);
  background: rgba(255,77,109,0.08);
}
.diff-new {
  color: var(--success);
  background: rgba(0,224,150,0.08);
}
.diff-warn {
  color: var(--warning);
  background: rgba(255,179,71,0.08);
}
```

---

### [IMPL-F-05-A] Copy to Clipboard

```javascript
// En sql-features.js

function initCopyButtons() {
  document.querySelectorAll('.code-card').forEach(card => {
    const header = card.querySelector('.code-card-header');
    const btn = document.createElement('button');
    btn.className = 'copy-btn';
    btn.innerHTML = '<span class="copy-icon">⎘</span> Copiar';
    header.appendChild(btn);

    btn.addEventListener('click', async (e) => {
      e.stopPropagation();
      const code = card.querySelector('code').innerText;
      try {
        await navigator.clipboard.writeText(code);
        btn.innerHTML = '✓ Copiado';
        btn.classList.add('copied');
        // Flash del borde de la card
        gsap.to(card, {
          boxShadow: '0 0 0 1px var(--success)',
          duration: 0.1,
          yoyo: true, repeat: 3
        });
        setTimeout(() => {
          btn.innerHTML = '<span class="copy-icon">⎘</span> Copiar';
          btn.classList.remove('copied');
        }, 2000);
      } catch {
        // Fallback para Safari
        const ta = document.createElement('textarea');
        ta.value = code;
        document.body.appendChild(ta);
        ta.select();
        document.execCommand('copy');
        document.body.removeChild(ta);
      }
    });
  });
}
```

---

### [IMPL-F-06-A] Filtros DML

```javascript
// En sql-features.js

function initDMLFilters() {
  const filterBtns = document.querySelectorAll('.dml-filter-btn');
  const cards = document.querySelectorAll('.code-card[data-type]');

  filterBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      filterBtns.forEach(b => b.classList.remove('active'));
      btn.classList.add('active');

      const type = btn.dataset.filter; // 'all' | 'select' | 'insert' | 'update' | 'delete'

      cards.forEach(card => {
        const show = type === 'all' || card.dataset.type === type;
        gsap.to(card, {
          opacity: show ? 1 : 0.15,
          scale: show ? 1 : 0.97,
          duration: 0.3,
          ease: 'Power2.out'
        });
        card.style.pointerEvents = show ? 'all' : 'none';
      });
    });
  });
}
```

---

### [IMPL-F-07] VISUALIZACIONES — Chart.js

```javascript
// En charts.js
// Todos los datos son coherentes con la BD real de NexoSport

function initCharts() {
  const chartDefaults = {
    color: '#F0F0F8',
    font: { family: 'Inter, sans-serif' }
  };
  Chart.defaults.color = chartDefaults.color;
  Chart.defaults.font.family = chartDefaults.font.family;

  initCategoryChart();
  initStockChart();
  initOrderStatusChart();
  initTableMetricsChart();
}

// F-07-A: Distribución de productos por categoría
function initCategoryChart() {
  const ctx = document.getElementById('chart-categorias').getContext('2d');
  new Chart(ctx, {
    type: 'doughnut',
    data: {
      labels: ['Running', 'Fútbol', 'Natación', 'Ciclismo', 'Atletismo'],
      datasets: [{
        data: [8, 6, 5, 4, 3],  // Datos reales de la BD NexoSport
        backgroundColor: [
          '#E8FF00', '#00E5FF', '#00E096', '#FFB347', '#FF4D6D'
        ],
        borderColor: '#111118',
        borderWidth: 2,
        hoverOffset: 8
      }]
    },
    options: {
      responsive: true,
      plugins: {
        legend: { position: 'right' },
        tooltip: {
          callbacks: {
            label: ctx => ` ${ctx.label}: ${ctx.raw} productos (${Math.round(ctx.parsed / 26 * 100)}%)`
          }
        }
      },
      animation: {
        animateRotate: true,
        duration: 1200,
        easing: 'easeOutQuart'
      }
    }
  });
}

// F-07-B: Stock actual vs stock mínimo (productos críticos)
function initStockChart() {
  const ctx = document.getElementById('chart-stock').getContext('2d');
  new Chart(ctx, {
    type: 'bar',
    data: {
      labels: [
        'Zapatillas Nike Running',
        'Pelota Molten F5',
        'Remera Adidas Dri-Fit',
        'Casco Ciclismo Trek',
        'Malla Speedo Pro',
        'Botines Puma Future',
        'Bicicleta Trek FX3',
        'Shorts Running New Balance'
      ],
      datasets: [
        {
          label: 'Stock actual',
          data: [3, 2, 8, 1, 5, 4, 1, 6],
          backgroundColor: '#00E5FF88',
          borderColor: '#00E5FF',
          borderWidth: 1
        },
        {
          label: 'Stock mínimo',
          data: [5, 5, 5, 3, 5, 5, 2, 5],
          backgroundColor: '#FF4D6D44',
          borderColor: '#FF4D6D',
          borderWidth: 1
        }
      ]
    },
    options: {
      indexAxis: 'y',
      responsive: true,
      plugins: { legend: { position: 'top' } },
      scales: {
        x: {
          grid: { color: 'rgba(255,255,255,0.05)' },
          ticks: { color: '#7A7A95' }
        },
        y: {
          grid: { color: 'rgba(255,255,255,0.05)' },
          ticks: { color: '#F0F0F8', font: { size: 11 } }
        }
      }
    }
  });
}

// F-07-D: Pedidos por estado
function initOrderStatusChart() {
  const ctx = document.getElementById('chart-estados').getContext('2d');
  new Chart(ctx, {
    type: 'bar',
    data: {
      labels: ['Pendiente', 'En tránsito', 'Entregado', 'Cancelado'],
      datasets: [{
        label: 'Cantidad de pedidos',
        data: [12, 18, 35, 8],  // Datos reales de la BD
        backgroundColor: ['#FFB34788', '#00E5FF88', '#00E09688', '#FF4D6D88'],
        borderColor: ['#FFB347', '#00E5FF', '#00E096', '#FF4D6D'],
        borderWidth: 1,
        borderRadius: 4
      }]
    },
    options: {
      responsive: true,
      scales: {
        y: {
          grid: { color: 'rgba(255,255,255,0.05)' },
          ticks: { color: '#7A7A95' }
        },
        x: { ticks: { color: '#F0F0F8' } }
      }
    }
  });
}
```

---

### [IMPL-F-07-C] Grafo D3 de Dependencias FK

```javascript
// En d3-graph.js
// Visualiza las 12 tablas de NexoSport y sus FK como un force-directed graph

const nexosportSchema = {
  nodes: [
    { id: 'usuarios',              group: 'core' },
    { id: 'clientes',              group: 'core' },
    { id: 'productos',             group: 'comercial' },
    { id: 'categorias',            group: 'comercial' },
    { id: 'proveedores',           group: 'comercial' },
    { id: 'pedidos',               group: 'core' },
    { id: 'detalle_pedidos',       group: 'comercial' },
    { id: 'carritos',              group: 'comercial' },
    { id: 'inventario',            group: 'comercial' },
    { id: 'cupones_descuento',     group: 'comercial' },
    { id: 'empresas_transporte',   group: 'logistica' },
    { id: 'seguimiento_envios',    group: 'logistica' },
  ],
  links: [
    { source: 'clientes',           target: 'usuarios',            fk: 'id_usuario' },
    { source: 'pedidos',            target: 'clientes',            fk: 'id_cliente' },
    { source: 'detalle_pedidos',    target: 'pedidos',             fk: 'id_pedido' },
    { source: 'detalle_pedidos',    target: 'productos',           fk: 'id_producto' },
    { source: 'productos',          target: 'categorias',          fk: 'id_categoria' },
    { source: 'productos',          target: 'proveedores',         fk: 'id_proveedor' },
    { source: 'carritos',           target: 'clientes',            fk: 'id_cliente' },
    { source: 'carritos',           target: 'productos',           fk: 'id_producto' },
    { source: 'inventario',         target: 'productos',           fk: 'id_producto' },
    { source: 'seguimiento_envios', target: 'pedidos',             fk: 'id_pedido' },
    { source: 'seguimiento_envios', target: 'empresas_transporte', fk: 'id_empresa' },
  ]
};

const groupColors = {
  core:      '#E8FF00',
  comercial: '#00E5FF',
  logistica: '#FFB347'
};

function initD3Graph() {
  const container = document.getElementById('d3-fk-graph');
  if (!container) return;

  const width  = container.clientWidth || 800;
  const height = 500;

  const svg = d3.select('#d3-fk-graph')
    .append('svg')
    .attr('width', width)
    .attr('height', height)
    .attr('viewBox', `0 0 ${width} ${height}`);

  // Fondo transparente (hereda --bg del contenedor)
  svg.append('rect').attr('width', width).attr('height', height)
    .attr('fill', 'transparent');

  // Definir flecha para las líneas de FK
  svg.append('defs').append('marker')
    .attr('id', 'arrow').attr('viewBox', '0 -5 10 10')
    .attr('refX', 20).attr('refY', 0)
    .attr('markerWidth', 6).attr('markerHeight', 6)
    .attr('orient', 'auto')
    .append('path').attr('d', 'M0,-5L10,0L0,5').attr('fill', '#7A7A95');

  const simulation = d3.forceSimulation(nexosportSchema.nodes)
    .force('link', d3.forceLink(nexosportSchema.links).id(d => d.id).distance(130))
    .force('charge', d3.forceManyBody().strength(-400))
    .force('center', d3.forceCenter(width / 2, height / 2))
    .force('collision', d3.forceCollide().radius(50));

  // Links (aristas FK)
  const link = svg.append('g').selectAll('line')
    .data(nexosportSchema.links).enter().append('line')
    .attr('stroke', '#7A7A95').attr('stroke-width', 1.5)
    .attr('stroke-opacity', 0.6)
    .attr('marker-end', 'url(#arrow)');

  // Tooltip para FK
  const tooltip = d3.select('body').append('div')
    .attr('class', 'd3-tooltip')
    .style('position', 'absolute').style('opacity', 0)
    .style('background', '#1A1A24').style('border', '1px solid rgba(232,255,0,0.3)')
    .style('color', '#F0F0F8').style('padding', '6px 12px')
    .style('border-radius', '6px').style('font-size', '0.75rem')
    .style('pointer-events', 'none');

  link.on('mouseover', (event, d) => {
    tooltip.transition().duration(150).style('opacity', 1);
    tooltip.html(`FK: <strong style="color:#E8FF00">${d.fk}</strong>`)
      .style('left', (event.pageX + 10) + 'px')
      .style('top', (event.pageY - 20) + 'px');
  }).on('mouseout', () => {
    tooltip.transition().duration(200).style('opacity', 0);
  });

  // Nodos (tablas)
  const node = svg.append('g').selectAll('g')
    .data(nexosportSchema.nodes).enter().append('g')
    .call(d3.drag()
      .on('start', (event, d) => { if (!event.active) simulation.alphaTarget(0.3).restart(); d.fx = d.x; d.fy = d.y; })
      .on('drag',  (event, d) => { d.fx = event.x; d.fy = event.y; })
      .on('end',   (event, d) => { if (!event.active) simulation.alphaTarget(0); d.fx = null; d.fy = null; })
    );

  // Rectángulo del nodo
  node.append('rect')
    .attr('rx', 6).attr('ry', 6)
    .attr('width', 130).attr('height', 32)
    .attr('x', -65).attr('y', -16)
    .attr('fill', '#111118')
    .attr('stroke', d => groupColors[d.group])
    .attr('stroke-width', 1.5)
    .style('cursor', 'grab');

  // Label del nodo
  node.append('text')
    .text(d => d.id)
    .attr('text-anchor', 'middle')
    .attr('dy', '0.35em')
    .attr('fill', '#F0F0F8')
    .attr('font-size', '11px')
    .attr('font-family', 'JetBrains Mono, monospace');

  // Highlight en hover
  node.on('mouseover', (event, d) => {
    const connectedIds = new Set(
      nexosportSchema.links
        .filter(l => l.source.id === d.id || l.target.id === d.id)
        .flatMap(l => [l.source.id, l.target.id])
    );
    node.selectAll('rect').attr('opacity', n => connectedIds.has(n.id) ? 1 : 0.25);
    link.attr('stroke-opacity', l => (l.source.id === d.id || l.target.id === d.id) ? 1 : 0.05)
      .attr('stroke', l => (l.source.id === d.id || l.target.id === d.id) ? '#E8FF00' : '#7A7A95');
  }).on('mouseout', () => {
    node.selectAll('rect').attr('opacity', 1);
    link.attr('stroke-opacity', 0.6).attr('stroke', '#7A7A95');
  });

  // Tick de simulación
  simulation.on('tick', () => {
    link
      .attr('x1', d => d.source.x).attr('y1', d => d.source.y)
      .attr('x2', d => d.target.x).attr('y2', d => d.target.y);
    node.attr('transform', d => `translate(${d.x},${d.y})`);
  });
}
```

---

### [IMPL-F-GLOBAL-01] Transiciones Cinematográficas

```javascript
// En transitions.js

class NexoTransition {
  constructor() {
    this.overlay = this.buildOverlay();
    this.busy = false;
    this.bindLinks();
  }

  buildOverlay() {
    const el = document.createElement('div');
    el.id = 'transition-overlay';
    Object.assign(el.style, {
      position: 'fixed', inset: '0', zIndex: '9999',
      background: 'var(--bg)', opacity: '0', pointerEvents: 'none'
    });
    document.body.appendChild(el);
    return el;
  }

  bindLinks() {
    document.querySelectorAll('a[href^="#"]').forEach(link => {
      link.addEventListener('click', e => {
        e.preventDefault();
        const target = document.querySelector(link.getAttribute('href'));
        if (target && !this.busy) this.go(target);
      });
    });
  }

  go(target) {
    this.busy = true;
    const ov = this.overlay;

    gsap.timeline()
      .to(ov, { opacity: 1, duration: 0.25, ease: 'Power2.in',
        onStart: () => { ov.style.pointerEvents = 'all'; }
      })
      .call(() => {
        if (window._lenis) {
          window._lenis.scrollTo(target, { immediate: true });
        } else {
          target.scrollIntoView({ behavior: 'instant' });
        }
      })
      .to(ov, { opacity: 0, duration: 0.4, ease: 'Power2.out',
        onComplete: () => {
          ov.style.pointerEvents = 'none';
          this.busy = false;
        }
      });
  }
}

document.addEventListener('DOMContentLoaded', () => {
  if (typeof gsap !== 'undefined') new NexoTransition();
});
```

---

### [IMPL-F-08] EQUIPO — HTML

```html
<!-- Sección Equipo — datos coherentes con el proyecto -->
<section id="equipo" class="section">
  <div class="section-inner">
    <p class="section-label reveal">EQUIPO</p>
    <h2 class="section-title reveal">IRONDEV'S</h2>
    <p class="section-sub reveal">
      Cinco integrantes, un modelo relacional, un solo estándar.
      Tecnicatura en Desarrollo de Software · ITU Mendoza · 2025B
    </p>

    <div class="team-grid">
      <div class="team-card reveal" data-tilt>
        <div class="team-avatar" style="border-color: var(--accent)">AD</div>
        <div class="team-name">Alejandro Díaz</div>
        <span class="team-badge" style="--c: var(--accent)">Diseño de BD</span>
        <p class="team-area">Modelado de entidades, relaciones y restricciones</p>
      </div>

      <div class="team-card reveal" data-tilt>
        <div class="team-avatar" style="border-color: var(--accent2)">JA</div>
        <div class="team-name">Josué Aguirre</div>
        <span class="team-badge" style="--c: var(--accent2)">DDL</span>
        <p class="team-area">Scripts CREATE TABLE, constraints e índices</p>
      </div>

      <div class="team-card reveal" data-tilt>
        <div class="team-avatar" style="border-color: var(--success)">LM</div>
        <div class="team-name">Leonardo Milow</div>
        <span class="team-badge" style="--c: var(--success)">DML</span>
        <p class="team-area">Queries SELECT, INSERT, UPDATE y DELETE avanzados</p>
      </div>

      <div class="team-card reveal" data-tilt>
        <div class="team-avatar" style="border-color: var(--warning)">ML</div>
        <div class="team-name">Mateo Luján</div>
        <span class="team-badge" style="--c: var(--warning)">Frontend</span>
        <p class="team-area">Landing page, visualizaciones y experiencia visual</p>
      </div>

      <div class="team-card reveal" data-tilt>
        <div class="team-avatar" style="border-color: var(--danger)">RA</div>
        <div class="team-name">Rocío Avezon</div>
        <span class="team-badge" style="--c: var(--danger)">Normalización</span>
        <p class="team-area">Proceso 1FN → 2FN → 3FN y documentación técnica</p>
      </div>
    </div>
  </div>
</section>
```

---

## 4. WORKFLOW STITCH + ANTIGRAVITY

### Setup en Antigravity (MCP nativo)

```
1. En Antigravity → Settings → MCP Servers → Add Server
2. Name: "stitch"
   Command: npx stitch-mcp
3. Guardar. Reiniciar servidor MCP si es necesario.
4. Verificar: los tools build_site y get_screen_code deben aparecer disponibles.
```

### Uso desde Antigravity

Una vez conectado, dentro del chat del IDE podés usar los tools directamente:

```
// Para rediseñar una sección existente:
"Usando stitch-mcp, tomá esta screenshot del hero de NexoSport
y rediseñalo manteniendo: dark theme #0A0A0F, acento #E8FF00,
tipografía Barlow Condensed. Agregar mayor profundidad con
glows multicapa. Exportar HTML + CSS."

// Para crear la sección de visualizaciones desde cero:
"Usando build_site: diseñá una sección de data visualization
con 4 containers para charts. Dark theme. Grid 2x2 en desktop,
1 col en mobile. Cada container: título, subtítulo, área de canvas.
Paleta: #E8FF00, #00E5FF, #00E096, #FFB347 sobre #111118."
```

### Tabla de traducción Tailwind → CSS NexoSport

| Tailwind (output de Stitch) | CSS NexoSport |
|---|---|
| `bg-[#0A0A0F]` | `var(--bg)` |
| `bg-[#111118]` | `var(--bg2)` |
| `bg-[#1A1A24]` | `var(--bg3)` |
| `text-[#E8FF00]` | `var(--accent)` |
| `text-[#00E5FF]` | `var(--accent2)` |
| `text-[#F0F0F8]` | `var(--text)` |
| `text-[#7A7A95]` | `var(--muted)` |
| `border-white/[0.08]` | `var(--border)` |
| `border-[#E8FF00]/30` | `var(--border-accent)` |
| `text-[#FF4D6D]` | `var(--danger)` |
| `text-[#00E096]` | `var(--success)` |
| `text-[#FFB347]` | `var(--warning)` |
| `font-['Barlow_Condensed']` | `font-family: 'Barlow Condensed'` |
| `font-['JetBrains_Mono']` | `font-family: 'JetBrains Mono'` |

---

## 5. PLAN DE MIGRACIÓN v1 → v2

```
FASE 1 — BASE (1 día)
├── Separar v1 en archivos modulares (css/ y js/)
├── Agregar todos los CDN en orden correcto
├── Verificar que v1 sigue funcionando idéntica
└── Inicializar main.js con verificación de dependencias

FASE 2 — ANIMACIONES GSAP (2 días)
├── initRevealAnimations() con ScrollTrigger.batch
├── initHeroParallax() con scrub
├── initLenis() smooth scroll global
└── Splitting.js en título hero

FASE 3 — HERO FEATURES (1 día)
├── CountUp.js en stats
├── Typed.js en subtítulo
└── Glow cursor follower

FASE 4 — TRANSICIONES (1 día)
├── NexoTransition class
├── Integrar con Lenis
└── Testing en todas las secciones

FASE 5 — MEJORAS DDL/DML (2 días)
├── Prism.js reemplazando syntax highlight manual
├── Copy to clipboard
├── Filtros DML
└── Explicación inline + mock result tables

FASE 6 — NORMALIZACIÓN MEJORADA (1 día)
├── Diff visual con clases CSS
├── Tab switcher con animación slide GSAP
└── Tooltips de definición formal

FASE 7 — VISUALIZACIONES D3 + Chart.js (3 días)
├── Chart.js: donut categorías + bar stock + bar estados
├── D3: force graph FK entre las 12 tablas
├── CountUp en métricas de la sección
└── Testing de performance con los charts cargados

FASE 8 — STITCH INTEGRATION (paralelo a Fases 5-7)
├── Conectar stitch-mcp en Antigravity
├── Rediseñar hero y sección equipo con Stitch
├── Traducir Tailwind → CSS custom
└── Integrar mejoras de layout

FASE 9 — EQUIPO (1 día)
├── HTML + CSS team grid
└── Tilt 3D + reveal staggered GSAP

FASE 10 — QA FINAL (1 día)
├── Lighthouse ≥ 90 performance
├── Test prefers-reduced-motion
├── Cross-browser: Chrome, Firefox, Safari, Edge
├── Mobile: 375px, 768px, 1024px
├── Verificar coherencia de datos NexoSport en todo el contenido
└── Dry-run completo simulando el EGI (navegación en vivo, queries)
```

---

## 6. CHECKLIST FINAL PARA EL EGI

```
COHERENCIA DE DATOS
[ ] Todos los nombres de productos son artículos deportivos reales
[ ] Todos los nombres de clientes son argentinos
[ ] Los precios están en ARS y son verosímiles
[ ] Las categorías coinciden exactamente con las de la BD
[ ] Los números del hero (12 tablas, 80+ registros, 8 queries) son exactos
[ ] Las empresas de transporte son reales (Andreani, OCA, Correo Argentino)

FUNCIONALIDAD CRÍTICA PARA EL EGI
[ ] Todas las queries SQL son copiables con un click
[ ] Ingeniería inversa tiene sección/card propia destacada
[ ] La normalización muestra el proceso con datos de NexoSport (no datos genéricos)
[ ] El diagrama ER muestra las 12 tablas y se puede interactuar en vivo
[ ] Los charts cargan sin errores de consola

ANIMACIONES Y PERFORMANCE
[ ] prefers-reduced-motion implementado en GSAP, Lenis y Typed.js
[ ] Lenis no interfiere con el scroll nativo en mobile
[ ] D3 graph no freezea el browser (testar con CPU throttling 4x)
[ ] Todos los CDN cargan (testar sin internet: preparar versiones locales)
[ ] Lighthouse Performance ≥ 90

NAVEGACIÓN
[ ] Nav smooth scroll funciona a todas las secciones
[ ] Transiciones cinematográficas sin parpadeo visible
[ ] Sección activa en nav siempre correcta
[ ] Mobile drawer abre y cierra

STITCH + ANTIGRAVITY
[ ] stitch-mcp aparece en la lista de MCP servers de Antigravity
[ ] Tools build_site y get_screen_code disponibles
[ ] Ningún color hardcodeado (hex) en el CSS final — todos son var(--)
```

---

## 7. DEBUG FRECUENTE

| Síntoma | Causa probable | Fix |
|---|---|---|
| GSAP no anima nada | ScrollTrigger no registrado | `gsap.registerPlugin(ScrollTrigger)` antes de usarlo |
| Lenis + GSAP conflicto | Ticker no conectado | `lenis.on('scroll', ScrollTrigger.update)` |
| D3 graph sale fuera del contenedor | viewBox mal calculado | Usar `container.clientWidth` en lugar de valor fijo |
| Chart.js no renderiza | Canvas sin width/height | Agregar `width` y `height` al `<canvas>` o usar `responsive: true` |
| Prism no colorea el código | Clase `language-sql` faltante | Agregar `class="language-sql"` a cada `<code>` |
| Copy falla en Safari | HTTPS requerido o `execCommand` deprecado | Usar fallback `execCommand` (ya incluido en IMPL-F-05-A) |
| Transición parpadea | Overlay no cubrió a tiempo | Reducir threshold de `onStart` o usar `onStart` del tween |
| Splitting rompe el layout del título | Chars con `display:inline` | Agregar `.char { display: inline-block }` |
| CountUp muestra NaN | ID del elemento incorrecto | Verificar que el `id` en HTML coincide con el pasado a CountUp |
| stitch-mcp no aparece en Antigravity | npx no encontrado en PATH | Verificar que Node.js está instalado y `npx` está en PATH del sistema |
