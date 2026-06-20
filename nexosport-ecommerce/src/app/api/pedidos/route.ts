import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  const pedidos = await prisma.pedidos.findMany({
    where: { id_cliente: user.id },
    select: {
      id_pedido: true,
      numero_pedido: true,
      fecha: true,
      estado: true,
      total: true,
      pagos: {
        select: { estado: true, referencia_externa: true },
        take: 1,
      },
    },
    orderBy: { fecha: "desc" },
  });

  return NextResponse.json({ pedidos });
}
