import { NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { prisma } from "@/lib/prisma";
import { createToken, setAuthCookie } from "@/lib/auth";
import type { Rol } from "@/types";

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
      select: {
        id_usuario: true,
        email: true,
        password_hash: true,
        nombre: true,
        apellido: true,
        estado: true,
        roles: { select: { nombre: true } },
      },
    });

    if (!user || user.estado === "inactivo") {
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

    const rol = (user.roles?.nombre?.toLowerCase() ?? "cliente") as Rol;

    const token = await createToken({
      sub: user.id_usuario,
      rol,
      email: user.email,
    });

    await setAuthCookie(token);

    return NextResponse.json({
      user: {
        id: user.id_usuario,
        email: user.email,
        nombre: user.nombre,
        apellido: user.apellido,
        rol: user.roles?.nombre,
      },
    });
  } catch {
    return NextResponse.json(
      { error: "Error interno del servidor" },
      { status: 500 }
    );
  }
}
