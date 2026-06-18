# NexoSport — Documento de Diseño de la Aplicación

**De la base de datos al e-commerce: arquitectura, alcance del MVP y plan de implementación**

**Integrantes:** Alejandro Díaz · Josue Aguirre · Leonardo Milov · Mateo Luján · Rocío Avezón

**Instituto Tecnológico Universitario (ITU) — Mendoza, AR**
**Ingeniería de Software — 2026**

---

# 1. Introducción y propósito

Este documento define el diseño de la aplicación NexoSport, el sistema de e-commerce deportivo cuya base de datos relacional ya fue modelada, normalizada (3FN) e implementada en MySQL como entregable previo de la materia.

El objetivo de este documento es trazar el puente entre esa base de datos —que ya contiene 23 tablas, 5 vistas, 5 triggers y 5 procedimientos almacenados— y una aplicación funcional.

La base de datos fue diseñada bajo el principio de _database-first integrity_: gran parte de las reglas de negocio (validación de stock, transición de estados de pedido, anti-fraude de cupones, límites de crédito mayorista) ya están garantizadas por el propio motor mediante constraints, triggers y procedimientos almacenados.

El backend no debe reimplementar estas reglas, sino orquestarlas y traducir sus resultados (incluyendo los errores que los triggers señalan con `SIGNAL SQLSTATE '45000'`) a respuestas HTTP comprensibles.

Este es un proyecto académico (EGI / Ingeniería de Software) que además se diseña con la intención explícita de que pueda evolucionar hacia un sistema realmente utilizable. Por ese motivo, las decisiones de este documento priorizan bases sólidas y mantenibles por sobre la velocidad de entrega inmediata, dentro de un presupuesto de herramientas gratuitas.

## 1.1 Objetivos del documento

- Definir el alcance funcional del primer incremento (MVP) de manera concreta y acotada.
- Fijar el stack tecnológico y justificar la elección frente a las alternativas consideradas.
- Establecer la arquitectura de capas y el mapeo de roles de usuario a permisos y rutas.
- Proponer la estructura de carpetas del proyecto.
- Listar los endpoints REST iniciales agrupados por servicio, como contrato entre frontend y backend.

## 1.2 Filosofía de diseño heredada de la base de datos

Las reglas de negocio estructurales y de procedimiento ya definidas para NexoSport establecen, entre otras, las siguientes restricciones:

- El catálogo solo debe listar productos con estado "activo" y stock actual mayor a cero.
- Todo pedido generado online requiere un registro de pago asociado.
- La modalidad de pago "cuenta corriente" es exclusiva de clientes mayoristas y no puede superar su límite de crédito.
- Un pedido nace "pendiente" y solo avanza a "confirmado" o "en_preparacion" cuando el pago está "aprobado".
- Un cupón se valida como activo, vigente y no redimido previamente por el cliente antes de aplicarse.

> **Implicancia de diseño:** el backend no debe contener lógica duplicada de validación de stock, cálculo de subtotales o transición de estados de pedido. Su responsabilidad es invocar los procedimientos almacenados existentes (`registrar_entrada_mercaderia`, `aplicar_cupon_promocional`, `generar_despacho_logistico`, `amortizar_deuda_ctacte`, `convertir_carrito_a_pedido`) y traducir los errores `SIGNAL SQLSTATE '45000'` que estos lanzan en respuestas HTTP con códigos y mensajes apropiados.

---

# 2. Alcance del primer incremento (MVP)

Sin una fecha de entrega fija, se optó por acotar el primer incremento a un conjunto de flujos que demuestran el sistema de punta a punta para los tres roles, dejando funcionalidades de negocio más específicas (B2B avanzado) para una segunda iteración.

## 2.1 Incluido en el MVP

