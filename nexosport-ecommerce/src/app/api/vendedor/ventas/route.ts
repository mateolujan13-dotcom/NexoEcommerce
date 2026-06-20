import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user || user.rol !== "vendedor") {
    return NextResponse.json({ error: "No autorizado" }, { status: 403 });
  }

  const vendedor = await prisma.vendedores.findUnique({
    where: { id_vendedor: user.id },
  });

  if (!vendedor) {
    return NextResponse.json({ ventas: [] });
  }

  const ventas = await prisma.pedidos.findMany({
    where: { id_vendedor: vendedor.id_vendedor },
    include: {
      clientes: {
        select: {
          usuarios: { select: { nombre: true, apellido: true } },
        },
      },
      pagos: { select: { estado: true, monto: true }, take: 1 },
    },
    orderBy: { fecha: "desc" },
  });

  return NextResponse.json({ ventas });
}
