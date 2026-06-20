import { getAuthUser } from "@/lib/auth";
import { prisma } from "@/lib/prisma";
import { redirect } from "next/navigation";

export default async function VendedorDashboard() {
  const user = await getAuthUser();
  if (!user || user.rol !== "vendedor") redirect("/");

  const vendedor = await prisma.vendedores.findUnique({
    where: { id_vendedor: user.id },
  });

  const totalVentas = vendedor
    ? await prisma.pedidos.count({
        where: { id_vendedor: vendedor.id_vendedor },
      })
    : 0;

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <span className="material-symbols-outlined text-primary">analytics</span>
        <h1 className="font-headline-lg text-headline-lg text-on-surface">Dashboard Vendedor</h1>
      </div>
      <p className="font-body-md text-body-md text-text-secondary">
        Bienvenido, {user.nombre} {user.apellido}
      </p>
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="bg-surface-card border border-border-subtle rounded-xl p-6 shadow-sm">
          <div className="flex items-center gap-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-secondary-container/20 flex items-center justify-center text-secondary">
              <span className="material-symbols-outlined">point_of_sale</span>
            </div>
            <p className="font-label-sm text-label-sm text-text-muted">Ventas realizadas</p>
          </div>
          <p className="font-display-lg-mobile text-display-lg-mobile text-text-primary">{totalVentas}</p>
        </div>
      </div>
    </div>
  );
}
