"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { useQuery } from "@tanstack/react-query";

async function fetchCarrito() {
  const res = await fetch("/api/carrito");
  if (!res.ok) throw new Error("Error al obtener carrito");
  return res.json();
}

export default function CheckoutPage() {
  const router = useRouter();
  const [direccion, setDireccion] = useState("");
  const [loading, setLoading] = useState(false);

  const { data, isLoading } = useQuery({
    queryKey: ["carrito"],
    queryFn: fetchCarrito,
  });

  if (isLoading) return <div className="flex items-center justify-center min-h-[60vh]"><p className="text-text-muted font-body-md">Cargando resumen...</p></div>;

  if (!data?.items?.length) {
    return (
      <div className="flex flex-col items-center justify-center min-h-[60vh] gap-4">
        <span className="material-symbols-outlined text-[64px] text-outline-variant">shopping_cart</span>
        <p className="text-text-muted font-body-md">Tu carrito está vacío</p>
        <button onClick={() => router.push("/productos")} className="bg-primary text-on-primary font-label-md text-label-md px-6 py-3 rounded-lg hover:bg-on-primary-fixed-variant transition-colors shadow-sm">Ver productos</button>
      </div>
    );
  }

  const subtotal = data.items.reduce(
    (sum: number, i: { precio_unitario: number; cantidad: number }) =>
      sum + i.precio_unitario * i.cantidad,
    0
  );

  const handleSubmit = async () => {
    if (!direccion.trim()) return;
    setLoading(true);

    try {
      const res = await fetch("/api/checkout", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          metodo_envio: "domicilio",
          direccion_envio: direccion,
        }),
      });

      if (!res.ok) {
        const err = await res.json();
        alert(err.error || "Error al procesar checkout");
        return;
      }

      const { init_point } = await res.json();
      window.location.href = init_point;
    } catch {
      alert("Error al procesar checkout");
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="flex-grow pt-24 pb-stack-lg bg-gradient-to-br from-primary to-on-primary-fixed-variant relative overflow-hidden min-h-screen">
      <div className="absolute inset-0 opacity-10 dot-pattern"></div>
      <div className="max-w-3xl mx-auto px-margin-mobile md:px-margin-desktop relative z-10">
        <div className="mb-stack-md">
          <Link href="/carrito" className="inline-flex items-center gap-2 text-on-primary font-label-md text-label-md hover:underline opacity-90 hover:opacity-100">
            <span className="material-symbols-outlined text-[18px]">arrow_back</span>
            Volver al carrito
          </Link>
        </div>
        
        <div className="bg-surface-card rounded-xl shadow-lg overflow-hidden">
          <div className="bg-gradient-to-r from-primary to-blue-700 px-6 md:px-8 py-6">
            <h1 className="font-headline-lg text-headline-lg text-white">Resumen de Compra</h1>
            <p className="text-blue-100 font-body-sm text-body-sm mt-1">Revisá los detalles antes de pagar</p>
          </div>

          <div className="p-6 md:p-8 space-y-6">
            <div className="space-y-4">
              {data.items.map((item: { id_item: number; cantidad: number; precio_unitario: number; producto: { nombre: string; imagen_url?: string } }) => (
                <div key={item.id_item} className="flex items-center gap-4 py-3 border-b border-border-subtle">
                  <div className="w-16 h-16 rounded-lg bg-surface-container-low flex items-center justify-center overflow-hidden shrink-0">
                    {item.producto.imagen_url ? (
                      <img src={item.producto.imagen_url} alt={item.producto.nombre} className="w-full h-full object-cover" />
                    ) : (
                      <span className="material-symbols-outlined text-outline-variant">inventory_2</span>
                    )}
                  </div>
                  <div className="flex-1">
                    <p className="font-label-md text-label-md text-text-primary">{item.producto.nombre}</p>
                    <p className="font-body-sm text-body-sm text-text-muted">Cant: {item.cantidad}</p>
                  </div>
                  <p className="font-headline-md text-headline-md text-primary">${(item.precio_unitario * item.cantidad).toLocaleString("es-AR")}</p>
                </div>
              ))}
            </div>

            <hr className="border-border-subtle" />

            <div className="space-y-3">
              <h2 className="font-label-md text-label-md text-text-primary">Dirección de envío</h2>
              <input
                className="w-full bg-surface-card border border-border-subtle rounded-lg px-4 py-3 text-body-md font-body-md text-text-primary focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
                placeholder="Calle, número, ciudad, código postal"
                value={direccion}
                onChange={(e) => setDireccion(e.target.value)}
              />
            </div>

            <hr className="border-border-subtle" />

            <div className="flex justify-between items-center">
              <span className="font-headline-md text-headline-md text-text-primary">Total</span>
              <span className="font-display-lg-mobile text-display-lg-mobile text-primary font-bold">${subtotal.toLocaleString("es-AR")}</span>
            </div>

            <button
              onClick={handleSubmit}
              disabled={loading || !direccion.trim()}
              className="w-full bg-primary text-on-primary font-label-md text-label-md py-4 px-6 rounded-lg hover:bg-on-primary-fixed-variant transition-colors flex items-center justify-center gap-2 shadow-md disabled:opacity-50"
            >
              {loading ? (
                <>Procesando...</>
              ) : (
                <>
                  <span className="material-symbols-outlined">lock</span>
                  Pagar con Mercado Pago
                </>
              )}
            </button>

            <p className="text-center text-label-sm text-text-muted flex items-center justify-center gap-1">
              <span className="material-symbols-outlined text-[16px]">lock</span>
              Pago 100% seguro
            </p>
          </div>
        </div>
      </div>
    </main>
  );
}
