import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";

export async function GET() {
  try {
    const categorias = await prisma.categorias.findMany({
      where: { activo: true },
      select: {
        id_categoria: true,
        nombre: true,
        descripcion: true,
      },
      orderBy: { nombre: "asc" },
    });

    return NextResponse.json({ categorias });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener categorías" },
      { status: 500 }
    );
  }
}