| Módulo                | Rol principal            | Funcionalidad                                                                                                        |
| --------------------- | ------------------------ | -------------------------------------------------------------------------------------------------------------------- |
| Catálogo público      | Cliente                  | Listado y búsqueda de productos activos con stock > 0, filtro por categoría, detalle de producto, opiniones visibles |
| Carrito y checkout    | Cliente                  | Alta de carrito, gestión de ítems, conversión a pedido vía procedimiento existente, pago con Mercado Pago (sandbox)  |
| Cuenta de cliente     | Cliente                  | Registro, login, historial de pedidos propios, seguimiento de envío por pedido                                       |
| Ventas presenciales   | Vendedor                 | Registrar venta en sucursal, consultar stock en tiempo real                                                          |
| Gestión de catálogo   | Administrador            | Alta, baja y modificación de productos, categorías y proveedores; gestión de imágenes                                |
| Gestión de inventario | Administrador            | Registrar ingreso de mercadería (vía procedimiento), ver alertas de reposición, histórico de movimientos             |
| Panel de pedidos      | Administrador / Vendedor | Ver pedidos por estado, despachar logística (vía procedimiento), marcar avances de tracking                          |
| Autenticación y roles | Todos                    | Login con JWT, control de acceso por rol a rutas de frontend y endpoints de API                                      |

## 2.2 Postergado a una segunda iteración

- Cupones promocionales (aplicar_cupon_promocional, analisis_cupones_clientes)
- Cuenta corriente mayorista (amortizar_deuda_ctacte, panel_financiero_ctacte)
- Reportes avanzados (desempeno_comercial_productos)
- Opiniones de productos (moderación)

---

# 3. Decisiones tecnológicas

## 3.1 Stack elegido

| Capa       | Tecnología                                   | Justificación                                                                                                                               |
| ---------- | -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| Framework  | **Next.js 14+ con App Router**               | Un solo proyecto unifica frontend y backend. SSR/SSG nativo para SEO de productos. File-based routing. Sin CORS. TypeScript incluido.       |
| ORM        | **Prisma**                                   | `db pull` importa el esquema MySQL existente y genera tipos TypeScript automáticamente. Migraciones seguras.                                |
| Base datos | **MySQL 8.x** (existente)                    | 23 tablas, 5 vistas, 5 triggers, 5 SP ya implementados.                                                                                    |
| Auth       | **JWT + bcrypt**                             | Middleware de sesión sin estado. Los tokens se almacenan en httpOnly cookies.                                                               |
| UI         | **Tailwind CSS + React (generado por Stitch)** | Google Stitch exporta componentes React con Tailwind. Sin dependencias UI externas que dupliquen estilos.                          |
| Pagos      | **Mercado Pago SDK (sandbox)**               | Integración directa con Checkout Pro. Webhooks para notificación de pagos. Gratuito en sandbox.                                             |
| Diseño UX  | **Google Stitch**                            | Herramienta gratuita de Google Labs para generar UI con IA desde lenguaje natural. Exporta a React + Tailwind.                               |

## 3.2 Alternativas consideradas y descartadas

| Alternativa          | Motivo del descarte                                                                                                                           |
| -------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Express + React SPA  | Dos proyectos separados → CORS, dos deploys, sin SSR nativo (penaliza SEO de productos). Next.js da lo mismo en un solo proyecto.             |
| Spring Boot          | Java. El equipo no tiene fluidez en Java. Configuración inicial pesada para 23 entidades y 3 roles.                                           |
| FastAPI              | Python. Válido si prefieren Python, pero pierden el tipado compartido y la unificación de proyecto que da Next.js.                             |
| Django               | Python. Opinado, curva inicial alta. ORM propio que no se beneficia de Prisma.                                                                |
| SvelteKit            | Ecosistema más pequeño. Stitch exporta React, no Svelte.                                                                                      |

## 3.3 Justificación de Next.js + Prisma para este proyecto

**Next.js** permite que frontend y backend convivan en el mismo repositorio y proceso. Las API routes (`app/api/`) reemplazan un backend Express separado. Las Server Components renderizan productos en el servidor, haciendo que Google indexe cada página de producto sin configuración extra. El file-based routing elimina la necesidad de react-router.

