import { SignJWT, jwtVerify, type JWTPayload } from "jose";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import type { JwtPayload, AuthUser, Rol } from "@/types";
import { prisma } from "./prisma";

const secret = new TextEncoder().encode(process.env.JWT_SECRET!);
const COOKIE_NAME = "nexosport_token";
const COOKIE_MAX_AGE = 60 * 60 * 24 * 7;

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
    where: { id_usuario: payload.sub, estado: "activo" },
    select: {
      id_usuario: true,
      email: true,
      nombre: true,
      apellido: true,
      roles: { select: { nombre: true } },
    },
  });

  if (!user) return null;

  return {
    id: user.id_usuario,
    email: user.email,
    rol: user.roles.nombre.toLowerCase() as Rol,
    nombre: user.nombre,
    apellido: user.apellido,
  };
}

export async function requireAuth(): Promise<AuthUser> {
  const user = await getAuthUser();
  if (!user) redirect("/auth/login");
  return user;
}

export async function requireRole(...roles: Rol[]): Promise<AuthUser> {
  const user = await requireAuth();
  if (!roles.includes(user.rol)) redirect("/");
  return user;
}
