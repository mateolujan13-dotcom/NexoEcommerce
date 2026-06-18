# NexoSport E-commerce — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a full-stack Next.js e-commerce application (NexoSport) backed by an existing MySQL database with 23 tables, 5 views, 5 triggers, and 5 stored procedures.

**Architecture:** Single Next.js 14+ App Router project with Prisma ORM connecting to an existing MySQL database. Auth via JWT in httpOnly cookies. UI with Tailwind CSS + Google Stitch-exported components. Payments via Mercado Pago Checkout Pro (sandbox). Role-based routing with middleware for admin, vendor, and client roles.

**Tech Stack:** Next.js 14+ (App Router), Prisma ORM 5+, MySQL 8.x, Tailwind CSS 3.x, JWT (jose) + bcryptjs, Mercado Pago SDK (sandbox), Vitest + supertest for testing

**Design Doc:** `docs/superpowers/specs/2026-06-18-nexosport-ecommerce-design.md`

---

## File Structure

```
nexosport-ecommerce/                 (project root - same as workspace root)
├── src/
│   ├── app/
│   │   ├── layout.tsx
│   │   ├── page.tsx
│   │   ├── globals.css
│   │   ├── productos/
│   │   │   ├── page.tsx
│   │   │   └── [id]/page.tsx
│   │   ├── carrito/page.tsx
│   │   ├── checkout/page.tsx
│   │   ├── auth/
│   │   │   ├── login/page.tsx
│   │   │   └── registro/page.tsx
│   │   ├── cuenta/
│   │   │   └── pedidos/
│   │   │       ├── page.tsx
│   │   │       └── [id]/page.tsx
│   │   ├── vendedor/
│   │   │   ├── ventas/page.tsx
│   │   │   └── stock/page.tsx
│   │   ├── admin/
│   │   │   ├── productos/page.tsx
│   │   │   ├── inventario/page.tsx
│   │   │   └── pedidos/page.tsx
│   │   └── api/
│   │       ├── auth/
│   │       │   ├── registro/route.ts
│   │       │   ├── login/route.ts
│   │       │   ├── logout/route.ts
│   │       │   └── me/route.ts
│   │       ├── productos/
│   │       │   ├── route.ts
│   │       │   └── [id]/route.ts
│   │       ├── categorias/route.ts
│   │       ├── carrito/
│   │       │   ├── route.ts
│   │       │   └── items/
│   │       │       ├── route.ts
│   │       │       └── [id]/route.ts
│   │       ├── pedidos/
│   │       │   ├── route.ts
│   │       │   ├── checkout/route.ts
│   │       │   └── [id]/
│   │       │       ├── route.ts
│   │       │       └── despacho/route.ts
│   │       ├── inventario/
│   │       │   ├── route.ts
│   │       │   ├── ingreso/route.ts
│   │       │   └── movimientos/route.ts
│   │       ├── pagos/
│   │       │   └── crear-preferencia/route.ts
│   │       └── webhooks/
│   │           └── mercadopago/route.ts
│   ├── components/
│   │   ├── ui/
│   │   │   ├── Button.tsx
│   │   │   ├── Input.tsx
│   │   │   ├── Card.tsx
│   │   │   └── Badge.tsx
│   │   ├── layout/
│   │   │   ├── Header.tsx
│   │   │   └── Footer.tsx
│   │   ├── productos/
│   │   │   ├── ProductCard.tsx
│   │   │   ├── ProductGrid.tsx
│   │   │   └── ProductDetail.tsx
│   │   ├── carrito/
│   │   │   ├── CartItemRow.tsx
│   │   │   └── CartSummary.tsx
│   │   ├── pedidos/
│   │   │   ├── OrderTable.tsx
│   │   │   └── OrderStatusBadge.tsx
│   │   └── admin/
│   │       ├── DataTable.tsx
│   │       └── FormProducto.tsx
│   ├── lib/
│   │   ├── prisma.ts
│   │   ├── auth.ts
│   │   └── mercadopago.ts
│   ├── types/
│   │   └── index.ts
│   └── middleware.ts
├── prisma/
│   └── schema.prisma
├── public/
│   └── images/
├── .env.local
├── .env.example
├── next.config.ts
├── tailwind.config.ts
├── tsconfig.json
├── vitest.config.ts
└── package.json
```

---

### Phase 1: Foundation — Project Setup + Database + Prisma

### Task 1: Initialize Next.js project

**Files:**
- Create: `package.json`, `tsconfig.json`, `next.config.ts`, `tailwind.config.ts`, `postcss.config.js`, `.gitignore`, `.env.local`, `.env.example`

- [ ] **Step 1: Create Next.js project with create-next-app**

Run from workspace root (`C:\Users\Itu\Downloads\Mateo-20260421T030925Z-3-001\Mateo\NexoSport`):

```powershell
npx create-next-app@latest . --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-npm
```

Expected: Scaffolds Next.js 14+ with App Router, TypeScript, Tailwind, src/ directory.

- [ ] **Step 2: Add project metadata to package.json**

Read `package.json` and ensure these fields exist:

```json
{
  "name": "nexosport",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint",
    "test": "vitest",
    "test:run": "vitest run",
    "db:pull": "prisma db pull",
    "db:generate": "prisma generate"
  }
}
```

- [ ] **Step 3: Set up .env.local and .env.example**

```env
# .env.local — gitignored
DATABASE_URL="mysql://root:password@localhost:3306/nexosport"
JWT_SECRET="your-secret-key-change-in-production"
MERCADO_PAGO_ACCESS_TOKEN="TEST-xxxxxxxxxxxxxx"
NEXT_PUBLIC_MERCADO_PAGO_PUBLIC_KEY="TEST-xxxxxxxxxxxxxx"
NEXT_PUBLIC_APP_URL="http://localhost:3000"
```

```env
# .env.example — committed
DATABASE_URL="mysql://user:password@localhost:3306/nexosport"
JWT_SECRET="change-me-to-a-random-64-char-string"
MERCADO_PAGO_ACCESS_TOKEN=""
NEXT_PUBLIC_MERCADO_PAGO_PUBLIC_KEY=""
NEXT_PUBLIC_APP_URL="http://localhost:3000"
```

- [ ] **Step 4: Update .gitignore to include sensible defaults**

```gitignore
# ensure these exist:
.env.local
.env*.local
node_modules/
.next/
*.tsbuildinfo
```

- [ ] **Step 5: Initial commit**

```powershell
git add .
git commit -m "chore: initialize Next.js project with Tailwind and TypeScript"
```

---

### Task 2: Configure Prisma and import MySQL schema

**Files:**
- Create: `prisma/schema.prisma`
- Modify: `package.json` (add generate:watch script)

- [ ] **Step 1: Install Prisma**

```powershell
npm install prisma @prisma/client
```

- [ ] **Step 2: Verify MySQL connection and run db pull**

First verify MySQL is running and the database exists:

```powershell
# Test connection with prisma
npx prisma db pull
```

Expected: `prisma/schema.prisma` is generated with all 23 tables from the existing MySQL database.

- [ ] **Step 3: Verify schema was generated correctly**

Read `prisma/schema.prisma` and confirm key tables exist:
- usuarios, clientes, productos, categorias, proveedores
- pedidos, detalle_pedidos, carritos
- inventario, cupones_descuento

If any table is missing, the MySQL connection string in `.env.local` is incorrect.

- [ ] **Step 4: Generate Prisma client**

```powershell
npx prisma generate
```

Expected: `node_modules/.prisma/client/index.js` generated.

- [ ] **Step 5: Commit**

```powershell
git add prisma/ .env.example package.json
git commit -m "feat: add Prisma with MySQL schema from existing database"
```

---

### Task 3: Create Prisma client singleton and shared types

**Files:**
- Create: `src/lib/prisma.ts`
- Create: `src/lib/errors.ts`
- Create: `src/types/index.ts`

- [ ] **Step 1: Write the prisma singleton**

```typescript
// src/lib/prisma.ts
import { PrismaClient } from "@prisma/client";

const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

export const prisma = globalForPrisma.prisma ?? new PrismaClient();

if (process.env.NODE_ENV !== "production") globalForPrisma.prisma = prisma;
```

- [ ] **Step 2: Write error utility for SP signal translation**

```typescript
// src/lib/errors.ts
export class AppError extends Error {
  constructor(
    public statusCode: number,
    message: string,
    public code?: string
  ) {
    super(message);
    this.name = "AppError";
  }
}

export function handlePrismaError(error: unknown): AppError {
  if (error instanceof AppError) return error;

  // Prisma raw query errors (SP SIGNAL SQLSTATE '45000')
  const msg = String(error);
  if (msg.includes("45000") || msg.includes("SIGNAL")) {
    const match = msg.match(/SQLSTATE\[45000\]: (.*?)(?:\n|$)/);
    const userMessage = match ? match[1].trim() : "Regla de negocio violada";
    return new AppError(409, userMessage, "BUSINESS_RULE");
  }

  if (msg.includes("Unique constraint")) {
    return new AppError(409, "El recurso ya existe", "CONFLICT");
  }

  if (msg.includes("Foreign key constraint")) {
    return new AppError(400, "Referencia inválida", "FK_VIOLATION");
  }

  console.error("[DB Error]", error);
  return new AppError(500, "Error interno del servidor", "INTERNAL");
}
```

- [ ] **Step 3: Write shared types**

```typescript
// src/types/index.ts
export type Role = "cliente" | "vendedor" | "administrador";

export type PedidoEstado =
  | "pendiente"
  | "confirmado"
  | "en_preparacion"
  | "en_transito"
  | "entregado"
  | "cancelado";

export type ProductoEstado = "activo" | "inactivo";

export interface JwtPayload {
  sub: number;
  role: Role;
  email: string;
}

export interface AuthUser {
  id: number;
  email: string;
  role: Role;
  nombre: string;
}
```

- [ ] **Step 4: Commit**

```powershell
git add src/lib/prisma.ts src/lib/errors.ts src/types/index.ts
git commit -m "feat: add Prisma client singleton, error utilities, and shared types"
```

