import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

async function getOwnItem(idItem: number, userId: number) {
  return prisma.items_carrito.findFirst({
    where: {
      id_item: idItem,
      carritos: { id_usuario: userId },
    },
    include: { productos: { include: { inventario: true } } },
  });
}

export async function PATCH(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const { id } = await params;
    const { cantidad } = await request.json();

    if (!cantidad || cantidad < 1) {
      return NextResponse.json({ error: "Cantidad inválida" }, { status: 400 });
    }

    const item = await getOwnItem(Number(id), user.id);
    if (!item) {
      return NextResponse.json({ error: "Item no encontrado" }, { status: 404 });
    }

    if (cantidad > (item.productos.inventario?.stock_actual ?? 0)) {
      return NextResponse.json({ error: "Stock insuficiente" }, { status: 400 });
    }

    await prisma.items_carrito.update({
      where: { id_item: Number(id) },
      data: { cantidad },
    });

    return NextResponse.json({ success: true });
  } catch {
    return NextResponse.json(
      { error: "Error al actualizar carrito" },
      { status: 500 }
    );
  }
}

export async function DELETE(
  _request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const { id } = await params;
    const item = await getOwnItem(Number(id), user.id);
    if (!item) {
      return NextResponse.json({ error: "Item no encontrado" }, { status: 404 });
    }

    await prisma.items_carrito.delete({
      where: { id_item: Number(id) },
    });

    return NextResponse.json({ success: true });
  } catch {
    return NextResponse.json(
      { error: "Error al eliminar item" },
      { status: 500 }
    );
  }
}
