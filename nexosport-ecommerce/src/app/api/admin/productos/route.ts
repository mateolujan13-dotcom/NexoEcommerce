import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user || user.rol !== "administrador") {
    return NextResponse.json({ error: "No autorizado" }, { status: 403 });
  }

  const productos = await prisma.productos.findMany({
    include: {
      categorias: { select: { nombre: true } },
      inventario: { select: { stock_actual: true, stock_minimo: true } },
    },
    orderBy: { id_producto: "desc" },
  });

  return NextResponse.json({ productos });
}