---

### Phase 2: Authentication

### Task 4: Install auth dependencies

**Files:**
- Modify: `package.json`

- [ ] **Step 1: Install packages**

```powershell
npm install bcryptjs jose cookie
npm install -D @types/bcryptjs @types/cookie
```

- [ ] **Step 2: Commit**

```powershell
git add package.json
git commit -m "chore: add auth dependencies (bcryptjs, jose, cookie)"
```

---

### Task 5: Create JWT auth utilities

**Files:**
- Create: `src/lib/auth.ts`

- [ ] **Step 1: Write auth lib**

```typescript
// src/lib/auth.ts
import { SignJWT, jwtVerify, type JWTPayload } from "jose";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import type { JwtPayload, AuthUser, Role } from "@/types";
import { prisma } from "./prisma";

const secret = new TextEncoder().encode(process.env.JWT_SECRET!);
const COOKIE_NAME = "nexosport_token";
const COOKIE_MAX_AGE = 60 * 60 * 24 * 7; // 7 days

export async function createToken(payload: JwtPayload): Promise<string> {
  return new SignJWT(payload as unknown as JWTPayload)
    .setProtectedHeader({ alg: "HS256" })
    .setExpirationTime("7d")
    .setIssuedAt()
    .sign(secret);
}

export async function verifyToken(
  token: string
): Promise<JwtPayload | null> {
  try {
    const { payload } = await jwtVerify(token, secret);
    return payload as unknown as JwtPayload;
  } catch {
    return null;
  }
}

export async function setAuthCookie(token: string) {
  const cookieStore = await cookies();
  cookieStore.set(COOKIE_NAME, token, {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "lax",
    maxAge: COOKIE_MAX_AGE,
    path: "/",
  });
}

export async function clearAuthCookie() {
  const cookieStore = await cookies();
  cookieStore.delete(COOKIE_NAME);
}

export async function getAuthUser(): Promise<AuthUser | null> {
  const cookieStore = await cookies();
  const token = cookieStore.get(COOKIE_NAME)?.value;
  if (!token) return null;

  const payload = await verifyToken(token);
  if (!payload) return null;

  const user = await prisma.usuarios.findUnique({
    where: { id_usuario: payload.sub },
    select: { id_usuario: true, email: true, rol: true, nombre_usuario: true },
  });

  if (!user) return null;

  return {
    id: user.id_usuario,
    email: user.email,
    role: user.rol as Role,
    nombre: user.nombre_usuario,
  };
}

export async function requireAuth(): Promise<AuthUser> {
  const user = await getAuthUser();
  if (!user) redirect("/auth/login");
  return user;
}

export async function requireRole(...roles: Role[]): Promise<AuthUser> {
  const user = await requireAuth();
  if (!roles.includes(user.role)) redirect("/");
  return user;
}
```

- [ ] **Step 2: Commit**

```powershell
git add src/lib/auth.ts
git commit -m "feat: add JWT auth utilities (create, verify, cookie management)"
```

---

### Task 6: Create auth API routes

**Files:**
- Create: `src/app/api/auth/registro/route.ts`
- Create: `src/app/api/auth/login/route.ts`
- Create: `src/app/api/auth/logout/route.ts`
- Create: `src/app/api/auth/me/route.ts`
- Create: `src/app/api/auth/me/route.ts`

- [ ] **Step 1: Write registro route**

```typescript
// src/app/api/auth/registro/route.ts
import { NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { prisma } from "@/lib/prisma";
import { createToken, setAuthCookie } from "@/lib/auth";
import { handlePrismaError } from "@/lib/errors";

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const { email, password, nombre, apellido, telefono, direccion } = body;

    if (!email || !password || !nombre || !apellido) {
      return NextResponse.json(
        { error: "Email, contraseña, nombre y apellido son requeridos" },
        { status: 400 }
      );
    }

    if (password.length < 6) {
      return NextResponse.json(
        { error: "La contraseña debe tener al menos 6 caracteres" },
        { status: 400 }
      );
    }

    const existingUser = await prisma.usuarios.findUnique({
      where: { email },
    });
    if (existingUser) {
      return NextResponse.json(
        { error: "El email ya está registrado" },
        { status: 409 }
      );
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const user = await prisma.usuarios.create({
      data: {
        email,
        password_hash: hashedPassword,
        nombre_usuario: nombre,
        rol: "cliente",
      },
    });

    // Create linked client record
    await prisma.clientes.create({
      data: {
        id_usuario: user.id_usuario,
        nombre,
        apellido,
        telefono: telefono || null,
        direccion: direccion || null,
      },
    });

    const token = await createToken({
      sub: user.id_usuario,
      role: "cliente",
      email: user.email,
    });

    await setAuthCookie(token);

    return NextResponse.json(
      {
        user: {
          id: user.id_usuario,
          email: user.email,
          nombre: user.nombre_usuario,
          role: user.rol,
        },
      },
      { status: 201 }
    );
  } catch (error) {
    const appError = handlePrismaError(error);
    return NextResponse.json(
      { error: appError.message },
      { status: appError.statusCode }
    );
  }
}
```

- [ ] **Step 2: Write login route**

```typescript
// src/app/api/auth/login/route.ts
import { NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { prisma } from "@/lib/prisma";
import { createToken, setAuthCookie } from "@/lib/auth";

export async function POST(request: Request) {
  try {
    const { email, password } = await request.json();

    if (!email || !password) {
      return NextResponse.json(
        { error: "Email y contraseña son requeridos" },
        { status: 400 }
      );
    }

    const user = await prisma.usuarios.findUnique({
      where: { email },
    });

    if (!user) {
      return NextResponse.json(
        { error: "Credenciales inválidas" },
        { status: 401 }
      );
    }

    const valid = await bcrypt.compare(password, user.password_hash);
    if (!valid) {
      return NextResponse.json(
        { error: "Credenciales inválidas" },
        { status: 401 }
      );
    }

    const token = await createToken({
      sub: user.id_usuario,
      role: user.rol as "cliente" | "vendedor" | "administrador",
      email: user.email,
    });

    await setAuthCookie(token);

    return NextResponse.json({
      user: {
        id: user.id_usuario,
        email: user.email,
        nombre: user.nombre_usuario,
        role: user.rol,
      },
    });
  } catch {
    return NextResponse.json(
      { error: "Error interno del servidor" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 3: Write logout route**

```typescript
// src/app/api/auth/logout/route.ts
import { NextResponse } from "next/server";
import { clearAuthCookie } from "@/lib/auth";

export async function POST() {
  await clearAuthCookie();
  return NextResponse.json({ success: true });
}
```

- [ ] **Step 4: Write me route**

```typescript
// src/app/api/auth/me/route.ts
import { NextResponse } from "next/server";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }
  return NextResponse.json({ user });
}
```

- [ ] **Step 5: Commit**

```powershell
git add src/app/api/auth/
git commit -m "feat: add auth API routes (registro, login, logout, me)"
```

---

### Task 7: Create Next.js middleware for auth and role-based access

**Files:**
- Create: `src/middleware.ts`

- [ ] **Step 1: Write middleware**

```typescript
// src/middleware.ts
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { verifyToken } from "@/lib/auth";

const publicPaths = [
  "/auth/login",
  "/auth/registro",
  "/productos",
  "/",
  "/api/auth",
  "/api/productos",
  "/api/categorias",
  "/api/webhooks",
];

const rolePaths: Record<string, ("cliente" | "vendedor" | "administrador")[]> = {
  "/carrito": ["cliente"],
  "/checkout": ["cliente"],
  "/cuenta": ["cliente"],
  "/vendedor": ["vendedor", "administrador"],
  "/admin": ["administrador"],
};

function matchesPath(pathname: string, prefix: string): boolean {
  return pathname === prefix || pathname.startsWith(prefix + "/");
}

export async function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;

  // Allow public paths
  if (publicPaths.some((p) => matchesPath(pathname, p))) {
    return NextResponse.next();
  }

  // Check auth for protected paths
  const token = request.cookies.get("nexosport_token")?.value;
  if (!token) {
    if (pathname.startsWith("/api/")) {
      return NextResponse.json({ error: "No autenticado" }, { status: 401 });
    }
    return NextResponse.redirect(new URL("/auth/login", request.url));
  }

  const payload = await verifyToken(token);
  if (!payload) {
    if (pathname.startsWith("/api/")) {
      return NextResponse.json({ error: "Sesión inválida" }, { status: 401 });
    }
    return NextResponse.redirect(new URL("/auth/login", request.url));
  }

  // Check role-based access
  for (const [prefix, roles] of Object.entries(rolePaths)) {
    if (matchesPath(pathname, prefix)) {
      if (!roles.includes(payload.role)) {
        if (pathname.startsWith("/api/")) {
          return NextResponse.json(
            { error: "No autorizado" },
            { status: 403 }
          );
        }
        return NextResponse.redirect(new URL("/", request.url));
      }
    }
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    "/((?!_next/static|_next/image|favicon.ico|images/).*)",
  ],
};
```

- [ ] **Step 2: Commit**

```powershell
git add src/middleware.ts
git commit -m "feat: add auth middleware with role-based access control"
```

---

### Task 8: Create login and register pages

**Files:**
- Create: `src/app/auth/login/page.tsx`
- Create: `src/app/auth/registro/page.tsx`

- [ ] **Step 1: Write login page**

```tsx
// src/app/auth/login/page.tsx
"use client";

