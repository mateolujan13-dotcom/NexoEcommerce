import { prisma } from "@/lib/prisma";
import { notFound } from "next/navigation";
import Link from "next/link";
import { AgregarAlCarrito } from "./agregar-al-carrito";

interface PageProps {
  params: Promise<{ id: string }>;
}

async function getProducto(id: number) {
  const producto = await prisma.productos.findUnique({
    where: { id_producto: id },
    include: {
      categorias: { select: { nombre: true } },
      proveedores: { select: { nombre: true } },
      inventario: { select: { stock_actual: true, stock_minimo: true } },
    },
  });
  return producto;
}

export default async function ProductoDetailPage({ params }: PageProps) {
  const { id } = await params;
  const producto = await getProducto(Number(id));

  if (!producto || producto.estado !== "activo") notFound();

  return (
    <main className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop pt-24 pb-stack-lg min-h-screen">
      <nav className="flex items-center gap-2 text-label-sm font-label-sm text-text-muted mb-stack-md overflow-x-auto hide-scrollbar whitespace-nowrap">
        <Link href="/productos" className="hover:text-primary transition-colors">Productos</Link>
        <span className="material-symbols-outlined text-[16px]">chevron_right</span>
        <span className="text-on-surface font-semibold">{producto.nombre}</span>
      </nav>

      <div className="grid grid-cols-1 md:grid-cols-12 gap-gutter md:gap-stack-lg items-start">
        <div className="col-span-1 md:col-span-7 flex flex-col gap-stack-sm">
          <div className="bg-surface-card border border-border-subtle rounded-lg overflow-hidden shadow-sm relative aspect-square w-full">
            {producto.imagen_url ? (
              <img src={producto.imagen_url} alt={producto.nombre} className="w-full h-full object-cover" />
            ) : (
              <div className="w-full h-full flex items-center justify-center text-outline-variant">
                <span className="material-symbols-outlined text-[120px]">inventory_2</span>
              </div>
            )}
          </div>
        </div>

        <div className="col-span-1 md:col-span-5 flex flex-col gap-stack-md">
          <div>
            <h1 className="text-headline-lg-mobile md:text-headline-lg font-headline-lg-mobile md:font-headline-lg text-text-primary mb-2">{producto.nombre}</h1>
            <div className="mb-4">
              {producto.inventario && producto.inventario.stock_actual > 0 ? (
                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-secondary-container text-on-secondary-container border border-[#34d399]/30 uppercase tracking-wide">
                  Stock disponible
                </span>
              ) : (
                <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-error-container text-on-error-container uppercase tracking-wide">
                  Sin stock
                </span>
              )}
            </div>
            <div className="text-display-lg-mobile md:text-display-lg font-display-lg-mobile md:font-display-lg text-primary-container mb-1">
              ${Number(producto.precio_base).toLocaleString("es-AR")} <span className="text-body-lg font-body-lg text-text-muted">ARS</span>
            </div>
          </div>

          <hr className="border-border-subtle" />

          <div>
            <h3 className="text-label-md font-label-md text-text-primary mb-2">Descripción</h3>
            <p className="text-body-md font-body-md text-text-secondary">
              {producto.descripcion || "Sin descripción disponible."}
            </p>
          </div>

          <div className="flex flex-col gap-2 text-body-sm font-body-sm">
            {producto.marca && (
              <p><span className="font-medium text-text-primary">Marca:</span> <span className="text-text-secondary">{producto.marca}</span></p>
            )}
            {producto.color && (
              <p><span className="font-medium text-text-primary">Color:</span> <span className="text-text-secondary">{producto.color}</span></p>
            )}
            {producto.talla && (
              <p><span className="font-medium text-text-primary">Talla:</span> <span className="text-text-secondary">{producto.talla}</span></p>
            )}
            <p><span className="font-medium text-text-primary">Stock:</span> <span className="text-text-secondary">{producto.inventario?.stock_actual || 0} unidades</span></p>
          </div>

          <div className="mt-4">
            <AgregarAlCarrito idProducto={producto.id_producto} stock={producto.inventario?.stock_actual ?? 0} />
          </div>
        </div>
      </div>
    </main>
  );
}
