import { getAuthUser } from "@/lib/auth";
import { prisma } from "@/lib/prisma";
import { redirect } from "next/navigation";
import Link from "next/link";
import { CarritoClient } from "./carrito-client";

export default async function CarritoPage() {
  const user = await getAuthUser();
  if (!user) redirect("/login");

  const carrito = await prisma.carritos.findFirst({
    where: { id_usuario: user.id },
    include: {
      items_carrito: {
        include: {
          productos: {
            select: {
              id_producto: true,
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

  const items = (carrito?.items_carrito ?? []).map((i: any) => ({
    id_item: i.id_item,
    id_producto: i.id_producto,
    cantidad: i.cantidad,
    precio_unitario: Number(i.precio_unitario),
    producto: i.productos,
  }));

  return (
    <main className="flex-grow pt-24 pb-stack-lg bg-gradient-to-br from-primary to-on-primary-fixed-variant relative overflow-hidden min-h-screen">
      <div className="absolute inset-0 opacity-10" style={{ backgroundImage: "radial-gradient(circle at 2px 2px, white 1px, transparent 0)", backgroundSize: "32px 32px" }}></div>
      <div className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop relative z-10">
        <div className="mb-stack-md">
          <Link href="/productos" className="inline-flex items-center gap-2 text-on-primary font-label-md text-label-md hover:underline opacity-90 hover:opacity-100 transition-opacity">
            <span className="material-symbols-outlined text-[18px]">arrow_back</span>
            Seguir comprando
          </Link>
        </div>
        <div className="bg-surface-card rounded-xl shadow-lg p-margin-mobile md:p-stack-lg">
          <h1 className="font-headline-lg text-headline-lg-mobile md:text-headline-lg text-on-surface mb-stack-lg pb-stack-sm border-b border-border-subtle">Mi Carrito</h1>
          <CarritoClient items={items} />
        </div>
      </div>
    </main>
  );
}