**Prisma** se conecta a la base de datos MySQL existente con `npx prisma db pull`, generando automáticamente el cliente tipado para las 23 tablas. Esto evita escribir manualmente modelos de datos. Las migraciones de Prisma permiten evolucionar el esquema sin riesgo.

## 3.4 Frontend: una sola aplicación con rutas protegidas por rol

Se descarta mantener aplicaciones separadas para tienda pública y panel interno. Se diseña una única aplicación Next.js donde las rutas `/admin/*` y `/vendedor/*` quedan protegidas por autenticación y rol mediante middleware de Next.js.

## 3.5 Diseño de UI con Google Stitch

Google Stitch es una herramienta gratuita de Google Labs que genera UI de alta fidelidad desde lenguaje natural. Permite:

- Generar pantallas completas con prompts de texto
- Exportar a código React + Tailwind CSS
- Mantener un sistema de diseño (tema, colores, tipografía) consistente
- Conectar flujos de pantallas y prototipar

**Flujo de trabajo propuesto:**

1. Diseñar cada pantalla en Stitch (catálogo, carrito, checkout, admin, etc.)
2. Exportar el código React + Tailwind generado
3. Integrar los componentes exportados en el proyecto Next.js
4. Conectar los componentes a las API routes reales

Stitch exporta DESIGN.md que describe el sistema de diseño (fuentes, espaciado, colores, componentes), lo que permite mantener consistencia visual.

## 3.6 Pagos: Mercado Pago en modo sandbox desde el MVP

Se integrará Mercado Pago Checkout Pro en modo sandbox. El mecanismo de webhooks de Mercado Pago será el disparador natural de la transición de estados del pedido una vez aprobado el pago.

> El SDK de Mercado Pago es gratuito. En sandbox no requiere comisiones ni configuraciones de cuenta comerciales reales.

---

# 4. Arquitectura general

```
┌──────────────────────────────────────────────────────┐
│                   Next.js (Server)                    │
│                                                       │
│  ┌──────────────┐    ┌────────────────────────────┐  │
│  │  Server       │    │  API Routes                │  │
│  │  Components   │    │  /api/auth/*               │  │
│  │  (SSR/SSG)    │    │  /api/productos/*          │  │
│  │               │    │  /api/pedidos/*            │  │
│  │  Client       │    │  /api/carrito/*            │  │
│  │  Components   │    │  /api/pagos/*              │  │
│  │  (Stitch)     │    │  /api/inventario/*         │  │
│  └──────────────┘    └───────┬────────────────────┘  │
│                              │                        │
└──────────────────────────────┼────────────────────────┘
                               │
                        ┌──────▼──────┐
                        │   Prisma    │
                        │   (ORM)     │
                        └──────┬──────┘
                               │
                        ┌──────▼──────┐
                        │   MySQL     │
                        │   8.x       │
                        │ 23 tablas   │
                        │ 5 vistas    │
                        │ 5 triggers  │
                        │ 5 SP        │
                        └─────────────┘
```

Principios:

- El frontend nunca accede directamente a la base de datos.
- Toda comunicación pasa por las API routes de Next.js autenticadas mediante JWT.
- El backend delega en MySQL la validación de reglas de negocio implementadas mediante triggers y procedimientos almacenados.
- Prisma actúa como capa de acceso a datos, no como capa de negocio.
- Mercado Pago se comunica con el backend mediante webhooks.

---

# 5. Mapeo de roles y permisos

| Rol          | Acceso frontend                                      | Permisos API                                             |
| ------------ | ---------------------------------------------------- | -------------------------------------------------------- |
| Administrador| `/admin/*`, `/vendedor/*` (heredado)                 | Todos los endpoints                                      |
| Vendedor     | `/vendedor/*`                                         | CRUD ventas, consulta stock, lectura pedidos             |
| Cliente      | `/productos/*`, `/carrito/*`, `/cuenta/*`             | Propio carrito, propios pedidos, catálogo                |
| Anónimo      | `/productos/*` (solo lectura), `/auth/*`              | Catálogo (lectura), registro, login                      |

