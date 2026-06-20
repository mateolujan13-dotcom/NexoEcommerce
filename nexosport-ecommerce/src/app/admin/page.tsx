import { getAuthUser } from "@/lib/auth";
import { prisma } from "@/lib/prisma";
import { redirect } from "next/navigation";

export default async function AdminDashboard() {
  const user = await getAuthUser();
  if (!user || user.rol !== "administrador") redirect("/");

  const [totalProductos, totalPedidos, totalClientes, pedidosRecientes] =
    await Promise.all([
      prisma.productos.count({ where: { estado: "activo" } }),
      prisma.pedidos.count(),
      prisma.clientes.count(),
      prisma.pedidos.findMany({
        take: 5,
        orderBy: { fecha: "desc" },
        select: {
          id_pedido: true,
          numero_pedido: true,
          estado: true,
          total: true,
          fecha: true,
        },
      }),
    ]);

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <span className="material-symbols-outlined text-primary">dashboard</span>
        <h1 className="font-headline-lg text-headline-lg text-on-surface">Dashboard</h1>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="bg-surface-card border border-border-subtle rounded-xl p-6 shadow-sm">
          <div className="flex items-center gap-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-primary-container/20 flex items-center justify-center text-primary">
              <span className="material-symbols-outlined">inventory_2</span>
            </div>
            <p className="font-label-sm text-label-sm text-text-muted">Productos activos</p>
          </div>
          <p className="font-display-lg-mobile text-display-lg-mobile text-text-primary">{totalProductos}</p>
        </div>
        <div className="bg-surface-card border border-border-subtle rounded-xl p-6 shadow-sm">
          <div className="flex items-center gap-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-secondary-container/20 flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined">shopping_cart</span>
            </div>
            <p className="font-label-sm text-label-sm text-text-muted">Pedidos totales</p>
          </div>
          <p className="font-display-lg-mobile text-display-lg-mobile text-text-primary">{totalPedidos}</p>
        </div>
        <div className="bg-surface-card border border-border-subtle rounded-xl p-6 shadow-sm">
          <div className="flex items-center gap-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-tertiary-fixed/20 flex items-center justify-center text-tertiary">
              <span className="material-symbols-outlined">group</span>
            </div>
            <p className="font-label-sm text-label-sm text-text-muted">Clientes</p>
          </div>
          <p className="font-display-lg-mobile text-display-lg-mobile text-text-primary">{totalClientes}</p>
        </div>
      </div>

      <div>
        <h2 className="font-headline-md text-headline-md text-on-surface mb-4">Pedidos recientes</h2>
        <div className="bg-surface-card border border-border-subtle rounded-xl shadow-sm overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-surface-container-low border-b border-border-subtle">
                  <th className="py-3 px-4 font-label-sm text-label-sm text-text-muted uppercase tracking-wider">N° Pedido</th>
                  <th className="py-3 px-4 font-label-sm text-label-sm text-text-muted uppercase tracking-wider">Estado</th>
                  <th className="py-3 px-4 font-label-sm text-label-sm text-text-muted uppercase tracking-wider text-right">Total</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-border-subtle">
                {pedidosRecientes.map((p: any) => (
                  <tr key={p.id_pedido} className="hover:bg-surface-bright transition-colors">
                    <td className="py-3 px-4 font-body-sm text-body-sm font-medium text-text-primary">{p.numero_pedido}</td>
                    <td className="py-3 px-4">
                      <span className="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium bg-surface-container-low text-text-secondary capitalize">
                        {p.estado}
                      </span>
                    </td>
                    <td className="py-3 px-4 font-body-sm text-body-sm font-bold text-text-primary text-right">${Number(p.total).toLocaleString("es-AR")}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
