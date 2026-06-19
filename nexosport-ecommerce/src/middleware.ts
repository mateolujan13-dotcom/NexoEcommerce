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

const rolePaths: Record<string, string[]> = {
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

  if (publicPaths.some((p) => matchesPath(pathname, p))) {
    return NextResponse.next();
  }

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

  for (const [prefix, allowedRoles] of Object.entries(rolePaths)) {
    if (matchesPath(pathname, prefix)) {
      if (!allowedRoles.includes(payload.rol)) {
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
