import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user || user.rol !== "administrador") {
    return NextResponse.json({ error: "No autorizado" }, { status: 403 });
  }

  const inventario = await prisma.inventario.findMany({
    include: {
      productos: { select: { nombre: true, precio_base: true, estado: true } },
    },
    orderBy: { id_inventario: "desc" },
  });

  return NextResponse.json({ inventario });
}