Implementado con middleware de Next.js que verifica el JWT y el rol antes de permitir el acceso a rutas protegidas.

---

# 6. Rutas de frontend

| Ruta                     | Acceso                  | Contenido                                           |
| ------------------------ | ----------------------- | --------------------------------------------------- |
| `/`                      | Público                 | Landing page / catálogo destacado                   |
| `/productos`             | Público                 | Catálogo con filtros y búsqueda                     |
| `/productos/[id]`        | Público                 | Detalle de producto con opiniones                   |
| `/auth/login`            | Anónimo                 | Inicio de sesión                                    |
| `/auth/registro`         | Anónimo                 | Registro de cliente                                 |
| `/carrito`               | Cliente                 | Carrito de compras                                  |
| `/checkout`              | Cliente                 | Checkout y pago con Mercado Pago                    |
| `/cuenta/pedidos`        | Cliente                 | Historial y seguimiento de pedidos propios          |
| `/cuenta/pedidos/[id]`   | Cliente                 | Detalle y tracking de un pedido                     |
| `/vendedor/ventas`       | Vendedor, Administrador | Registro de venta presencial                        |
| `/vendedor/stock`        | Vendedor, Administrador | Consulta de inventario en tiempo real               |
| `/admin/productos`       | Administrador           | CRUD de productos, categorías y proveedores         |
| `/admin/inventario`      | Administrador           | Ingreso de mercadería y alertas                     |
| `/admin/pedidos`         | Administrador, Vendedor | Gestión de pedidos y despacho logístico             |

---

# 7. Estructura de carpetas del proyecto

```
nexosport/
├── src/
│   ├── app/                          # App Router (Next.js 14+)
│   │   ├── page.tsx                  # Landing page
│   │   ├── layout.tsx                # Layout raíz
│   │   ├── productos/
│   │   │   ├── page.tsx              # Catálogo público
│   │   │   └── [id]/page.tsx         # Detalle de producto
│   │   ├── carrito/page.tsx          # Carrito de compras
│   │   ├── checkout/page.tsx         # Checkout + Mercado Pago
│   │   ├── auth/
│   │   │   ├── login/page.tsx
│   │   │   └── registro/page.tsx
│   │   ├── cuenta/
│   │   │   └── pedidos/
│   │   │       ├── page.tsx          # Historial de pedidos
│   │   │       └── [id]/page.tsx     # Detalle de pedido
│   │   ├── vendedor/
│   │   │   ├── ventas/page.tsx
│   │   │   └── stock/page.tsx
│   │   ├── admin/
│   │   │   ├── productos/page.tsx
│   │   │   ├── inventario/page.tsx
│   │   │   └── pedidos/page.tsx
│   │   └── api/                      # API routes (backend)
│   │       ├── auth/
│   │       │   ├── login/route.ts
│   │       │   └── registro/route.ts
│   │       ├── productos/
│   │       │   ├── route.ts          # GET list, POST create
│   │       │   ├── [id]/route.ts     # GET, PUT, DELETE
│   │       │   └── [id]/opiniones/route.ts
│   │       ├── categorias/route.ts
│   │       ├── carrito/
│   │       │   ├── route.ts          # GET carrito activo
│   │       │   └── items/
│   │       │       ├── route.ts      # POST agregar item
│   │       │       └── [id]/route.ts # DELETE eliminar item
│   │       ├── pedidos/
│   │       │   ├── route.ts          # GET list, POST checkout
│   │       │   ├── [id]/route.ts     # GET detalle
│   │       │   └── [id]/despacho/route.ts
│   │       ├── inventario/
│   │       │   ├── route.ts          # GET stock actual
│   │       │   ├── ingreso/route.ts  # POST ingreso mercadería
│   │       │   └── movimientos/route.ts
│   │       ├── pagos/
│   │       │   └── route.ts          # POST crear preferencia MP
│   │       └── webhooks/
│   │           └── mercadopago/route.ts  # POST webhook MP
│   ├── components/                   # Componentes React
│   │   ├── ui/                       # Componentes base (desde Stitch)
│   │   ├── layout/                   # Header, Footer, Sidebar
│   │   ├── productos/                # ProductCard, ProductGrid
│   │   ├── carrito/                  # CartItem, CartSummary
│   │   ├── pedidos/                  # OrderTable, OrderStatus
│   │   └── admin/                    # DataTable, FormProducto
│   ├── lib/                          # Utilidades compartidas
│   │   ├── prisma.ts                 # Cliente Prisma singleton
│   │   ├── auth.ts                   # JWT utils (sign, verify)
│   │   ├── middleware.ts             # Auth + role middleware
│   │   └── mercadopago.ts            # SDK MP utils
│   ├── types/                        # Tipos compartidos
│   │   └── index.ts
│   └── styles/                       # Estilos globales
│       └── globals.css
├── prisma/
│   └── schema.prisma                 # Esquema generado con db pull
├── public/                           # Assets estáticos
│   └── images/
├── .env.local                        # Variables de entorno
├── .env.example
├── next.config.ts
├── tailwind.config.ts
├── tsconfig.json
└── package.json
```

