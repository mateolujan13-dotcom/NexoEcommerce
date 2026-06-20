import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth";

export async function GET() {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  const carrito = await prisma.carritos.findFirst({
    where: { id_usuario: user.id },
    include: {
      items_carrito: {
        include: {
          productos: {
            select: {
              nombre: true,
              precio_base: true,
              imagen_url: true,
              inventario: { select: { stock_actual: true } },
            },
          },
        },
      },
    },
  });

    const items = carrito?.items_carrito ?? [];

  return NextResponse.json({
    id_carrito: carrito?.id_carrito ?? null,
    items: items.map((i: any) => ({
      id_item: i.id_item,
      id_producto: i.id_producto,
      cantidad: i.cantidad,
      precio_unitario: Number(i.precio_unitario),
      producto: i.productos,
    })),
  });
}

export async function POST(request: NextRequest) {
  const user = await getAuthUser();
  if (!user) {
    return NextResponse.json({ error: "No autenticado" }, { status: 401 });
  }

  try {
    const { id_producto, cantidad } = await request.json();

    if (!id_producto || !cantidad || cantidad < 1) {
      return NextResponse.json(
        { error: "Datos inválidos" },
        { status: 400 }
      );
    }

    const producto = await prisma.productos.findUnique({
      where: { id_producto },
      include: { inventario: true },
    });

    if (!producto || producto.estado !== "activo") {
      return NextResponse.json(
        { error: "Producto no disponible" },
        { status: 400 }
      );
    }

    if (!producto.inventario || producto.inventario.stock_actual < cantidad) {
      return NextResponse.json({ error: "Stock insuficiente" }, { status: 400 });
    }

    let carrito = await prisma.carritos.findFirst({
      where: { id_usuario: user.id },
      include: {
        items_carrito: {
          where: { id_producto },
        },
      },
    });

    if (!carrito) {
      carrito = await prisma.carritos.create({
        data: { id_usuario: user.id },
        include: {
          items_carrito: {
            where: { id_producto },
          },
        },
      });
    }

    const existente = carrito.items_carrito[0];

    if (existente) {
      const nuevaCant = existente.cantidad + cantidad;
      if (nuevaCant > (producto.inventario?.stock_actual ?? 0)) {
        return NextResponse.json(
          { error: "Stock insuficiente" },
          { status: 400 }
        );
      }
      await prisma.items_carrito.update({
        where: { id_item: existente.id_item },
        data: { cantidad: nuevaCant, precio_unitario: producto.precio_base },
      });
    } else {
      await prisma.items_carrito.create({
        data: {
          id_carrito: carrito.id_carrito,
          id_producto,
          cantidad,
          precio_unitario: producto.precio_base,
        },
      });
    }

    return NextResponse.json({ success: true });
  } catch {
    return NextResponse.json(
      { error: "Error al agregar al carrito" },
      { status: 500 }
    );
  }
}
