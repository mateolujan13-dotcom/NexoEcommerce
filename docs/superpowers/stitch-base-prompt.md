# NexoSport — Stitch Design System Prompt

Usá este prompt como contexto inicial en Google Stitch para generar cada pantalla del e-commerce NexoSport.

---

## PROMPT BASE (copiar y pegar en Stitch antes de cada pantalla)

```
Diseñá una pantalla para NexoSport, un e-commerce argentino de artículos deportivos.

## Design System
- **Name:** NexoSport
- **Tone:** Moderno, deportivo, profesional. Oscuro o claro según el contexto.
- **Primary color:** #2563EB (blue-600)
- **Primary hover:** #1D4ED8 (blue-700)
- **Secondary/accent:** #10B981 (green-500) para estados exitosos
- **Danger:** #EF4444 (red-500) para errores/eliminar
- **Warning:** #F59E0B (amber-500) para alertas
- **Background:** bg-gray-50 para páginas, bg-white para cards
- **Cards:** bg-white, rounded-xl (border-radius: 12px), shadow-sm, border border-gray-200
- **Text:** text-gray-900 (títulos), text-gray-700 (cuerpo), text-gray-500 (secundario)
- **Font:** Inter (Google Fonts)
- **Border radius:** rounded-lg (8px) para inputs, rounded-xl (12px) para cards, rounded-full (pills/badges)
- **Buttons primarios:** bg-blue-600 text-white rounded-lg px-4 py-2 hover:bg-blue-700 transition
- **Buttons secundarios:** bg-white text-gray-700 rounded-lg border border-gray-300 px-4 py-2 hover:bg-gray-50 transition
- **Inputs:** rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500
- **Toast notifications:** Usar Sileo (`sileo.success()`, `sileo.error()`, `sileo.warning()`, `sileo.promise()`) para feedback de acciones. No usar alerts nativos ni modales de confirmación para operaciones simples.
- **Librerías UI instaladas:**
  - **shadcn/ui** — componentes base (Button, Card, Dialog, Table, Input, Badge, Select, Sheet, DropdownMenu, Avatar, Form, Tooltip). Importar desde `@/components/ui/`.
  - **MUI** — solo para dashboards admin (DataGrid, Charts). No usar en frontend público.
  - **Lucide React** — iconos. Importar desde `lucide-react`.
  - **react-hook-form + zod** — formularios con validación.
  - **@tanstack/react-query** — data fetching en client components.
  - **recharts** — gráficos para dashboards.
  - **date-fns** — formato de fechas (locale `es`).
- **Badges estado:** rounded-full px-2 py-0.5 text-xs font-medium
  - Pendiente: bg-yellow-100 text-yellow-700
  - Confirmado/En tránsito: bg-blue-100 text-blue-700
  - Entregado: bg-green-100 text-green-700
  - Cancelado: bg-red-100 text-red-700
- **Espaciado:** max-w-7xl mx-auto px-4 para contenedores principales
- **Grid productos:** grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6
- **Sombra hover en cards:** hover:shadow-md transition

## Formato de exportación
- Exportar a React + Tailwind CSS
- Usar "use client" cuando tenga interactividad (useState, useEffect, onClick)
-usar Server Components cuando sea posible (async components que fetchen datos directo)
- Componente funcional, sin importar React (asumir JSX runtime automático)
- Los datos vienen de API fetch a /api/* — mostrar estructura de datos con ejemplos reales de productos deportivos argentinos (precios en ARS, nombres en español)

## Comportamiento responsive
- Mobile first
- Nav: hamburger menu en mobile, horizontal en desktop
- Product grid: 1 col mobile, 2 tablet, 3-4 desktop
- Tablas: scroll horizontal en mobile

## Navegación global (Header)
- Logo "NexoSport" link a /
- Links: Productos, Carrito, Mis Pedidos
- Dropdown de usuario cuando está logueado
- Botón Ingresar / Registrarse cuando no
- Header sticky con bg-white border-b

## Footer
- NexoSport — Proyecto EGI — ITU Mendoza 2026
- Nombres del equipo
- Links a términos y contacto (placeholder)
```

---

## Cómo usarlo

1. Abrí Google Stitch
2. Pegá el **PROMPT BASE** primero para establecer el design system
3. Agregá el prompt específico de la pantalla que querés diseñar (ej: "Diseñá la página de catálogo de productos...")
4. Iterá hasta que te guste el resultado
5. Exportá a React + Tailwind
6. Reemplazá los datos mock por los fetch reales a `/api/*`

## Prompts específicos para cada pantalla

### 1. Landing Page
```
Diseñá la landing page de NexoSport. Hero section con gradiente azul (from-blue-600 to-blue-800), título "NexoSport", subtítulo "Todo para tu deporte favorito", botón "Ver catálogo". Sección de "Productos Destacados" con grid de 4 cards de producto (nombre, precio ARS, badge de categoría). Footer con info del equipo.
```

### 2. Catálogo de Productos
```
Diseñá la página de catálogo de productos. Título "Productos". Filtros por categoría como pills/tabs horizontales (Todas | Running | Fútbol | Natación | Ciclismo). Grid de productos: cada card tiene imagen (aspect-square, bg-gray-100 placeholder si no hay), nombre, precio en ARS, badge de categoría. Input de búsqueda por nombre arriba a la derecha. Responsive: 1 col mobile, 4 col desktop.
```

