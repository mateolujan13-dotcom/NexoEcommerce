import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const categoria = searchParams.get("categoria");
    const q = searchParams.get("q");

    const where: Record<string, unknown> = {
      estado: "activo",
      inventario: { stock_actual: { gt: 0 } },
    };

    if (categoria) {
      where.id_categoria = Number(categoria);
    }

    if (q) {
      where.nombre = { contains: q };
    }

    const productos = await prisma.productos.findMany({
      where,
      select: {
        id_producto: true,
        nombre: true,
        descripcion: true,
        precio_base: true,
        imagen_url: true,
        categorias: { select: { nombre: true } },
        inventario: { select: { stock_actual: true } },
      },
      orderBy: { nombre: "asc" },
    });

    return NextResponse.json({ productos });
  } catch {
    return NextResponse.json(
      { error: "Error al obtener productos" },
      { status: 500 }
    );
  }
}
