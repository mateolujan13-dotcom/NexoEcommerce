import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getPaymentInfo } from "@/lib/mercadopago";

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const paymentId = body.data?.id as string | undefined;

    if (!paymentId) {
      return NextResponse.json({ error: "No payment ID" }, { status: 400 });
    }

    const payment = await getPaymentInfo(paymentId);
    if (!payment) {
      return NextResponse.json({ error: "Payment not found" }, { status: 404 });
    }

    if (payment.status !== "approved") {
      return NextResponse.json({ received: true });
    }

    const externalRef = payment.external_reference as string;
    if (!externalRef?.startsWith("pedido_")) {
      return NextResponse.json({ received: true });
    }

    const idPedido = Number(externalRef.split("_")[1]);

    await prisma.$transaction([
      prisma.pagos.updateMany({
        where: { id_pedido: idPedido, estado: "pendiente" },
        data: {
          estado: "aprobado",
          referencia_externa: paymentId,
          datos_extra: { payment },
        },
      }),
      prisma.pedidos.update({
        where: { id_pedido: idPedido },
        data: { estado: "confirmado" },
      }),
    ]);

    return NextResponse.json({ received: true });
  } catch {
    return NextResponse.json({ received: true });
  }
}