### 3. Detalle de Producto
```
Diseñá la página de detalle de producto. Layout 2 columnas: izquierda imagen grande (aspect-square con zoom hover), derecha info. Migas de pan (Productos > Categoría > Nombre). Precio grande en azul. Descripción. Badge de stock disponible. Botón "Agregar al carrito" azul grande. Info del proveedor abajo. Mobile: stack vertical.
```

### 4. Login
```
Diseñá pantalla de inicio de sesión. Centrada vertical y horizontalmente. Card blanca con sombra. Título "Iniciar Sesión". Inputs: email, contraseña. Botón "Ingresar" azul full width. Link "¿No tenés cuenta? Registrate" abajo. Validación: mostrar errores en alerta roja arriba del form.
```

### 5. Registro
```
Diseñá pantalla de registro. Mismo layout que login. Título "Crear Cuenta". Campos: Nombre, Apellido (grid 2 cols), Email, Contraseña (min 6 chars), Teléfono (opcional), Dirección (opcional). Botón "Crear Cuenta". Link "¿Ya tenés cuenta? Iniciá sesión". Mostrar errores de validación en rojo.
```

### 6. Carrito
```
Diseñá la página del carrito de compras. Título "Mi Carrito". Lista de items: cada uno con imagen chica, nombre, cantidad (selector +/-), precio unitario, subtotal, botón eliminar. Resumen al costado/lateral: subtotal, envío (calcular), total. Botón "Ir a pagar" azul. Si está vacío: mensaje "Tu carrito está vacío" + link a productos. Mobile: stack, resumen abajo.
```

### 7. Checkout
```
Diseñá la página de checkout previa al pago. Resumen del pedido (productos, cantidades, total). Botón grande "Pagar con Mercado Pago" con logo de MP. Texto aclaratorio: "Serás redirigido a Mercado Pago para completar el pago de forma segura". Loading state mientras redirige. Diseño limpio, minimalista.
```

### 8. Historial de Pedidos
```
Diseñá la página "Mis Pedidos". Título. Lista de pedidos: cada uno es una card con número de pedido, fecha (formato ARS), total, badge de estado (pendiente/confirmado/en tránsito/entregado/cancelado). Clickear lleva al detalle. Si no hay pedidos: mensaje "No tenés pedidos todavía" + link a productos.
```

### 9. Detalle de Pedido
```
Diseñá la página de detalle de pedido. Número de pedido grande. Fecha. Badge de estado fecha. Dos secciones: (1) "Productos" — tabla resumen con nombre, cantidad, precio unitario, subtotal, total; (2) "Seguimiento" — timeline vertical con puntos, fechas, ubicaciones, empresa de transporte si aplica. Mobile: timeline se mantiene vertical.
```

### 10. Venta Presencial (Vendedor)
```
Diseñá la página "Registrar Venta Presencial" para vendedores. Formulario: ID Cliente (input numérico), ID Producto (input numérico), Cantidad (selector numérico). Botón "Registrar Venta". Mensaje de éxito/error debajo del form. Diseño simple y funcional, optimizado para uso rápido en sucursal.
```

### 11. Consulta de Stock (Vendedor)
```
Diseñá la página "Stock en Tiempo Real" para vendedores. Tabla con columnas: Producto, Categoría, Stock Actual, Stock Mínimo, Estado (OK verde / "Stock bajo" rojo). Input de búsqueda para filtrar productos. Scroll horizontal en mobile. Badges de alerta visual para productos debajo del mínimo.
```

### 12. Admin — Gestión de Productos
```
Diseñá el panel de administración de productos. Título "Productos" con botón "+ Nuevo Producto" a la derecha. Tabla con columnas: ID, Nombre, Precio (ARS), Stock, Categoría, Estado (activo/inactivo con badge). Acciones: Editar (azul), Eliminar (rojo). Modal o drawer para el formulario de crear/editar producto con campos: nombre, descripción, precio, stock, categoría, proveedor, estado, imagen URL.
```

### 13. Admin — Inventario
```
Diseñá el panel de inventario. Título "Inventario". Tabla: Producto, Stock Actual, Stock Mínimo, Alerta (badge "Reponer" rojo si stock <= mínimo, "OK" verde si está bien). Botón "Registrar Ingreso" que abre modal con campos: producto selector, cantidad, observación. Sección de "Alertas de Reposición" destacada arriba con cards rojas para productos críticos.
```

### 14. Admin — Gestión de Pedidos
```
Diseñá el panel de gestión de pedidos. Título "Pedidos". Tabla: #, Cliente, Fecha, Total (ARS), Estado (badge), Acción. Filtros arriba por estado (pills: Todos | Pendiente | Confirmado | En tránsito | Entregado). Botón "Despachar" en pedidos pendientes que invoca el despacho logístico. Modal de confirmación antes de despachar. Click en fila abre detalle del pedido.
```

---

## Notas importantes

- **Orden recomendado para diseñar:** Catálogo → Landing → Carrito → Checkout → Login/Registro → Pedidos → Admin → Vendedor
- **Siempre incluir estados:** loading, empty, error, success para cada pantalla
- **Datos de ejemplo reales:** usar productos como "Zapatillas Nike Running", "Pelota Molten F5", "Remera Adidas Dri-Fit" con precios en ARS ($15000, $8500, $12000)
- **Después de exportar de Stitch**, integrar los componentes en `src/components/ui/` y conectar los fetch a las API routes reales
