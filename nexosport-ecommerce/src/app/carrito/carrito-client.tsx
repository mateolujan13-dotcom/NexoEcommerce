"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Card, CardContent } from "@/components/ui/card";
import { Separator } from "@/components/ui/separator";

interface CartItem {
  id_item: number;
  id_producto: number;
  cantidad: number;
  precio_unitario: number;
  producto: {
    nombre: string;
    precio_base: number;
    imagen_url: string | null;
    inventario: { stock_actual: number } | null;
  };
}

interface Props {
  items: CartItem[];
}

export function CarritoClient({ items: initialItems }: Props) {
  const [items, setItems] = useState(initialItems);
  const [loading, setLoading] = useState<number | null>(null);
  const router = useRouter();

  const subtotal = items.reduce(
    (sum, i) => sum + i.precio_unitario * i.cantidad,
    0
  );

  const updateCantidad = async (id: number, cantidad: number) => {
    setLoading(id);
    const res = await fetch(`/api/carrito/item/${id}`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ cantidad }),
    });
    if (res.ok) {
      setItems((prev) =>
        prev.map((i) =>
          i.id_item === id ? { ...i, cantidad } : i
        )
      );
    }
    setLoading(null);
  };

  const removeItem = async (id: number) => {
    setLoading(id);
    const res = await fetch(`/api/carrito/item/${id}`, {
      method: "DELETE",
    });
    if (res.ok) {
      setItems((prev) => prev.filter((i) => i.id_item !== id));
    }
    setLoading(null);
  };

  if (items.length === 0) {
    return (
      <div className="text-center py-12">
        <p className="text-gray-500 mb-4">Tu carrito está vacío</p>
        <Link href="/productos">
          <Button>Ver productos</Button>
        </Link>
      </div>
    );
  }

  return (
    <div className="grid md:grid-cols-3 gap-8">
      <div className="md:col-span-2 space-y-4">
        {items.map((item) => (
          <Card key={item.id_item}>
            <CardContent className="flex items-center gap-4 p-4">
              <div className="w-20 h-20 bg-gray-100 rounded flex items-center justify-center shrink-0">
                {item.producto.imagen_url ? (
                  <img
                    src={item.producto.imagen_url}
                    alt={item.producto.nombre}
                    className="w-full h-full object-cover rounded"
                  />
                ) : (
                  <span className="text-gray-400 text-xs">Sin img</span>
                )}
              </div>
              <div className="flex-1 min-w-0">
                <Link
                  href={`/productos/${item.id_producto}`}
                  className="font-semibold hover:text-blue-600 transition"
                >
                  {item.producto.nombre}
                </Link>
                <p className="text-sm text-gray-500">
                  ${item.precio_unitario.toLocaleString("es-AR")} c/u
                </p>
              </div>
              <div className="flex items-center gap-2">
                <Input
                  type="number"
                  min={1}
                  max={item.producto.inventario?.stock_actual ?? 99}
                  value={item.cantidad}
                  onChange={(e) =>
                    updateCantidad(
                      item.id_item,
                      Number(e.target.value)
                    )
                  }
                  className="w-16"
                  disabled={loading === item.id_item}
                />
                <p className="font-semibold w-20 text-right">
                  ${(item.precio_unitario * item.cantidad).toLocaleString("es-AR")}
                </p>
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={() => removeItem(item.id_item)}
                  disabled={loading === item.id_item}
                >
                  ✕
                </Button>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>

      <div>
        <Card>
          <CardContent className="p-4 space-y-4">
            <h2 className="font-bold text-lg">Resumen</h2>
            <Separator />
            <div className="flex justify-between">
              <span>Subtotal</span>
              <span className="font-bold">
                ${subtotal.toLocaleString("es-AR")}
              </span>
            </div>
            <Link href="/checkout">
              <Button className="w-full">Ir a pagar</Button>
            </Link>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
