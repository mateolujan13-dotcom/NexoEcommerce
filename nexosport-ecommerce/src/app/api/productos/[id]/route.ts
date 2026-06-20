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
        nombre: true,
        descripcion: true,
        marca: true,
        color: true,
        talla: true,
        precio_base: true,
        imagen_url: true,
        estado: true,
        categorias: { select: { nombre: true } },
        proveedores: { select: { nombre: true } },
        inventario: { select: { stock_actual: true, stock_minimo: true } },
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
