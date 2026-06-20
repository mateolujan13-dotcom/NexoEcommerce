import { getAuthUser } from "@/lib/auth";
import { prisma } from "@/lib/prisma";
import { redirect } from "next/navigation";
import Link from "next/link";

export default async function PedidosPage() {
  const user = await getAuthUser();
  if (!user) redirect("/login");

  const pedidos = await prisma.pedidos.findMany({
    where: { id_cliente: user.id },
    select: {
      id_pedido: true,
      numero_pedido: true,
      fecha: true,
      estado: true,
      total: true,
    },
    orderBy: { fecha: "desc" },
  });

  return (
    <main className="flex-grow w-full bg-gradient-to-br from-blue-600 to-blue-800 relative overflow-hidden flex flex-col min-h-screen pt-16">
      <div className="absolute inset-0 opacity-10" style={{ backgroundImage: "radial-gradient(circle at 2px 2px, white 1px, transparent 0)", backgroundSize: "32px 32px" }}></div>
      <div className="w-full max-w-7xl mx-auto px-6 md:px-12 py-12 relative z-10 flex-grow">
        <header className="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-6">
          <div>
            <h1 className="font-display-lg-mobile md:font-display-lg text-display-lg-mobile md:text-display-lg text-white mb-2">Mis Pedidos</h1>
            <p className="font-body-md text-body-md text-blue-100">Revisá el historial y estado de tus compras.</p>
          </div>
        </header>

        {pedidos.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-20 text-center px-4 bg-surface-card rounded-xl shadow-lg">
            <div className="w-24 h-24 bg-blue-50 rounded-full flex items-center justify-center mb-6 text-primary">
              <span className="material-symbols-outlined" style={{ fontSize: 48 }}>shopping_bag</span>
            </div>
            <h2 className="font-headline-lg text-headline-lg text-on-surface mb-3">No tenés pedidos todavía</h2>
            <p className="font-body-md text-body-md text-text-muted mb-8 max-w-md">Explorá nuestro catálogo de artículos deportivos y comenzá tu entrenamiento hoy mismo.</p>
            <Link href="/productos" className="bg-primary hover:bg-surface-tint text-white font-label-md text-label-md py-3 px-8 rounded-lg transition-colors flex items-center gap-2 shadow-md">
              <span className="material-symbols-outlined" style={{ fontSize: 20 }}>storefront</span>
              Ver catálogo
            </Link>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            {pedidos.map((p: any) => {
              const estadoColor = p.estado === "entregado" ? "bg-[#dcfce7] text-[#166534]" :
                p.estado === "en_transito" ? "bg-[#dbeafe] text-[#1e40af]" :
                p.estado === "cancelado" ? "bg-error-container text-on-error-container" :
                "bg-[#fef9c3] text-[#854d0e]";
              const topBarColor = p.estado === "entregado" ? "bg-green-500" :
                p.estado === "en_transito" ? "bg-blue-500" :
                p.estado === "cancelado" ? "bg-red-500" :
                "bg-yellow-400";

              return (
                <Link key={p.id_pedido} href={`/pedidos/${p.id_pedido}`}>
                  <article className="bg-surface-card rounded-xl shadow-lg border-0 p-8 flex flex-col gap-6 hover:shadow-xl hover:-translate-y-1 transition-all duration-200 relative overflow-hidden h-full">
                    <div className={`absolute top-0 left-0 w-full h-1.5 ${topBarColor}`}></div>
                    <div className="flex justify-between items-start">
                      <div>
                        <span className="font-label-sm text-label-sm text-text-muted uppercase tracking-wider block mb-1">Pedido</span>
                        <h3 className="font-headline-lg text-headline-lg text-on-surface">{p.numero_pedido}</h3>
                      </div>
                      <span className={`${estadoColor} font-label-sm text-label-sm px-3 py-1.5 rounded-full uppercase tracking-wide flex items-center gap-1.5`}>
                        <span className="material-symbols-outlined" style={{ fontSize: 16 }}>
                          {p.estado === "entregado" ? "check_circle" : p.estado === "en_transito" ? "local_shipping" : "pending_actions"}
                        </span>
                        {p.estado === "en_transito" ? "En tránsito" : p.estado}
                      </span>
                    </div>
                    <div className="grid grid-cols-2 gap-6 py-5 border-y border-border-subtle">
                      <div>
                        <span className="font-label-sm text-label-sm text-text-muted block mb-2">Fecha</span>
                        <span className="font-body-md text-body-md text-text-primary font-medium">
                          {p.fecha ? new Date(p.fecha).toLocaleDateString("es-AR") : "-"}
                        </span>
                      </div>
                      <div>
                        <span className="font-label-sm text-label-sm text-text-muted block mb-2">Total</span>
                        <span className="font-label-md text-label-md text-primary text-lg">$ {Number(p.total).toLocaleString("es-AR")}</span>
                      </div>
                    </div>
                    <div className="mt-auto pt-4">
                      <div className="w-full bg-surface-container-lowest border border-outline-variant text-text-secondary hover:bg-surface-container hover:text-primary font-label-md text-label-md py-3 px-4 rounded-lg transition-colors flex items-center justify-center gap-2">
                        Ver Detalle
                        <span className="material-symbols-outlined text-[18px]">arrow_forward</span>
                      </div>
                    </div>
                  </article>
                </Link>
              );
            })}
          </div>
        )}
      </div>
    </main>
  );
}
