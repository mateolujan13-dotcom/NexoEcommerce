import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";
import { createPreference } from "@/lib/mercadopago";

export async function POST(request: NextRequest) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  const { metodo_envio, direccion_envio } = await request.json();

  if (!metodo_envio || !direccion_envio) {
    return NextResponse.json(
      { error: "Faltan datos de envío" },
      { status: 400 }
    );
  }

  const carrito = await prisma.carritos.findFirst({
    where: { id_usuario: user.id, estado: "activo" },
    include: {
      items_carrito: {
        include: {
          productos: { select: { nombre: true, precio_base: true } },
        },
      },
    },
  });

  if (!carrito || carrito.items_carrito.length === 0) {
    return NextResponse.json({ error: "Carrito vacío" }, { status: 400 });
  }

  const metodoPago = await prisma.metodos_pago.findFirst({
    where: { nombre: "Mercado Pago" },
  });

  if (!metodoPago) {
    return NextResponse.json(
      { error: "Método de pago no disponible" },
      { status: 500 }
    );
  }

  try {
    await prisma.$executeRawUnsafe(
      "CALL convertir_carrito_a_pedido(?, ?, ?, ?)",
      user.id,
      metodoPago.id_metodo,
      metodo_envio,
      direccion_envio
    );

    const pedido = await prisma.pedidos.findFirst({
      where: { id_cliente: user.id },
      orderBy: { fecha: "desc" },
      include: { pagos: true },
    });

    if (!pedido) {
      return NextResponse.json(
        { error: "Error al crear pedido" },
        { status: 500 }
      );
    }

    const items = carrito.items_carrito.map((item: any) => ({
      id: String(item.id_producto),
      title: item.productos.nombre,
      quantity: item.cantidad,
      unit_price: Number(item.productos.precio_base),
      currency_id: "ARS",
    }));

    const preference = await createPreference(
      items,
      `pedido_${pedido.id_pedido}`,
      user.email
    );

    return NextResponse.json({
      init_point: preference.init_point,
      id_pedido: pedido.id_pedido,
    });
  } catch (err) {
    return NextResponse.json(
      {
        error:
          err instanceof Error ? err.message : "Error al procesar checkout",
      },
      { status: 500 }
    );
  }
}