---

# 8. Contrato inicial de API REST

## 8.1 Autenticación

| Método | Ruta                   | Acceso  | Descripción                     |
| ------ | ---------------------- | ------- | ------------------------------- |
| POST   | /api/auth/registro     | Anónimo | Registro de nuevo usuario       |
| POST   | /api/auth/login        | Anónimo | Inicio de sesión, devuelve JWT  |
| POST   | /api/auth/logout       | Usuario | Invalida sesión                 |
| GET    | /api/auth/me           | Usuario | Devuelve datos del usuario actual |

## 8.2 Catálogo

| Método | Ruta                        | Acceso                                | Descripción                       |
| ------ | --------------------------- | ------------------------------------- | --------------------------------- |
| GET    | /api/productos              | Público                               | Lista productos activos con stock |
| GET    | /api/productos?categoria=ID | Público                               | Filtro por categoría              |
| GET    | /api/productos?q=termino    | Público                               | Búsqueda por nombre               |
| GET    | /api/productos/:id          | Público                               | Detalle del producto              |
| GET    | /api/productos/:id/opiniones| Público                               | Opiniones visibles del producto   |
| POST   | /api/productos              | Administrador                         | Alta de producto                  |
| PUT    | /api/productos/:id          | Administrador, Vendedor (solo precio) | Modificación de producto          |
| DELETE | /api/productos/:id          | Administrador                         | Baja lógica (estado inactivo)     |
| GET    | /api/categorias             | Público                               | Lista de categorías activas       |

## 8.3 Inventario

| Método | Ruta                        | Acceso                  | Descripción                           |
| ------ | --------------------------- | ----------------------- | ------------------------------------- |
| GET    | /api/inventario             | Vendedor, Administrador | Stock actual por producto             |
| GET    | /api/inventario?alerta=true | Vendedor, Administrador | Productos con stock < stock_minimo    |
| POST   | /api/inventario/ingreso     | Administrador           | Invoca `registrar_entrada_mercaderia` |
| GET    | /api/inventario/movimientos | Administrador           | Histórico de movimientos              |

## 8.4 Carrito

| Método | Ruta                  | Acceso  | Descripción                                            |
| ------ | --------------------- | ------- | ------------------------------------------------------ |
| GET    | /api/carrito          | Cliente | Carrito activo del usuario autenticado                 |
| POST   | /api/carrito/items    | Cliente | Agrega ítem al carrito (valida stock vía trigger)      |
| DELETE | /api/carrito/items/:id| Cliente | Elimina ítem del carrito                               |

## 8.5 Pedidos

