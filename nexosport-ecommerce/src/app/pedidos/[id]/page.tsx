import { getAuthUser } from "@/lib/auth";
import { prisma } from "@/lib/prisma";
import { notFound, redirect } from "next/navigation";
import Link from "next/link";

interface PageProps {
  params: Promise<{ id: string }>;
}

export default async function PedidoDetailPage({ params }: PageProps) {
  const user = await getAuthUser();
  if (!user) redirect("/login");

  const { id } = await params;
  const pedido = await prisma.pedidos.findFirst({
    where: { id_pedido: Number(id), id_cliente: user.id },
    include: {
      detalle_pedido: {
        include: {
          productos: { select: { nombre: true, imagen_url: true } },
        },
      },
      pagos: {
        include: { metodos_pago: { select: { nombre: true } } },
      },
      seguimiento_envios: {
        include: { empresas_transporte: { select: { nombre: true } } },
        orderBy: { fecha_actualizacion: "desc" },
      },
    },
  });

  if (!pedido) notFound();

  const getEstadoBadge = (estado: string) => {
    const styles: Record<string, string> = {
      pendiente: "bg-[#fef9c3] text-[#854d0e]",
      confirmado: "bg-[#dbeafe] text-[#1e40af]",
      en_preparacion: "bg-purple-100 text-purple-800",
      en_transito: "bg-[#dbeafe] text-[#1e40af]",
      entregado: "bg-[#dcfce7] text-[#166534]",
      cancelado: "bg-error-container text-on-error-container",
    };
    return styles[estado] || "bg-surface-container-low text-text-secondary";
  };

  const estado = pedido.estado ?? "";
  const trackingSteps = [
    { label: "Pedido realizado", completed: true },
    { label: "Pago confirmado", completed: estado !== "pendiente" },
    { label: "En preparación", completed: ["en_preparacion", "en_transito", "entregado"].includes(estado) },
    { label: "Enviado", completed: ["en_transito", "entregado"].includes(estado) },
    { label: "Entregado", completed: estado === "entregado" },
  ];

  return (
    <main className="flex-grow pt-16 min-h-screen">
      <div className="bg-gradient-to-br from-primary to-blue-700 dot-pattern pt-12 pb-24 px-margin-mobile md:px-margin-desktop text-on-primary">
        <div className="max-w-container-max mx-auto">
          <div className="flex flex-col md:flex-row justify-between items-start md:items-end gap-stack-md">
            <div>
              <p className="font-body-md text-body-md opacity-80 mb-stack-sm">
                {pedido.fecha ? new Date(pedido.fecha).toLocaleDateString("es-AR", { dateStyle: "long" }) : "-"}
              </p>
              <h1 className="font-display-lg-mobile md:font-display-lg text-display-lg-mobile md:text-display-lg mb-stack-sm">Detalle del Pedido {pedido.numero_pedido}</h1>
            </div>
            <div className={`${getEstadoBadge(estado)} px-4 py-2 rounded-full font-label-md text-label-md inline-flex items-center gap-2 shadow-sm`}>
              {estado === "en_transito" && <span className="w-2 h-2 rounded-full bg-primary animate-pulse"></span>}
              {estado}
            </div>
          </div>
        </div>
      </div>

      <div className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop -mt-16 pb-12">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-gutter">
          <div className="lg:col-span-8 flex flex-col gap-gutter">
            <div className="bg-surface-card rounded-xl shadow-sm border border-border-subtle p-stack-lg">
              <h2 className="font-headline-md text-headline-md mb-stack-md text-on-surface">Artículos del Pedido</h2>
              <div className="overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-border-subtle text-text-muted font-label-sm text-label-sm uppercase tracking-wider">
                      <th className="pb-3 font-medium">Producto</th>
                      <th className="pb-3 font-medium px-4">Cant.</th>
                      <th className="pb-3 font-medium px-4 text-right">Precio</th>
                      <th className="pb-3 font-medium pl-4 text-right">Subtotal</th>
                    </tr>
                  </thead>
                  <tbody className="font-body-sm text-body-sm">
                    {pedido.detalle_pedido.map((item: any) => (
                      <tr key={item.id_detalle} className="border-b border-border-subtle">
                        <td className="py-4">
                          <div className="flex items-center gap-4">
                            <div className="w-16 h-16 rounded-md bg-surface-container-low overflow-hidden flex-shrink-0">
                              {item.productos.imagen_url ? (
                                <img src={item.productos.imagen_url} alt={item.productos.nombre} className="w-full h-full object-cover" />
                              ) : (
                                <div className="w-full h-full flex items-center justify-center text-outline-variant">
                                  <span className="material-symbols-outlined">inventory_2</span>
                                </div>
                              )}
                            </div>
                            <div>
                              <p className="font-medium text-on-surface">{item.productos.nombre}</p>
                            </div>
                          </div>
                        </td>
                        <td className="py-4 px-4 text-center">{item.cantidad}</td>
                        <td className="py-4 px-4 text-right text-text-muted">${Number(item.precio_unitario).toLocaleString("es-AR")}</td>
                        <td className="py-4 pl-4 text-right font-medium text-on-surface">${Number(item.subtotal).toLocaleString("es-AR")}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <div className="mt-stack-md flex flex-col items-end pt-4 space-y-2 font-body-sm text-body-sm">
                <div className="flex justify-between w-full md:w-1/2">
                  <span className="text-text-muted">Subtotal</span>
                  <span>${Number(pedido.subtotal).toLocaleString("es-AR")}</span>
                </div>
                {Number(pedido.descuento) > 0 && (
                  <div className="flex justify-between w-full md:w-1/2 text-green-600">
                    <span className="text-text-muted">Descuento</span>
                    <span>-${Number(pedido.descuento).toLocaleString("es-AR")}</span>
                  </div>
                )}
                <div className="flex justify-between w-full md:w-1/2 pt-4 border-t border-border-subtle mt-4">
                  <span className="font-headline-sm text-headline-sm text-on-surface font-bold">Total</span>
                  <span className="font-headline-sm text-headline-sm text-primary font-bold">${Number(pedido.total).toLocaleString("es-AR")}</span>
                </div>
              </div>
            </div>

            <div className="bg-surface-card rounded-xl shadow-sm border border-border-subtle p-stack-lg">
              <h2 className="font-headline-md text-headline-md mb-stack-md text-on-surface">Información de Envío</h2>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-stack-lg">
                <div>
                  <h3 className="font-label-md text-label-md text-text-muted uppercase mb-stack-sm">Dirección de Entrega</h3>
                  <p className="font-body-md text-body-md text-on-surface">
                    {pedido.direccion_envio || "No especificada"}
                  </p>
                  {pedido.metodo_envio && (
                    <p className="font-body-sm text-body-sm text-text-secondary mt-2">Método: {pedido.metodo_envio}</p>
                  )}
                </div>
                {pedido.seguimiento_envios.length > 0 && (
                  <div>
                    <h3 className="font-label-md text-label-md text-text-muted uppercase mb-stack-sm">Transporte</h3>
                    {pedido.seguimiento_envios.map((s: any) => (
                      <div key={s.id_seguimiento} className="flex items-start gap-3">
                        <span className="material-symbols-outlined text-primary">local_shipping</span>
                        <div>
                          <p className="font-body-md text-body-md text-on-surface font-medium">{s.empresas_transporte?.nombre || "Envío"}</p>
                          <p className="font-body-sm text-body-sm text-text-secondary">{s.estado_envio}</p>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>

          <div className="lg:col-span-4">
            <div className="bg-surface-card rounded-xl shadow-sm border border-border-subtle p-stack-lg sticky top-24">
              <h2 className="font-headline-md text-headline-md mb-stack-md text-on-surface">Seguimiento</h2>
              <div className="relative border-l-2 border-border-subtle ml-3 mt-stack-md space-y-8">
                {trackingSteps.map((step, i) => (
                  <div key={i} className="relative pl-6">
                    <div className={`absolute -left-[9px] top-1 w-4 h-4 rounded-full ring-4 ring-surface-card ${step.completed ? "bg-secondary" : "bg-surface-container-highest"}`}></div>
                    <div className="flex flex-col">
                      <span className={`font-label-md text-label-md ${step.completed ? "text-on-surface font-semibold" : "text-text-muted"}`}>{step.label}</span>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <Link href="/pedidos" className="mt-4 block">
              <div className="w-full bg-surface-card border border-border-subtle text-text-secondary hover:bg-surface-container-low font-label-md text-label-md py-3 px-4 rounded-lg transition-colors text-center">
                Volver a pedidos
              </div>
            </Link>
          </div>
        </div>
      </div>
    </main>
  );
}