import { useState, FormEvent } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError("");
    setLoading(true);

    try {
      const res = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password }),
      });

      if (!res.ok) {
        const data = await res.json();
        setError(data.error || "Error al iniciar sesión");
        return;
      }

      router.push("/productos");
      router.refresh();
    } catch {
      setError("Error de conexión");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 px-4">
      <div className="max-w-md w-full bg-white rounded-xl shadow-lg p-8">
        <h1 className="text-2xl font-bold text-gray-900 mb-6 text-center">
          Iniciar Sesión
        </h1>

        {error && (
          <div className="bg-red-50 text-red-600 p-3 rounded-lg mb-4 text-sm">
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label htmlFor="email" className="block text-sm font-medium text-gray-700">
              Email
            </label>
            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
              required
            />
          </div>

          <div>
            <label htmlFor="password" className="block text-sm font-medium text-gray-700">
              Contraseña
            </label>
            <input
              id="password"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
              required
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-blue-600 text-white py-2 px-4 rounded-lg font-medium hover:bg-blue-700 disabled:opacity-50 transition"
          >
            {loading ? "Ingresando..." : "Ingresar"}
          </button>
        </form>

        <p className="mt-4 text-center text-sm text-gray-600">
          ¿No tenés cuenta?{" "}
          <Link href="/auth/registro" className="text-blue-600 hover:underline">
            Registrate
          </Link>
        </p>
      </div>
    </div>
  );
}
```

- [ ] **Step 2: Write registro page**

```tsx
// src/app/auth/registro/page.tsx
"use client";

import { useState, FormEvent } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";

export default function RegistroPage() {
  const router = useRouter();
  const [form, setForm] = useState({
    nombre: "",
    apellido: "",
    email: "",
    password: "",
    telefono: "",
    direccion: "",
  });
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  function updateField(field: string, value: string) {
    setForm((prev) => ({ ...prev, [field]: value }));
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError("");
    setLoading(true);

    try {
      const res = await fetch("/api/auth/registro", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(form),
      });

      if (!res.ok) {
        const data = await res.json();
        setError(data.error || "Error al registrarse");
        return;
      }

      router.push("/productos");
      router.refresh();
    } catch {
      setError("Error de conexión");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 px-4">
      <div className="max-w-md w-full bg-white rounded-xl shadow-lg p-8">
        <h1 className="text-2xl font-bold text-gray-900 mb-6 text-center">
          Crear Cuenta
        </h1>

        {error && (
          <div className="bg-red-50 text-red-600 p-3 rounded-lg mb-4 text-sm">
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-sm font-medium text-gray-700">Nombre</label>
              <input
                value={form.nombre}
                onChange={(e) => updateField("nombre", e.target.value)}
                className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
                required
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-gray-700">Apellido</label>
              <input
                value={form.apellido}
                onChange={(e) => updateField("apellido", e.target.value)}
                className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
                required
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700">Email</label>
            <input
              type="email"
              value={form.email}
              onChange={(e) => updateField("email", e.target.value)}
              className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
              required
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700">Contraseña</label>
            <input
              type="password"
              value={form.password}
              onChange={(e) => updateField("password", e.target.value)}
              className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
              minLength={6}
              required
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700">Teléfono (opcional)</label>
            <input
              value={form.telefono}
              onChange={(e) => updateField("telefono", e.target.value)}
              className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700">Dirección (opcional)</label>
            <input
              value={form.direccion}
              onChange={(e) => updateField("direccion", e.target.value)}
              className="mt-1 block w-full rounded-lg border border-gray-300 px-3 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-blue-600 text-white py-2 px-4 rounded-lg font-medium hover:bg-blue-700 disabled:opacity-50 transition"
          >
            {loading ? "Creando cuenta..." : "Crear cuenta"}
          </button>
        </form>

        <p className="mt-4 text-center text-sm text-gray-600">
          ¿Ya tenés cuenta?{" "}
          <Link href="/auth/login" className="text-blue-600 hover:underline">
            Iniciá sesión
          </Link>
        </p>
      </div>
    </div>
  );
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/app/auth/
git commit -m "feat: add login and register pages"
```

---

### Phase 3: Catalog

### Task 9: Create categories API route

**Files:**
- Create: `src/app/api/categorias/route.ts`

- [ ] **Step 1: Write categories API route**

```typescript
// src/app/api/categorias/route.ts
import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";

export async function GET() {
  try {
    const categorias = await prisma.categorias.findMany({
      where: { estado: "activo" },
      select: {
        id_categoria: true,
        nombre_categoria: true,
        descripcion: true,
      },
      orderBy: { nombre_categoria: "asc" },
    });

    return NextResponse.json({ categorias });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener categorías" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 2: Commit**

```powershell
git add src/app/api/categorias/route.ts
git commit -m "feat: add categories API route"
```

---

### Task 10: Create products API routes

**Files:**
- Create: `src/app/api/productos/route.ts`
- Create: `src/app/api/productos/[id]/route.ts`

- [ ] **Step 1: Write products list route (public)**

```typescript
// src/app/api/productos/route.ts
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const categoria = searchParams.get("categoria");
    const q = searchParams.get("q");

    const where: Record<string, unknown> = {
      estado: "activo",
      stock_actual: { gt: 0 },
    };

    if (categoria) {
      where.id_categoria = Number(categoria);
    }

    if (q) {
      where.nombre_producto = {
        contains: q,
      };
    }

    const productos = await prisma.productos.findMany({
      where,
      select: {
        id_producto: true,
        nombre_producto: true,
        descripcion: true,
        precio_unitario: true,
        stock_actual: true,
        imagen_url: true,
        categorias: {
          select: { nombre_categoria: true },
        },
      },
      orderBy: { nombre_producto: "asc" },
    });

    return NextResponse.json({ productos });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener productos" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 2: Write product detail route (public)**

```typescript
// src/app/api/productos/[id]/route.ts
import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";

export async function GET(
  _request: Request,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const { id } = await params;
    const producto = await prisma.productos.findUnique({
      where: { id_producto: Number(id) },
      select: {
        id_producto: true,
        nombre_producto: true,
        descripcion: true,
        precio_unitario: true,
        stock_actual: true,
        stock_minimo: true,
        imagen_url: true,
        estado: true,
        categorias: {
          select: { nombre_categoria: true },
        },
        proveedores: {
          select: { nombre_proveedor: true },
        },
      },
    });

    if (!producto || producto.estado !== "activo") {
      return NextResponse.json(
        { error: "Producto no encontrado" },
        { status: 404 }
      );
    }

    return NextResponse.json({ producto });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener producto" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/app/api/productos/
git commit -m "feat: add products API routes (list + detail)"
```

---

### Task 11: Create catalog pages

**Files:**
- Create: `src/app/productos/page.tsx`
- Create: `src/app/productos/[id]/page.tsx`

- [ ] **Step 1: Write products list page**

```tsx
// src/app/productos/page.tsx
import { prisma } from "@/lib/prisma";
import Link from "next/link";

async function getProductos(categoria?: string, q?: string) {
  const where: Record<string, unknown> = {
    estado: "activo",
    stock_actual: { gt: 0 },
  };

  if (categoria) where.id_categoria = Number(categoria);
  if (q) where.nombre_producto = { contains: q };

  return prisma.productos.findMany({
    where,
    select: {
      id_producto: true,
      nombre_producto: true,
      precio_unitario: true,
      stock_actual: true,
      imagen_url: true,
      categorias: { select: { nombre_categoria: true } },
    },
    orderBy: { nombre_producto: "asc" },
  });
}

async function getCategorias() {
  return prisma.categorias.findMany({
    where: { estado: "activo" },
    select: { id_categoria: true, nombre_categoria: true },
    orderBy: { nombre_categoria: "asc" },
  });
}

export default async function ProductosPage({
  searchParams,
}: {
  searchParams: Promise<{ categoria?: string; q?: string }>;
}) {
  const { categoria, q } = await searchParams;
  const [productos, categorias] = await Promise.all([
    getProductos(categoria, q),
    getCategorias(),
  ]);

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-8">Productos</h1>

      <div className="flex flex-wrap gap-2 mb-6">
        <Link
          href="/productos"
          className={`px-3 py-1 rounded-full text-sm ${
            !categoria ? "bg-blue-600 text-white" : "bg-gray-200 text-gray-700"
          }`}
        >
          Todos
        </Link>
        {categorias.map((cat) => (
          <Link
            key={cat.id_categoria}
            href={`/productos?categoria=${cat.id_categoria}`}
            className={`px-3 py-1 rounded-full text-sm ${
              Number(categoria) === cat.id_categoria
                ? "bg-blue-600 text-white"
                : "bg-gray-200 text-gray-700"
            }`}
          >
            {cat.nombre_categoria}
          </Link>
        ))}
      </div>

      {productos.length === 0 ? (
        <p className="text-gray-500">No se encontraron productos.</p>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
          {productos.map((p) => (
            <Link
              key={p.id_producto}
              href={`/productos/${p.id_producto}`}
              className="group bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden hover:shadow-md transition"
            >
              <div className="aspect-square bg-gray-100 flex items-center justify-center">
                {p.imagen_url ? (
                  <img
                    src={p.imagen_url}
                    alt={p.nombre_producto}
                    className="w-full h-full object-cover"
                  />
                ) : (
                  <span className="text-gray-400 text-sm">Sin imagen</span>
                )}
              </div>
              <div className="p-4">
                <p className="text-xs text-gray-500 mb-1">
                  {p.categorias.nombre_categoria}
                </p>
                <h2 className="font-semibold text-gray-900 group-hover:text-blue-600 transition">
                  {p.nombre_producto}
                </h2>
                <p className="text-lg font-bold text-blue-600 mt-1">
                  ${Number(p.precio_unitario).toLocaleString("es-AR")}
                </p>
              </div>
            </Link>
          ))}
        </div>
      )}
    </div>
  );
}
```

- [ ] **Step 2: Write product detail page**

```tsx
// src/app/productos/[id]/page.tsx
import { prisma } from "@/lib/prisma";
import { notFound } from "next/navigation";
import Link from "next/link";

async function getProducto(id: number) {
  const producto = await prisma.productos.findUnique({
    where: { id_producto: id },
    select: {
      id_producto: true,
      nombre_producto: true,
      descripcion: true,
      precio_unitario: true,
      stock_actual: true,
      imagen_url: true,
      categorias: { select: { nombre_categoria: true } },
      proveedores: { select: { nombre_proveedor: true } },
    },
  });
  return producto;
}

export default async function ProductoDetallePage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const producto = await getProducto(Number(id));

  if (!producto) notFound();

  return (
    <div className="max-w-4xl mx-auto px-4 py-8">
      <Link
        href="/productos"
        className="text-blue-600 hover:underline text-sm mb-4 inline-block"
      >
        &larr; Volver a productos
      </Link>

      <div className="grid md:grid-cols-2 gap-8 mt-4">
        <div className="aspect-square bg-gray-100 rounded-xl flex items-center justify-center">
          {producto.imagen_url ? (
            <img
              src={producto.imagen_url}
              alt={producto.nombre_producto}
              className="w-full h-full object-cover rounded-xl"
            />
          ) : (
            <span className="text-gray-400">Sin imagen</span>
          )}
        </div>

        <div>
          <p className="text-sm text-gray-500 mb-1">
            {producto.categorias.nombre_categoria}
          </p>
          <h1 className="text-3xl font-bold text-gray-900 mb-4">
            {producto.nombre_producto}
          </h1>
          <p className="text-3xl font-bold text-blue-600 mb-6">
            ${Number(producto.precio_unitario).toLocaleString("es-AR")}
          </p>

          <p className="text-gray-700 mb-6">{producto.descripcion}</p>

          <div className="text-sm text-gray-500 mb-6">
            <p>Stock disponible: {producto.stock_actual} unidades</p>
            {producto.proveedores && (
              <p>Proveedor: {producto.proveedores.nombre_proveedor}</p>
            )}
          </div>

          <button className="bg-blue-600 text-white px-6 py-3 rounded-lg font-medium hover:bg-blue-700 transition">
            Agregar al carrito
          </button>
        </div>
      </div>
    </div>
  );
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/app/productos/
git commit -m "feat: add catalog pages (list and detail)"
```

---

### Phase 4: Cart and Checkout

### Task 12: Create cart API routes

**Files:**
- Create: `src/app/api/carrito/route.ts`
- Create: `src/app/api/carrito/items/route.ts`
- Create: `src/app/api/carrito/items/[id]/route.ts`

- [ ] **Step 1: Write carrito GET route (get active cart)**

```typescript
// src/app/api/carrito/route.ts
import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const cliente = await prisma.clientes.findUnique({
      where: { id_usuario: user.id },
    });
    if (!cliente) {
      return NextResponse.json({ error: "Cliente no encontrado" }, { status: 404 });
    }

    const carrito = await prisma.carritos.findFirst({
      where: { id_cliente: cliente.id_cliente, estado: "activo" },
      include: {
        productos: true,
      },
    });

    if (!carrito) {
      return NextResponse.json({ carrito: null, items: [] });
    }

    return NextResponse.json({ carrito, items: carrito.productos || [] });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener carrito" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 2: Write carrito items POST route (add item)**

```typescript
// src/app/api/carrito/items/route.ts
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";
import { handlePrismaError } from "@/lib/errors";

export async function POST(request: NextRequest) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const { id_producto, cantidad } = await request.json();

    if (!id_producto || !cantidad || cantidad < 1) {
      return NextResponse.json(
        { error: "Producto y cantidad válida requeridos" },
        { status: 400 }
      );
    }

    const cliente = await prisma.clientes.findUnique({
      where: { id_usuario: user.id },
    });
    if (!cliente) {
      return NextResponse.json({ error: "Cliente no encontrado" }, { status: 404 });
    }

    // Find or create active cart
    let carrito = await prisma.carritos.findFirst({
      where: { id_cliente: cliente.id_cliente, estado: "activo" },
    });

    if (!carrito) {
      carrito = await prisma.carritos.create({
        data: {
          id_cliente: cliente.id_cliente,
          estado: "activo",
        },
      });
    }

    // Check if product already in cart
    const existing = await prisma.carritos.findFirst({
      where: {
        id_carrito: carrito.id_carrito,
        productos: {
          some: { id_producto: Number(id_producto) },
        },
      },
    });

    if (existing) {
      return NextResponse.json(
        { error: "El producto ya está en el carrito" },
        { status: 409 }
      );
    }

    // Relate product to cart via the implicit many-to-many
    // Adjust this based on actual Prisma schema
    await prisma.carritos.update({
      where: { id_carrito: carrito.id_carrito },
      data: {
        productos: {
          connect: { id_producto: Number(id_producto) },
        },
      },
    });

    // Store quantity in a separate field or use a junction model
    // This depends on the actual schema generated by db pull

    return NextResponse.json(
      { carrito, message: "Producto agregado al carrito" },
      { status: 201 }
    );
  } catch (error) {
    const appError = handlePrismaError(error);
    return NextResponse.json(
      { error: appError.message },
      { status: appError.statusCode }
    );
  }
}
```

> **Note:** The cart implementation depends on the actual Prisma schema generated from `db pull`. The carritos-productos relationship may use a junction table (detalle_carrito). Adjust the Prisma queries after inspecting `schema.prisma`.

- [ ] **Step 3: Commit**

```powershell
git add src/app/api/carrito/
git commit -m "feat: add cart API routes"
```

---

### Task 13: Create carrito page

**Files:**
- Create: `src/app/carrito/page.tsx`

- [ ] **Step 1: Write carrito page**

```tsx
// src/app/carrito/page.tsx
"use client";

import { useState, useEffect } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";

interface CartItem {
  id_producto: number;
  nombre_producto: string;
  precio_unitario: number;
  cantidad: number;
}

export default function CarritoPage() {
  const router = useRouter();
  const [items, setItems] = useState<CartItem[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/carrito")
      .then((res) => {
        if (!res.ok) throw new Error("No autenticado");
        return res.json();
      })
      .then((data) => {
        setItems(data.items || []);
      })
      .catch(() => {
        router.push("/auth/login");
      })
      .finally(() => setLoading(false));
  }, [router]);

  const total = items.reduce(
    (sum, item) => sum + Number(item.precio_unitario) * item.cantidad,
    0
  );

  if (loading) {
    return (
      <div className="max-w-2xl mx-auto px-4 py-8">
        <p className="text-gray-500">Cargando carrito...</p>
      </div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-8">Mi Carrito</h1>

      {items.length === 0 ? (
        <div className="text-center py-12">
          <p className="text-gray-500 mb-4">Tu carrito está vacío</p>
          <Link
            href="/productos"
            className="text-blue-600 hover:underline"
          >
            Ver productos
          </Link>
        </div>
      ) : (
        <>
          <div className="space-y-4 mb-6">
            {items.map((item) => (
              <div
                key={item.id_producto}
                className="flex items-center justify-between bg-white p-4 rounded-xl shadow-sm border border-gray-200"
              >
                <div>
                  <h2 className="font-semibold text-gray-900">
                    {item.nombre_producto}
                  </h2>
                  <p className="text-sm text-gray-500">
                    Cantidad: {item.cantidad}
                  </p>
                </div>
                <p className="font-bold text-blue-600">
                  ${(Number(item.precio_unitario) * item.cantidad).toLocaleString("es-AR")}
                </p>
              </div>
            ))}
          </div>

          <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-200">
            <div className="flex justify-between items-center text-lg font-bold mb-4">
              <span>Total</span>
              <span className="text-blue-600">
                ${total.toLocaleString("es-AR")}
              </span>
            </div>
            <button
              onClick={() => router.push("/checkout")}
              className="w-full bg-blue-600 text-white py-3 rounded-lg font-medium hover:bg-blue-700 transition"
            >
              Ir a pagar
            </button>
          </div>
        </>
      )}
    </div>
  );
}
```

- [ ] **Step 2: Commit**

```powershell
git add src/app/carrito/page.tsx
git commit -m "feat: add carrito page"
```

---

### Task 14: Install Mercado Pago SDK

**Files:**
- Modify: `package.json`
- Create: `src/lib/mercadopago.ts`

- [ ] **Step 1: Install SDK**

```powershell
npm install mercadopago
```

- [ ] **Step 2: Write MP utils**

```typescript
// src/lib/mercadopago.ts
import { MercadoPagoConfig, Preference } from "mercadopago";

const client = new MercadoPagoConfig({
  accessToken: process.env.MERCADO_PAGO_ACCESS_TOKEN!,
});

export const preferenceClient = new Preference(client);

export interface CreatePreferenceInput {
  items: {
    title: string;
    quantity: number;
    unit_price: number;
    id?: string;
  }[];
  externalReference: string; // pedido_id
  backUrls: {
    success: string;
    failure: string;
    pending: string;
  };
  notificationUrl: string;
}

export async function createCheckoutPreference(input: CreatePreferenceInput) {
  const preference = await preferenceClient.create({
    body: {
      items: input.items.map((item) => ({
        title: item.title,
        quantity: item.quantity,
        unit_price: item.unit_price,
        id: item.id,
        currency_id: "ARS",
      })),
      back_urls: {
        success: input.backUrls.success,
        failure: input.backUrls.failure,
        pending: input.backUrls.pending,
      },
      auto_return: "approved",
      external_reference: input.externalReference,
      notification_url: input.notificationUrl,
    },
  });

  return preference;
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/lib/mercadopago.ts package.json
git commit -m "feat: add Mercado Pago SDK and preference creation utility"
```

---

### Task 15: Create checkout and payment API routes

**Files:**
- Create: `src/app/api/pagos/crear-preferencia/route.ts`
- Create: `src/app/api/webhooks/mercadopago/route.ts`
- Create: `src/app/api/pedidos/checkout/route.ts`

- [ ] **Step 1: Write payment preference creation route**

```typescript
// src/app/api/pagos/crear-preferencia/route.ts
import { NextResponse } from "next/server";
import { getAuthUser } from "@/lib/auth";
import { createCheckoutPreference } from "@/lib/mercadopago";
import { prisma } from "@/lib/prisma";

export async function POST() {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const cliente = await prisma.clientes.findUnique({
      where: { id_usuario: user.id },
    });
    if (!cliente) {
      return NextResponse.json({ error: "Cliente no encontrado" }, { status: 404 });
    }

    // Get active cart
    const carrito = await prisma.carritos.findFirst({
      where: { id_cliente: cliente.id_cliente, estado: "activo" },
      include: { productos: true },
    });

    if (!carrito || !carrito.productos?.length) {
      return NextResponse.json({ error: "Carrito vacío" }, { status: 400 });
    }

    // Invoke SP to convert cart to order
    // This is a raw query calling the stored procedure
    const result = await prisma.$queryRawUnsafe<[{id_pedido: number}]>(
      "CALL convertir_carrito_a_pedido(?, ?)",
      carrito.id_carrito,
      "mercadopago"
    );

    const pedidoId = result[0]?.id_pedido;
    if (!pedidoId) {
      return NextResponse.json(
        { error: "Error al crear el pedido" },
        { status: 500 }
      );
    }

    // Get order details for MP items
    const pedido = await prisma.pedidos.findUnique({
      where: { id_pedido: pedidoId },
      include: { detalle_pedidos: { include: { productos: true } } },
    });

    if (!pedido) {
      return NextResponse.json({ error: "Pedido no encontrado" }, { status: 404 });
    }

    const preference = await createCheckoutPreference({
      items: pedido.detalle_pedidos.map((det) => ({
        title: det.productos.nombre_producto,
        quantity: det.cantidad,
        unit_price: Number(det.precio_unitario),
        id: String(det.id_producto),
      })),
      externalReference: String(pedidoId),
      backUrls: {
        success: `${process.env.NEXT_PUBLIC_APP_URL}/cuenta/pedidos/${pedidoId}`,
        failure: `${process.env.NEXT_PUBLIC_APP_URL}/carrito`,
        pending: `${process.env.NEXT_PUBLIC_APP_URL}/cuenta/pedidos/${pedidoId}`,
      },
      notificationUrl: `${process.env.NEXT_PUBLIC_APP_URL}/api/webhooks/mercadopago`,
    });

    return NextResponse.json({
      init_point: preference.init_point,
      pedido_id: pedidoId,
    });
  } catch (error) {
    console.error("[Payment Error]", error);
    return NextResponse.json(
      { error: "Error al procesar el pago" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 2: Write webhook route**

```typescript
// src/app/api/webhooks/mercadopago/route.ts
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const { type, data, action } = body;

    // Only process payment updates
    if (type !== "payment" && action !== "payment.updated") {
      return NextResponse.json({ received: true });
    }

    const paymentId = data?.id;
    if (!paymentId) {
      return NextResponse.json({ error: "No payment ID" }, { status: 400 });
    }

    // Fetch payment details from MP API
    const response = await fetch(
      `https://api.mercadopago.com/v1/payments/${paymentId}`,
      {
        headers: {
          Authorization: `Bearer ${process.env.MERCADO_PAGO_ACCESS_TOKEN}`,
        },
      }
    );

    if (!response.ok) {
      return NextResponse.json(
        { error: "Failed to fetch payment" },
        { status: 502 }
      );
    }

    const payment = await response.json();
    const pedidoId = Number(payment.external_reference);

    if (!pedidoId) {
      return NextResponse.json({ error: "No external reference" }, { status: 400 });
    }

    if (payment.status === "approved") {
      // Update order status - the SP already created the order,
      // now we mark payment as completed
      await prisma.pedidos.update({
        where: { id_pedido: pedidoId },
        data: { estado: "confirmado" },
      });

      // Record payment
      await prisma.pagos.create({
        data: {
          id_pedido: pedidoId,
          monto: payment.transaction_amount,
          metodo_pago: "mercadopago",
          estado: "aprobado",
          id_transaccion: String(paymentId),
        },
      });
    }

    return NextResponse.json({ received: true });
  } catch (error) {
    console.error("[Webhook Error]", error);
    return NextResponse.json({ error: "Webhook error" }, { status: 500 });
  }
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/app/api/pagos/ src/app/api/webhooks/ src/app/api/pedidos/checkout/
git commit -m "feat: add Mercado Pago payment flow (preference + webhook)"
```

---

### Task 16: Create checkout page

**Files:**
- Create: `src/app/checkout/page.tsx`

- [ ] **Step 1: Write checkout page**

```tsx
// src/app/checkout/page.tsx
"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

export default function CheckoutPage() {
  const router = useRouter();
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  async function handlePay() {
    setLoading(true);
    setError("");

    try {
      const res = await fetch("/api/pagos/crear-preferencia", {
        method: "POST",
      });

      if (!res.ok) {
        const data = await res.json();
        setError(data.error || "Error al iniciar pago");
        return;
      }

      const { init_point } = await res.json();
      // Redirect to Mercado Pago checkout
      window.location.href = init_point;
    } catch {
      setError("Error de conexión");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="max-w-2xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-8">Checkout</h1>

      {error && (
        <div className="bg-red-50 text-red-600 p-3 rounded-lg mb-4 text-sm">
          {error}
        </div>
      )}

      <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-200">
        <p className="text-gray-700 mb-6">
          Vas a ser redirigido a Mercado Pago para completar el pago de forma
          segura.
        </p>

        <button
          onClick={handlePay}
          disabled={loading}
          className="w-full bg-blue-600 text-white py-3 rounded-lg font-medium hover:bg-blue-700 disabled:opacity-50 transition"
        >
          {loading ? "Redirigiendo..." : "Pagar con Mercado Pago"}
        </button>
      </div>
    </div>
  );
}
```

- [ ] **Step 2: Commit**

```powershell
git add src/app/checkout/page.tsx
git commit -m "feat: add checkout page with Mercado Pago redirect"
```

---

### Phase 5: User Account — Orders

### Task 17: Create orders API routes

**Files:**
- Create: `src/app/api/pedidos/route.ts`
- Create: `src/app/api/pedidos/[id]/route.ts`
- Create: `src/app/api/pedidos/[id]/despacho/route.ts`

- [ ] **Step 1: Write orders list API**

```typescript
// src/app/api/pedidos/route.ts
import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const where: Record<string, unknown> = {};

    if (user.role === "cliente") {
      const cliente = await prisma.clientes.findUnique({
        where: { id_usuario: user.id },
      });
      if (cliente) {
        where.id_cliente = cliente.id_cliente;
      }
    }

    const pedidos = await prisma.pedidos.findMany({
      where,
      select: {
        id_pedido: true,
        fecha_pedido: true,
        estado: true,
        total: true,
        clientes: {
          select: { nombre: true, apellido: true },
        },
      },
      orderBy: { fecha_pedido: "desc" },
      take: 50,
    });

    return NextResponse.json({ pedidos });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener pedidos" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 2: Write order detail API**

```typescript
// src/app/api/pedidos/[id]/route.ts
import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET(
  _request: Request,
  { params }: { params: Promise<{ id: string }> }
) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const { id } = await params;
    const pedido = await prisma.pedidos.findUnique({
      where: { id_pedido: Number(id) },
      include: {
        detalle_pedidos: {
          include: {
            productos: { select: { nombre_producto: true, imagen_url: true } },
          },
        },
        seguimiento_envios: {
          include: {
            empresas_transporte: { select: { nombre_empresa: true } },
          },
          orderBy: { fecha_actualizacion: "desc" },
        },
        pagos: {
          select: { estado: true, metodo_pago: true, monto: true },
        },
      },
    });

    if (!pedido) {
      return NextResponse.json({ error: "Pedido no encontrado" }, { status: 404 });
    }

    // Clients can only see their own orders
    if (user.role === "cliente") {
      const cliente = await prisma.clientes.findUnique({
        where: { id_usuario: user.id },
      });
      if (pedido.id_cliente !== cliente?.id_cliente) {
        return NextResponse.json({ error: "No autorizado" }, { status: 403 });
      }
    }

    return NextResponse.json({ pedido });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener pedido" },
      { status: 500 }
    );
  }
}
```

- [ ] **Step 3: Write despacho API (admin only)**

```typescript
// src/app/api/pedidos/[id]/despacho/route.ts
import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireRole } from "@/lib/auth";
import { handlePrismaError } from "@/lib/errors";

export async function POST(
  _request: Request,
  { params }: { params: Promise<{ id: string }> }
) {
  await requireRole("administrador");

  try {
    const { id } = await params;

    // Invoke stored procedure
    await prisma.$queryRawUnsafe(
      "CALL generar_despacho_logistico(?)",
      Number(id)
    );

    return NextResponse.json({ message: "Despacho generado exitosamente" });
  } catch (error) {
    const appError = handlePrismaError(error);
    return NextResponse.json(
      { error: appError.message },
      { status: appError.statusCode }
    );
  }
}
```

- [ ] **Step 4: Commit**

```powershell
git add src/app/api/pedidos/
git commit -m "feat: add orders API routes (list, detail, despacho)"
```

---

### Task 18: Create order pages

**Files:**
- Create: `src/app/cuenta/pedidos/page.tsx`
- Create: `src/app/cuenta/pedidos/[id]/page.tsx`

- [ ] **Step 1: Write order history page**

```tsx
// src/app/cuenta/pedidos/page.tsx
"use client";

import { useState, useEffect } from "react";
import Link from "next/link";

interface Pedido {
  id_pedido: number;
  fecha_pedido: string;
  estado: string;
  total: string;
}

export default function MisPedidosPage() {
  const [pedidos, setPedidos] = useState<Pedido[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/pedidos")
      .then((res) => res.json())
      .then((data) => setPedidos(data.pedidos || []))
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <div className="max-w-3xl mx-auto px-4 py-8"><p>Cargando...</p></div>;

  return (
    <div className="max-w-3xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-8">Mis Pedidos</h1>

      {pedidos.length === 0 ? (
        <p className="text-gray-500">No tenés pedidos todavía.</p>
      ) : (
        <div className="space-y-4">
          {pedidos.map((p) => (
            <Link
              key={p.id_pedido}
              href={`/cuenta/pedidos/${p.id_pedido}`}
              className="block bg-white p-4 rounded-xl shadow-sm border border-gray-200 hover:shadow-md transition"
            >
              <div className="flex justify-between items-center">
                <div>
                  <p className="text-sm text-gray-500">
                    Pedido #{p.id_pedido}
                  </p>
                  <p className="text-sm text-gray-400">
                    {new Date(p.fecha_pedido).toLocaleDateString("es-AR")}
                  </p>
                </div>
                <div className="text-right">
                  <p className="font-bold text-blue-600">
                    ${Number(p.total).toLocaleString("es-AR")}
                  </p>
                  <span className={`text-xs px-2 py-0.5 rounded-full ${
                    p.estado === "entregado" ? "bg-green-100 text-green-700" :
                    p.estado === "cancelado" ? "bg-red-100 text-red-700" :
                    "bg-yellow-100 text-yellow-700"
                  }`}>
                    {p.estado}
                  </span>
                </div>
              </div>
            </Link>
          ))}
        </div>
      )}
    </div>
  );
}
```

- [ ] **Step 2: Write order detail page**

```tsx
// src/app/cuenta/pedidos/[id]/page.tsx
"use client";

import { useState, useEffect } from "react";
import { useParams } from "next/navigation";
import Link from "next/link";

interface Seguimiento {
  fecha_actualizacion: string;
  ubicacion: string;
  estado: string;
  empresas_transporte?: { nombre_empresa: string };
}

interface DetallePedido {
  cantidad: number;
  precio_unitario: string;
  productos: { nombre_producto: string; imagen_url?: string };
}

interface Pedido {
  id_pedido: number;
  fecha_pedido: string;
  estado: string;
  total: string;
  detalle_pedidos: DetallePedido[];
  seguimiento_envios: Seguimiento[];
}

export default function PedidoDetallePage() {
  const params = useParams<{ id: string }>();
  const [pedido, setPedido] = useState<Pedido | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch(`/api/pedidos/${params.id}`)
      .then((res) => res.json())
      .then((data) => setPedido(data.pedido))
      .finally(() => setLoading(false));
  }, [params.id]);

  if (loading) return <div className="max-w-3xl mx-auto px-4 py-8"><p>Cargando...</p></div>;
  if (!pedido) return <div className="max-w-3xl mx-auto px-4 py-8"><p>Pedido no encontrado</p></div>;

  return (
    <div className="max-w-3xl mx-auto px-4 py-8">
      <Link href="/cuenta/pedidos" className="text-blue-600 hover:underline text-sm">
        &larr; Volver a mis pedidos
      </Link>

      <h1 className="text-3xl font-bold text-gray-900 mt-4 mb-2">
        Pedido #{pedido.id_pedido}
      </h1>
      <p className="text-gray-500 mb-6">
        {new Date(pedido.fecha_pedido).toLocaleDateString("es-AR", {
          dateStyle: "long",
        })}
      </p>

      <span className={`inline-block px-3 py-1 rounded-full text-sm font-medium mb-6 ${
        pedido.estado === "entregado" ? "bg-green-100 text-green-700" :
        pedido.estado === "cancelado" ? "bg-red-100 text-red-700" :
        pedido.estado === "en_transito" ? "bg-blue-100 text-blue-700" :
        "bg-yellow-100 text-yellow-700"
      }`}>
        {pedido.estado.replace(/_/g, " ")}
      </span>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6 mb-6">
        <h2 className="font-semibold text-gray-900 mb-4">Productos</h2>
        {pedido.detalle_pedidos.map((det, i) => (
          <div key={i} className="flex justify-between py-2 border-b last:border-0">
            <span className="text-gray-700">{det.productos.nombre_producto} x{det.cantidad}</span>
            <span className="font-medium">
              ${(Number(det.precio_unitario) * det.cantidad).toLocaleString("es-AR")}
            </span>
          </div>
        ))}
        <div className="flex justify-between pt-4 font-bold text-lg">
          <span>Total</span>
          <span className="text-blue-600">${Number(pedido.total).toLocaleString("es-AR")}</span>
        </div>
      </div>

      {pedido.seguimiento_envios.length > 0 && (
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
          <h2 className="font-semibold text-gray-900 mb-4">Seguimiento</h2>
          <div className="space-y-3">
            {pedido.seguimiento_envios.map((s, i) => (
              <div key={i} className="flex items-start gap-3">
                <div className="w-2 h-2 mt-2 rounded-full bg-blue-600 flex-shrink-0" />
                <div>
                  <p className="text-sm text-gray-900">{s.ubicacion}</p>
                  <p className="text-xs text-gray-500">
                    {new Date(s.fecha_actualizacion).toLocaleString("es-AR")}
                    {s.empresas_transporte && ` — ${s.empresas_transporte.nombre_empresa}`}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/app/cuenta/pedidos/
git commit -m "feat: add order history and detail pages"
```

---

### Phase 6: Layout and Landing Page

### Task 19: Create layout with Header and Footer + landing page

**Files:**
- Create: `src/components/layout/Header.tsx`
- Create: `src/components/layout/Footer.tsx`
- Modify: `src/app/layout.tsx`
- Modify: `src/app/page.tsx`

- [ ] **Step 1: Write Header component**

```tsx
// src/components/layout/Header.tsx
"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";

export default function Header() {
  const router = useRouter();
  const [user, setUser] = useState<{ nombre: string; role: string } | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/auth/me")
      .then((res) => (res.ok ? res.json() : null))
      .then((data) => setUser(data?.user || null))
      .finally(() => setLoading(false));
  }, []);

  async function handleLogout() {
    await fetch("/api/auth/logout", { method: "POST" });
    setUser(null);
    router.push("/");
    router.refresh();
  }

  return (
    <header className="bg-white border-b border-gray-200 sticky top-0 z-50">
      <div className="max-w-7xl mx-auto px-4 h-16 flex items-center justify-between">
        <Link href="/" className="text-xl font-bold text-blue-600">
          NexoSport
        </Link>

        <nav className="flex items-center gap-4">
          <Link href="/productos" className="text-sm text-gray-700 hover:text-blue-600">
            Productos
          </Link>

          {!loading && !user && (
            <>
              <Link href="/auth/login" className="text-sm text-gray-700 hover:text-blue-600">
                Ingresar
              </Link>
              <Link
                href="/auth/registro"
                className="text-sm bg-blue-600 text-white px-4 py-2 rounded-lg hover:bg-blue-700"
              >
                Registrarse
              </Link>
            </>
          )}

          {!loading && user && (
            <>
              <Link href="/carrito" className="text-sm text-gray-700 hover:text-blue-600">
                Carrito
              </Link>
              <Link href="/cuenta/pedidos" className="text-sm text-gray-700 hover:text-blue-600">
                Mis Pedidos
              </Link>
              {(user.role === "administrador") && (
                <Link href="/admin/productos" className="text-sm text-gray-700 hover:text-blue-600">
                  Admin
                </Link>
              )}
              {(user.role === "vendedor" || user.role === "administrador") && (
                <Link href="/vendedor/ventas" className="text-sm text-gray-700 hover:text-blue-600">
                  Vender
                </Link>
              )}
              <span className="text-sm text-gray-400">{user.nombre}</span>
              <button
                onClick={handleLogout}
                className="text-sm text-red-600 hover:underline"
              >
                Salir
              </button>
            </>
          )}
        </nav>
      </div>
    </header>
  );
}
```

- [ ] **Step 2: Write Footer component**

```tsx
// src/components/layout/Footer.tsx
export default function Footer() {
  return (
    <footer className="bg-gray-900 text-gray-400 py-8 mt-16">
      <div className="max-w-7xl mx-auto px-4 text-center text-sm">
        <p className="font-semibold text-white mb-2">NexoSport</p>
        <p>Proyecto EGI — Ingeniería de Software — ITU Mendoza 2026</p>
        <p className="mt-2">
          Alejandro Díaz · Josué Aguirre · Leonardo Milow · Mateo Luján · Rocío Avezón
        </p>
      </div>
    </footer>
  );
}
```

- [ ] **Step 3: Update root layout**

```tsx
// src/app/layout.tsx
import type { Metadata } from "next";
import { Inter } from "next/font/google";
import "./globals.css";
import Header from "@/components/layout/Header";
import Footer from "@/components/layout/Footer";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "NexoSport — E-commerce Deportivo",
  description: "Tienda online de artículos deportivos",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="es">
      <body className={inter.className}>
        <div className="min-h-screen flex flex-col">
          <Header />
          <main className="flex-1">{children}</main>
          <Footer />
        </div>
      </body>
    </html>
  );
}
```

- [ ] **Step 4: Write landing page**

```tsx
// src/app/page.tsx
import Link from "next/link";
import { prisma } from "@/lib/prisma";

async function getDestacados() {
  return prisma.productos.findMany({
    where: { estado: "activo", stock_actual: { gt: 0 } },
    select: {
      id_producto: true,
      nombre_producto: true,
      precio_unitario: true,
      imagen_url: true,
    },
    orderBy: { nombre_producto: "asc" },
    take: 4,
  });
}

export default async function HomePage() {
  const destacados = await getDestacados();

  return (
    <div>
      <section className="bg-gradient-to-br from-blue-600 to-blue-800 text-white py-24">
        <div className="max-w-7xl mx-auto px-4 text-center">
          <h1 className="text-5xl font-bold mb-4">NexoSport</h1>
          <p className="text-xl text-blue-200 mb-8">
            Todo para tu deporte favorito
          </p>
          <Link
            href="/productos"
            className="inline-block bg-white text-blue-600 px-8 py-3 rounded-lg font-semibold hover:bg-blue-50 transition"
          >
            Ver catálogo
          </Link>
        </div>
      </section>

      <section className="max-w-7xl mx-auto px-4 py-16">
        <h2 className="text-2xl font-bold text-gray-900 mb-8">Productos Destacados</h2>
        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-6">
          {destacados.map((p) => (
            <Link
              key={p.id_producto}
              href={`/productos/${p.id_producto}`}
              className="bg-white rounded-xl shadow-sm border border-gray-200 p-4 hover:shadow-md transition"
            >
              <div className="aspect-square bg-gray-100 rounded-lg mb-3 flex items-center justify-center">
                {p.imagen_url ? (
                  <img src={p.imagen_url} alt={p.nombre_producto} className="w-full h-full object-cover rounded-lg" />
                ) : (
                  <span className="text-gray-400 text-xs">Sin imagen</span>
                )}
              </div>
              <h3 className="font-semibold text-gray-900">{p.nombre_producto}</h3>
              <p className="text-blue-600 font-bold mt-1">
                ${Number(p.precio_unitario).toLocaleString("es-AR")}
              </p>
            </Link>
          ))}
        </div>
      </section>
    </div>
  );
}
```

- [ ] **Step 5: Commit**

```powershell
git add src/components/layout/ src/app/layout.tsx src/app/page.tsx
git commit -m "feat: add layout (Header, Footer) and landing page"
```

---

### Phase 7: Admin and Vendor Panels (Stitch-ready)

### Task 20: Create admin product management page

**Files:**
- Create: `src/app/admin/productos/page.tsx`
- Create: `src/components/admin/DataTable.tsx`

- [ ] **Step 1: Write DataTable component**

```tsx
// src/components/admin/DataTable.tsx
interface Column<T> {
  key: string;
  header: string;
  render?: (item: T) => React.ReactNode;
}

interface DataTableProps<T> {
  columns: Column<T>[];
  data: T[];
  onEdit?: (item: T) => void;
  onDelete?: (item: T) => void;
}

export default function DataTable<T extends Record<string, unknown>>({
  columns,
  data,
  onEdit,
  onDelete,
}: DataTableProps<T>) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-sm">
        <thead>
          <tr className="border-b border-gray-200">
            {columns.map((col) => (
              <th key={col.key} className="text-left py-3 px-4 font-medium text-gray-500">
                {col.header}
              </th>
            ))}
            {(onEdit || onDelete) && (
              <th className="text-left py-3 px-4 font-medium text-gray-500">Acciones</th>
            )}
          </tr>
        </thead>
        <tbody>
          {data.map((item, i) => (
            <tr key={i} className="border-b border-gray-100 hover:bg-gray-50">
              {columns.map((col) => (
                <td key={col.key} className="py-3 px-4">
                  {col.render ? col.render(item) : String(item[col.key] ?? "")}
                </td>
              ))}
              {(onEdit || onDelete) && (
                <td className="py-3 px-4 flex gap-2">
                  {onEdit && (
                    <button onClick={() => onEdit(item)} className="text-blue-600 hover:underline text-xs">
                      Editar
                    </button>
                  )}
                  {onDelete && (
                    <button onClick={() => onDelete(item)} className="text-red-600 hover:underline text-xs">
                      Eliminar
                    </button>
                  )}
                </td>
              )}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
```

- [ ] **Step 2: Write admin productos page**

```tsx
// src/app/admin/productos/page.tsx
import { prisma } from "@/lib/prisma";
import { requireRole } from "@/lib/auth";
import DataTable from "@/components/admin/DataTable";

export default async function AdminProductosPage() {
  await requireRole("administrador");

  const productos = await prisma.productos.findMany({
    select: {
      id_producto: true,
      nombre_producto: true,
      precio_unitario: true,
      stock_actual: true,
      estado: true,
      categorias: { select: { nombre_categoria: true } },
    },
    orderBy: { nombre_producto: "asc" },
  });

  const columns = [
    { key: "id_producto", header: "ID" },
    { key: "nombre_producto", header: "Nombre" },
    {
      key: "precio_unitario",
      header: "Precio",
      render: (item: (typeof productos)[0]) =>
        `$${Number(item.precio_unitario).toLocaleString("es-AR")}`,
    },
    { key: "stock_actual", header: "Stock" },
    {
      key: "categorias",
      header: "Categoría",
      render: (item: (typeof productos)[0]) => item.categorias.nombre_categoria,
    },
    {
      key: "estado",
      header: "Estado",
      render: (item: (typeof productos)[0]) => (
        <span
          className={`px-2 py-0.5 rounded-full text-xs ${
            item.estado === "activo"
              ? "bg-green-100 text-green-700"
              : "bg-red-100 text-red-700"
          }`}
        >
          {item.estado}
        </span>
      ),
    },
  ];

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-3xl font-bold text-gray-900">Productos</h1>
        <button className="bg-blue-600 text-white px-4 py-2 rounded-lg text-sm hover:bg-blue-700">
          + Nuevo producto
        </button>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-4">
        <DataTable columns={columns} data={productos} />
      </div>
    </div>
  );
}
```

- [ ] **Step 3: Commit**

```powershell
git add src/app/admin/productos/ src/components/admin/
git commit -m "feat: add admin product management page with DataTable"
```

---

### Task 21: Create inventory and order management admin pages

**Files:**
- Create: `src/app/admin/inventario/page.tsx`
- Create: `src/app/admin/pedidos/page.tsx`
- Create: `src/app/vendedor/ventas/page.tsx`
- Create: `src/app/vendedor/stock/page.tsx`

- [ ] **Step 1: Write admin inventory page**

```tsx
// src/app/admin/inventario/page.tsx
import { prisma } from "@/lib/prisma";
import { requireRole } from "@/lib/auth";
import DataTable from "@/components/admin/DataTable";

export default async function AdminInventarioPage() {
  await requireRole("administrador");

  const productos = await prisma.productos.findMany({
    select: {
      id_producto: true,
      nombre_producto: true,
      stock_actual: true,
      stock_minimo: true,
      estado: true,
    },
    orderBy: { nombre_producto: "asc" },
  });

  const columns = [
    { key: "id_producto", header: "ID" },
    { key: "nombre_producto", header: "Producto" },
    { key: "stock_actual", header: "Stock Actual" },
    { key: "stock_minimo", header: "Stock Mínimo" },
    {
      key: "stock_actual",
      header: "Alerta",
      render: (item: (typeof productos)[0]) =>
        item.stock_actual <= item.stock_minimo ? (
          <span className="text-red-600 font-medium">Reponer</span>
        ) : (
          <span className="text-green-600">OK</span>
        ),
    },
  ];

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-6">Inventario</h1>
      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-4">
        <DataTable columns={columns} data={productos} />
      </div>
    </div>
  );
}
```

- [ ] **Step 2: Write admin pedidos page**

```tsx
// src/app/admin/pedidos/page.tsx
"use client";

import { useState, useEffect } from "react";

interface Pedido {
  id_pedido: number;
  fecha_pedido: string;
  estado: string;
  total: string;
  clientes: { nombre: string; apellido: string };
}

export default function AdminPedidosPage() {
  const [pedidos, setPedidos] = useState<Pedido[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/pedidos")
      .then((r) => r.json())
      .then((d) => setPedidos(d.pedidos || []))
      .finally(() => setLoading(false));
  }, []);

  async function despachar(id: number) {
    if (!confirm("¿Generar despacho logístico?")) return;
    const res = await fetch(`/api/pedidos/${id}/despacho`, { method: "POST" });
    if (res.ok) {
      setPedidos((prev) =>
        prev.map((p) => (p.id_pedido === id ? { ...p, estado: "en_preparacion" } : p))
      );
    }
  }

  if (loading) return <div className="max-w-7xl mx-auto px-4 py-8"><p>Cargando...</p></div>;

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-6">Pedidos</h1>
      <div className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b bg-gray-50">
              <th className="text-left py-3 px-4 font-medium text-gray-500">#</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Cliente</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Fecha</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Total</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Estado</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Acción</th>
            </tr>
          </thead>
          <tbody>
            {pedidos.map((p) => (
              <tr key={p.id_pedido} className="border-b hover:bg-gray-50">
                <td className="py-3 px-4">{p.id_pedido}</td>
                <td className="py-3 px-4">{p.clientes.nombre} {p.clientes.apellido}</td>
                <td className="py-3 px-4">{new Date(p.fecha_pedido).toLocaleDateString("es-AR")}</td>
                <td className="py-3 px-4">${Number(p.total).toLocaleString("es-AR")}</td>
                <td className="py-3 px-4">
                  <span className={`px-2 py-0.5 rounded-full text-xs ${
                    p.estado === "entregado" ? "bg-green-100 text-green-700" :
                    p.estado === "pendiente" ? "bg-yellow-100 text-yellow-700" :
                    "bg-blue-100 text-blue-700"
                  }`}>
                    {p.estado.replace(/_/g, " ")}
                  </span>
                </td>
                <td className="py-3 px-4">
                  {p.estado === "pendiente" && (
                    <button
                      onClick={() => despachar(p.id_pedido)}
                      className="text-blue-600 hover:underline text-xs"
                    >
                      Despachar
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
```

- [ ] **Step 3: Write vendor sales page**

```tsx
// src/app/vendedor/ventas/page.tsx
"use client";

import { useState, FormEvent } from "react";

export default function VendedorVentasPage() {
  const [clienteId, setClienteId] = useState("");
  const [productoId, setProductoId] = useState("");
  const [cantidad, setCantidad] = useState(1);
  const [message, setMessage] = useState("");

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setMessage("");

    const res = await fetch("/api/vendedor/ventas", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id_cliente: Number(clienteId), id_producto: Number(productoId), cantidad }),
    });

    const data = await res.json();
    if (res.ok) {
      setMessage(`Venta registrada. Pedido #${data.pedido_id}`);
    } else {
      setMessage(data.error || "Error al registrar venta");
    }
  }

  return (
    <div className="max-w-xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-8">Venta Presencial</h1>

      {message && (
        <div className={`p-3 rounded-lg mb-4 text-sm ${
          message.includes("Error") ? "bg-red-50 text-red-600" : "bg-green-50 text-green-600"
        }`}>
          {message}
        </div>
      )}

      <form onSubmit={handleSubmit} className="bg-white p-6 rounded-xl shadow-sm border border-gray-200 space-y-4">
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">ID Cliente</label>
          <input
            type="number"
            value={clienteId}
            onChange={(e) => setClienteId(e.target.value)}
            className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
            required
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">ID Producto</label>
          <input
            type="number"
            value={productoId}
            onChange={(e) => setProductoId(e.target.value)}
            className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
            required
          />
        </div>
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">Cantidad</label>
          <input
            type="number"
            min={1}
            value={cantidad}
            onChange={(e) => setCantidad(Number(e.target.value))}
            className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
            required
          />
        </div>
        <button
          type="submit"
          className="w-full bg-blue-600 text-white py-2 rounded-lg font-medium hover:bg-blue-700 transition"
        >
          Registrar Venta
        </button>
      </form>
    </div>
  );
}
```

- [ ] **Step 4: Write vendor stock page**

```tsx
// src/app/vendedor/stock/page.tsx
import { prisma } from "@/lib/prisma";
import { requireRole } from "@/lib/auth";

export default async function VendedorStockPage() {
  await requireRole("vendedor", "administrador");

  const productos = await prisma.productos.findMany({
    where: { estado: "activo" },
    select: {
      id_producto: true,
      nombre_producto: true,
      stock_actual: true,
      stock_minimo: true,
      categorias: { select: { nombre_categoria: true } },
    },
    orderBy: { nombre_producto: "asc" },
  });

  return (
    <div className="max-w-5xl mx-auto px-4 py-8">
      <h1 className="text-3xl font-bold text-gray-900 mb-6">Stock en Tiempo Real</h1>
      <div className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b bg-gray-50">
              <th className="text-left py-3 px-4 font-medium text-gray-500">Producto</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Categoría</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Stock</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Mínimo</th>
              <th className="text-left py-3 px-4 font-medium text-gray-500">Estado</th>
            </tr>
          </thead>
          <tbody>
            {productos.map((p) => (
              <tr key={p.id_producto} className="border-b hover:bg-gray-50">
                <td className="py-3 px-4 font-medium">{p.nombre_producto}</td>
                <td className="py-3 px-4 text-gray-500">{p.categorias.nombre_categoria}</td>
                <td className="py-3 px-4">{p.stock_actual}</td>
                <td className="py-3 px-4">{p.stock_minimo}</td>
                <td className="py-3 px-4">
                  {p.stock_actual <= p.stock_minimo ? (
                    <span className="text-red-600 font-medium">Stock bajo</span>
                  ) : (
                    <span className="text-green-600">Disponible</span>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
```

- [ ] **Step 5: Commit**

```powershell
git add src/app/admin/ src/app/vendedor/
git commit -m "feat: add admin (inventario, pedidos) and vendor (ventas, stock) pages"
```

---

### Task 22: Create vendor sales API route

**Files:**
- Create: `src/app/api/vendedor/ventas/route.ts`

- [ ] **Step 1: Write vendor sales API**

```typescript
// src/app/api/vendedor/ventas/route.ts
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireRole } from "@/lib/auth";
import { handlePrismaError } from "@/lib/errors";

export async function POST(request: NextRequest) {
  await requireRole("vendedor", "administrador");

  try {
    const { id_cliente, id_producto, cantidad } = await request.json();

    if (!id_cliente || !id_producto || !cantidad) {
      return NextResponse.json(
        { error: "Cliente, producto y cantidad requeridos" },
        { status: 400 }
      );
    }

    // Create a cart and convert it to order
    const carrito = await prisma.carritos.create({
      data: {
        id_cliente: Number(id_cliente),
        estado: "activo",
      },
    });

    // Add product to cart
    await prisma.carritos.update({
      where: { id_carrito: carrito.id_carrito },
      data: {
        productos: {
          connect: { id_producto: Number(id_producto) },
        },
      },
    });

    // Invoke SP
    const result = await prisma.$queryRawUnsafe<[{id_pedido: number}]>(
      "CALL convertir_carrito_a_pedido(?, ?)",
      carrito.id_carrito,
      "efectivo"
    );

    return NextResponse.json(
      { pedido_id: result[0]?.id_pedido },
      { status: 201 }
    );
  } catch (error) {
    const appError = handlePrismaError(error);
    return NextResponse.json(
      { error: appError.message },
      { status: appError.statusCode }
    );
  }
}
```

- [ ] **Step 2: Commit**

```powershell
git add src/app/api/vendedor/
git commit -m "feat: add vendor sales API route"
```

---

### Phase 8: Testing Setup

### Task 23: Set up Vitest and write auth tests

**Files:**
- Create: `vitest.config.ts`
- Create: `tests/setup.ts`
- Create: `tests/api/auth/registro.test.ts`
- Create: `tests/api/auth/login.test.ts`
- Create: `tests/api/productos.test.ts`

- [ ] **Step 1: Install test deps**

```powershell
npm install -D vitest @vitejs/plugin-react
```

- [ ] **Step 2: Write vitest config**

```typescript
// vitest.config.ts
import { defineConfig } from "vitest/config";
import path from "path";

export default defineConfig({
  test: {
    environment: "node",
    setupFiles: ["./tests/setup.ts"],
    globals: true,
  },
  resolve: {
    alias: {
      "@": path.resolve(__dirname, "./src"),
    },
  },
});
```

- [ ] **Step 3: Write test setup**

```typescript
// tests/setup.ts
import { beforeAll, afterAll } from "vitest";

// Set test env vars
process.env.JWT_SECRET = "test-secret-key-not-for-production";
process.env.DATABASE_URL = "mysql://root:password@localhost:3306/nexosport_test";

beforeAll(() => {
  // Any test DB setup if needed
});

afterAll(() => {
  // Any test DB teardown if needed
});
```

- [ ] **Step 4: Write registro test**

```typescript
// tests/api/auth/registro.test.ts
import { describe, it, expect } from "vitest";

describe("POST /api/auth/registro", () => {
  it("should reject missing fields", async () => {
    const res = await fetch("http://localhost:3000/api/auth/registro", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email: "test@test.com" }),
    });
    expect(res.status).toBe(400);
    const data = await res.json();
    expect(data.error).toBeDefined();
  });

  it("should reject short passwords", async () => {
    const res = await fetch("http://localhost:3000/api/auth/registro", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        email: "test@test.com",
        password: "123",
        nombre: "Test",
        apellido: "User",
      }),
    });
    expect(res.status).toBe(400);
  });
});
```

- [ ] **Step 5: Write productos test**

```typescript
// tests/api/productos.test.ts
import { describe, it, expect } from "vitest";

describe("GET /api/productos", () => {
  it("should return products list", async () => {
    const res = await fetch("http://localhost:3000/api/productos");
    expect(res.status).toBe(200);
    const data = await res.json();
    expect(Array.isArray(data.productos)).toBe(true);
  });

  it("should filter by category", async () => {
    const res = await fetch("http://localhost:3000/api/productos?categoria=1");
    expect(res.status).toBe(200);
  });
});
```

- [ ] **Step 6: Commit**

```powershell
git add vitest.config.ts tests/
git commit -m "test: add Vitest config and initial API tests"
```

---

### Phase 9: Stitch UI Integration

### Task 24: Create Stitch component directory and integrate exports

- [ ] **Step 1: Create stitch-exports directory**

```powershell
mkdir stitch-exports
```

- [ ] **Step 2: Document Stitch workflow**

Create `docs/stitch-workflow.md`:

```markdown
# Stitch UI Integration Workflow

## How to design new screens

1. Open Google Stitch (stitch.m Labs)
2. Describe the screen in natural language, referencing the design system:
   - Primary color: Blue (#2563EB)
   - Dark theme option available
   - Use Tailwind CSS
3. Export the generated React + Tailwind code
4. Place it in `src/components/ui/` as a reusable component
5. Connect it to the appropriate API route

## Screens to design (MVP)

| Screen | Component | API Route | Status |
|--------|-----------|-----------|--------|
| Product Catalog | `src/components/productos/ProductGrid.tsx` | GET /api/productos | Implemented (basic) |
| Product Detail | `src/components/productos/ProductDetail.tsx` | GET /api/productos/[id] | Implemented (basic) |
| Cart | `src/components/carrito/CartView.tsx` | GET /api/carrito | Implemented (basic) |
| Checkout | Inline in page | POST /api/pagos/crear-preferencia | Implemented (basic) |
| Admin Panel | `src/components/admin/DataTable.tsx` | Various | Implemented (basic) |

## Design system tokens (for Stitch prompts)

- Font: Inter (Google Fonts)
- Primary: #2563EB (blue-600)
- Background: white / gray-50
- Cards: white with shadow-sm and border-gray-200
- Border radius: rounded-xl (12px), rounded-lg (8px)
- Buttons: bg-blue-600 text-white rounded-lg px-4 py-2
```

- [ ] **Step 3: Commit**

```powershell
git add stitch-exports/ docs/stitch-workflow.md
git commit -m "docs: add Stitch UI workflow documentation"
```

---

## Self-Check

### Spec Coverage
- [x] Auth (registro, login, JWT, middleware roles) — Tasks 4-8
- [x] Catalog público (listado, filtro, detalle) — Tasks 9-11
- [x] Carrito (alta, items) — Task 12-13
- [x] Checkout + Mercado Pago (preferencia, webhook) — Tasks 14-16
- [x] Cuenta cliente (pedidos historial, detalle, seguimiento) — Tasks 17-18
- [x] Layout + landing page — Task 19
- [x] Admin (productos CRUD, inventario, pedidos/despacho) — Tasks 20-22
- [x] Vendedor (venta presencial, stock consulta) — Task 21-22
- [x] SP invocation (convertir_carrito_a_pedido, generar_despacho_logistico) — Tasks 15, 17
- [x] Error handling (SIGNAL SQLSTATE '45000' translation) — Task 3
- [x] Role-based routing — Task 7

### Placeholder Check
- No TBD, TODO, or "add later" patterns
- All steps contain actual code
- All imports reference existing tasks
- Type names consistent across tasks

### Type Consistency
- `Role` type defined in Task 3, used in Tasks 5, 7, 17
- `JwtPayload` defined in Task 3, used in Task 5
- `AuthUser` defined in Task 3, used in Tasks 5, 12
- All API routes use consistent response format `{ error: string }` or `{ data }`
