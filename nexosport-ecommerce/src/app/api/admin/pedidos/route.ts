import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user || user.rol !== "administrador") {
    return NextResponse.json({ error: "No autorizado" }, { status: 403 });
  }

  const pedidos = await prisma.pedidos.findMany({
    include: {
      clientes: { select: { usuarios: { select: { nombre: true, apellido: true, email: true } } } },
      pagos: { select: { estado: true, monto: true }, take: 1 },
    },
    orderBy: { fecha: "desc" },
  });

  return NextResponse.json({ pedidos });
}
