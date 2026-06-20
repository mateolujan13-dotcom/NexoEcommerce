import { NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET(
  _request: Request,
  { params }: { params: Promise<{ id: string }> }
) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  const { id } = await params;

  const pedido = await prisma.pedidos.findFirst({
    where: { id_pedido: Number(id), id_cliente: user.id },
    include: {
      detalle_pedido: {
        include: {
          productos: {
            select: { nombre: true, imagen_url: true },
          },
        },
      },
      pagos: {
        include: { metodos_pago: { select: { nombre: true } } },
      },
      seguimiento_envios: {
        include: { empresas_transporte: { select: { nombre: true } } },
        orderBy: { fecha_actualizacion: "desc" },
      },
    },
  });

  if (!pedido) {
    return NextResponse.json({ error: "Pedido no encontrado" }, { status: 404 });
  }

  return NextResponse.json({ pedido });
}
