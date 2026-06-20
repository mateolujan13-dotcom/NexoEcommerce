import Link from "next/link";
import { prisma } from "@/lib/prisma";

export default async function Home() {
  const [productos, categorias] = await Promise.all([
    prisma.productos.findMany({
      where: {
        estado: "activo",
        inventario: { stock_actual: { gt: 0 } },
      },
      select: {
        id_producto: true,
        nombre: true,
        precio_base: true,
        imagen_url: true,
        categorias: { select: { nombre: true } },
        inventario: { select: { stock_actual: true } },
      },
      take: 8,
      orderBy: { nombre: "asc" },
    }),
    prisma.categorias.findMany({
      where: { activo: true },
      take: 6,
      orderBy: { nombre: "asc" },
    }),
  ]);

  return (
    <div>
      {/* Hero Section */}
      <section className="relative bg-gradient-to-br from-blue-600 to-blue-800 text-white overflow-hidden">
        <div className="absolute inset-0 opacity-10" style={{ backgroundImage: "radial-gradient(circle at 2px 2px, white 1px, transparent 0)", backgroundSize: "32px 32px" }}></div>
        <div className="absolute top-[-20%] right-[-10%] w-96 h-96 bg-white opacity-5 rounded-full blur-3xl"></div>
        <div className="absolute bottom-[-20%] left-[-10%] w-80 h-80 bg-primary-fixed-dim opacity-20 rounded-full blur-3xl"></div>
        <div className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop py-20 md:py-32 relative z-10 flex flex-col md:flex-row items-center gap-12">
          <div className="flex-1 text-center md:text-left">
            <span className="inline-block py-1 px-3 rounded-full bg-white/10 border border-white/20 text-white font-label-sm text-label-sm uppercase tracking-wider mb-6">
              La mejor calidad en equipamiento
            </span>
            <h1 className="font-display-lg-mobile md:font-display-lg text-display-lg-mobile md:text-display-lg text-white mb-6">
              NexoSport
            </h1>
            <p className="font-body-lg text-body-lg text-primary-fixed-dim mb-10 max-w-2xl mx-auto md:mx-0">
              Todo para tu deporte favorito. Descubrí nuestra amplia gama de productos de alta performance para llevar tu rendimiento al siguiente nivel.
            </p>
            <div className="flex flex-col sm:flex-row gap-4 justify-center md:justify-start">
              <Link href="/productos" className="bg-surface-container-lowest text-primary font-label-md text-label-md px-8 py-4 rounded-lg hover:bg-surface-bright transition-colors shadow-lg flex items-center justify-center gap-2 group">
                Ver catálogo
                <span className="material-symbols-outlined group-hover:translate-x-1 transition-transform">arrow_forward</span>
              </Link>
              <Link href="/productos" className="bg-transparent border border-white/30 text-white font-label-md text-label-md px-8 py-4 rounded-lg hover:bg-white/10 transition-colors flex items-center justify-center gap-2">
                Ofertas del mes
              </Link>
            </div>
          </div>
          <div className="flex-1 w-full relative h-[400px] md:h-[500px] hidden md:block">
            <div className="absolute top-0 right-0 w-2/3 h-4/5 rounded-2xl overflow-hidden shadow-2xl z-20 border-4 border-white/10">
              <div className="w-full h-full bg-gradient-to-br from-blue-400 to-blue-600 flex items-center justify-center text-white/30">
                <span className="material-symbols-outlined text-[120px]">directions_run</span>
              </div>
            </div>
            <div className="absolute bottom-0 left-0 w-1/2 h-2/3 rounded-2xl overflow-hidden shadow-xl z-30 border-4 border-white/10">
              <div className="w-full h-full bg-gradient-to-tr from-blue-500 to-blue-700 flex items-center justify-center text-white/30">
                <span className="material-symbols-outlined text-[80px]">sports_soccer</span>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Productos Destacados */}
      <section className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop py-stack-lg md:py-24">
        <div className="flex flex-col md:flex-row justify-between items-end mb-10 gap-4">
          <div>
            <h2 className="font-headline-lg-mobile md:font-headline-lg text-headline-lg-mobile md:text-headline-lg text-on-surface mb-2">Productos Destacados</h2>
            <p className="font-body-md text-body-md text-on-surface-variant">La mejor selección para tu entrenamiento diario.</p>
          </div>
          <Link href="/productos" className="text-primary font-label-md text-label-md flex items-center gap-1 hover:underline">
            Ver todos los productos <span className="material-symbols-outlined text-sm">chevron_right</span>
          </Link>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
          {productos.slice(0, 4).map((p: any) => (
            <Link key={p.id_producto} href={`/productos/${p.id_producto}`}>
              <article className="bg-surface-card rounded-xl border border-border-subtle overflow-hidden flex flex-col ambient-shadow ambient-shadow-hover transition-all duration-300 cursor-pointer group h-full">
                <div className="relative h-64 bg-surface-container-low overflow-hidden">
                  {p.imagen_url ? (
                    <img src={p.imagen_url} alt={p.nombre} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" />
                  ) : (
                    <div className="w-full h-full flex items-center justify-center text-outline-variant">
                      <span className="material-symbols-outlined text-[64px]">inventory_2</span>
                    </div>
                  )}
                  <div className="absolute top-3 left-3 bg-surface-container-lowest border border-outline-variant px-2 py-1 rounded text-label-sm font-label-sm text-on-surface flex items-center gap-1 shadow-sm">
                    <span className="material-symbols-outlined text-[16px]">lens</span>
                    {p.categorias?.nombre || "General"}
                  </div>
                </div>
                <div className="p-4 flex flex-col flex-grow">
                  <h3 className="font-headline-md text-headline-md text-on-surface text-lg mb-1 line-clamp-2">{p.nombre}</h3>
                  <div className="mt-auto flex items-end justify-between pt-4 border-t border-border-subtle">
                    <span className="font-headline-md text-headline-md text-primary">
                      ${Number(p.precio_base).toLocaleString("es-AR")}
                    </span>
                    <span className="bg-primary text-on-primary p-2 rounded-lg hover:bg-on-primary-fixed-variant transition-colors shadow-sm">
                      <span className="material-symbols-outlined">add_shopping_cart</span>
                    </span>
                  </div>
                </div>
              </article>
            </Link>
          ))}
        </div>
      </section>

      {/* Categorías Populares */}
      <section className="bg-surface-container-low py-stack-lg md:py-24 border-y border-outline-variant">
        <div className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop">
          <h2 className="font-headline-lg-mobile md:font-headline-lg text-headline-lg-mobile md:text-headline-lg text-on-surface mb-8 text-center">Categorías Populares</h2>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6 auto-rows-[250px]">
            {categorias.slice(0, 4).map((cat: any, i: number) => (
              <Link
                key={cat.id_categoria}
                href={`/productos?categoria=${cat.id_categoria}`}
                className={`${i === 0 || i === 3 ? "md:col-span-2" : ""} relative rounded-2xl overflow-hidden group cursor-pointer border border-border-subtle bg-surface-container-highest`}
              >
                <div className="absolute inset-0 bg-primary/20 mix-blend-multiply z-10 group-hover:bg-primary/10 transition-colors"></div>
                <div className="w-full h-full bg-gradient-to-br from-blue-100 to-blue-200 flex items-center justify-center">
                  <span className="material-symbols-outlined text-[80px] text-primary/40">category</span>
                </div>
                <div className="absolute bottom-0 left-0 p-6 z-20 bg-gradient-to-t from-black/80 to-transparent w-full">
                  <h3 className="text-white font-headline-lg text-headline-lg mb-1">{cat.nombre}</h3>
                </div>
              </Link>
            ))}
          </div>
        </div>
      </section>
    </div>
  );
}
