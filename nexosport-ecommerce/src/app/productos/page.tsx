import { prisma } from "@/lib/prisma";
import Link from "next/link";

interface PageProps {
  searchParams: Promise<{ categoria?: string; q?: string }>;
}

async function getProductos(categoria?: string, q?: string) {
  const where: Record<string, unknown> = {
    estado: "activo",
    inventario: { stock_actual: { gt: 0 } },
  };
  if (categoria) where.id_categoria = Number(categoria);
  if (q) where.nombre = { contains: q };

  return prisma.productos.findMany({
    where,
    select: {
      id_producto: true,
      nombre: true,
      precio_base: true,
      imagen_url: true,
      categorias: { select: { nombre: true } },
      inventario: { select: { stock_actual: true } },
    },
    orderBy: { nombre: "asc" },
  });
}

async function getCategorias() {
  return prisma.categorias.findMany({
    where: { activo: true },
    select: { id_categoria: true, nombre: true },
    orderBy: { nombre: "asc" },
  });
}

export default async function ProductosPage({ searchParams }: PageProps) {
  const { categoria, q } = await searchParams;
  const [productos, categorias] = await Promise.all([
    getProductos(categoria, q),
    getCategorias(),
  ]);

  return (
    <main className="flex-grow pt-24 pb-16 px-margin-mobile md:px-margin-desktop max-w-container-max mx-auto w-full min-h-screen">
      <div className="mb-stack-lg">
        <h1 className="text-headline-lg-mobile md:text-headline-lg font-headline-lg-mobile md:font-headline-lg text-on-background mb-stack-md">Productos</h1>
        <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-stack-md">
          <div className="flex flex-wrap gap-2 overflow-x-auto pb-2 w-full md:w-auto hide-scrollbar">
            <Link
              href="/productos"
              className={`px-4 py-2 rounded-full font-label-md text-label-md whitespace-nowrap shadow-sm transition-all ${!categoria ? "bg-primary-container text-on-primary-container" : "bg-surface-card border border-outline-variant text-on-surface-variant hover:bg-surface-container-low"}`}
            >
              Todas
            </Link>
            {categorias.map((cat: any) => (
              <Link
                key={cat.id_categoria}
                href={`/productos?categoria=${cat.id_categoria}`}
                className={`px-4 py-2 rounded-full font-label-md text-label-md whitespace-nowrap transition-all ${Number(categoria) === cat.id_categoria ? "bg-primary-container text-on-primary-container shadow-sm" : "bg-surface-card border border-outline-variant text-on-surface-variant hover:bg-surface-container-low"}`}
              >
                {cat.nombre}
              </Link>
            ))}
          </div>
        </div>
      </div>

      {productos.length === 0 ? (
        <div className="text-center py-20">
          <span className="material-symbols-outlined text-[64px] text-outline-variant mb-4">inventory_2</span>
          <p className="font-body-md text-body-md text-text-muted">No se encontraron productos.</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-gutter">
          {productos.map((p: any) => (
            <Link key={p.id_producto} href={`/productos/${p.id_producto}`}>
              <article className="bg-surface-card rounded-xl border border-outline-variant shadow-sm hover:shadow-md transition-shadow flex flex-col overflow-hidden group h-full">
                <div className="relative aspect-square bg-surface-container-low overflow-hidden">
                  {p.imagen_url ? (
                    <img src={p.imagen_url} alt={p.nombre} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" />
                  ) : (
                    <div className="w-full h-full flex items-center justify-center text-outline-variant">
                      <span className="material-symbols-outlined text-[64px]">inventory_2</span>
                    </div>
                  )}
                  <div className="absolute top-2 left-2 px-2 py-1 bg-primary-fixed text-on-primary-fixed-variant rounded uppercase font-label-sm text-label-sm font-bold shadow-sm">
                    {p.categorias?.nombre || "General"}
                  </div>
                </div>
                <div className="p-4 flex flex-col flex-grow">
                  <h2 className="text-body-md font-body-md text-on-surface font-medium line-clamp-2 mb-1">{p.nombre}</h2>
                  <div className="mt-auto pt-stack-sm flex items-end justify-between">
                    <span className="text-headline-md font-headline-md text-primary font-bold">
                      ${Number(p.precio_base).toLocaleString("es-AR")}
                    </span>
                    <span className="w-10 h-10 rounded-full bg-primary text-on-primary flex items-center justify-center hover:bg-primary-container active:scale-95 transition-all shadow-sm">
                      <span className="material-symbols-outlined">shopping_cart</span>
                    </span>
                  </div>
                </div>
              </article>
            </Link>
          ))}
        </div>
      )}
    </main>
  );
}