| Método | Ruta                     | Acceso                                            | Descripción                         |
| ------ | ------------------------ | ------------------------------------------------- | ----------------------------------- |
| POST   | /api/pedidos/checkout    | Cliente                                           | Invoca `convertir_carrito_a_pedido` |
| GET    | /api/pedidos             | Cliente (propios), Admin/Vendedor (todos)         | Lista pedidos con filtros           |
| GET    | /api/pedidos/:id         | Cliente (propio), Admin, Vendedor                 | Detalle del pedido                  |
| GET    | /api/pedidos/:id/seguimiento | Cliente, Admin, Vendedor                      | Tracking del envío                  |
| POST   | /api/pedidos/:id/despacho| Administrador                                     | Invoca `generar_despacho_logistico` |

## 8.6 Pagos

| Método | Ruta                        | Acceso       | Descripción                              |
| ------ | --------------------------- | ------------ | ---------------------------------------- |
| POST   | /api/pagos/crear-preferencia| Cliente      | Crea preferencia de pago en Mercado Pago |
| POST   | /api/webhooks/mercadopago   | Mercado Pago | Notificación de pago (webhook)           |

> El endpoint de webhook de Mercado Pago no requiere JWT de usuario, pero debe validar la firma del encabezado `X-Signature` según la documentación oficial.

## 8.7 Vendedor (venta presencial)

| Método | Ruta                  | Acceso          | Descripción                                    |
| ------ | --------------------- | --------------- | ---------------------------------------------- |
| POST   | /api/vendedor/ventas  | Vendedor, Admin | Crea carrito + checkout para venta presencial  |

---

# 9. Flujo de pago con Mercado Pago

```
Cliente               Next.js                  Mercado Pago              MySQL
   │                     │                          │                     │
   │  POST /checkout     │                          │                     │
   │────────────────────►│                          │                     │
   │                     │  POST /api/pagos/crear-preferencia             │
   │                     │─────────────────────────►│                     │
   │                     │◄─── URL de checkout ─────│                     │
   │  Redirect a MP      │                          │                     │
   │◄────────────────────│                          │                     │
   │                     │                          │                     │
   │  Paga en MP         │                          │                     │
   │────────────────────────────────────────────────►                     │
   │                     │                          │                     │
   │                     │  POST /api/webhooks/mercadopago (notificación) │
   │                     │◄─────────────────────────│                     │
   │                     │                          │                     │
   │                     │  Invoca                    │                     │
   │                     │  convertir_carrito_a_pedido                     │
   │                     │───────────────────────────────────────────────►│
   │                     │                          │                     │
   │                     │  Redirige a /cuenta/pedidos/:id                │
   │  Ve confirmación    │                          │                     │
   │◄────────────────────│                          │                     │
```

---

# 10. Próximos pasos sugeridos

1. Inicializar proyecto Next.js con App Router + Tailwind CSS + Prisma.
2. Ejecutar `npx prisma db pull` para importar el esquema MySQL existente y generar el cliente tipado.
3. Implementar autenticación (registro, login, JWT, middleware de roles).
4. Diseñar en Google Stitch las pantallas del catálogo público.
5. Implementar catálogo público conectado a la base de datos.
6. Diseñar en Google Stitch carrito y checkout.
7. Implementar carrito y checkout integrando `convertir_carrito_a_pedido`.
8. Integrar Mercado Pago en modo sandbox.
9. Diseñar en Google Stitch los paneles de vendedor y administrador.
10. Implementar paneles de vendedor y administrador.
11. Segunda iteración: cupones promocionales, cuenta corriente mayorista, reportes.

---

# 11. Consideraciones finales

Este documento de diseño está sujeto a revisión durante la implementación. Cualquier cambio de stack tecnológico, alcance funcional o arquitectura deberá reflejarse mediante una actualización formal del documento para mantener la coherencia entre diseño e implementación.

El orden propuesto prioriza flujos críticos (autenticación, catálogo, compra) antes que paneles internos, asegurando que el core del e-commerce funcione antes de agregar funcionalidades administrativas.
