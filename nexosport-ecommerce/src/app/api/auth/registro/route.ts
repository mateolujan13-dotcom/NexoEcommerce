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

    const existing = await prisma.usuarios.findUnique({
      where: { email },
    });
    if (existing) {
      return NextResponse.json(
        { error: "El email ya está registrado" },
        { status: 409 }
      );
    }

    const roleCliente = await prisma.roles.findUnique({
      where: { nombre: "cliente" },
    });
    if (!roleCliente) {
      return NextResponse.json(
        { error: "Error de configuración: rol cliente no encontrado" },
        { status: 500 }
      );
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const user = await prisma.usuarios.create({
      data: {
        nombre,
        apellido,
        email,
        password_hash: hashedPassword,
        id_rol: roleCliente.id_rol,
      },
    });

    await prisma.clientes.create({
      data: {
        id_cliente: user.id_usuario,
        direccion: direccion || null,
        telefono: telefono || null,
      },
    });

    const token = await createToken({
      sub: user.id_usuario,
      rol: "cliente",
      email: user.email,
    });

    await setAuthCookie(token);

    return NextResponse.json(
      {
        user: {
          id: user.id_usuario,
          email: user.email,
          nombre: user.nombre,
          apellido: user.apellido,
          rol: "cliente",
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
