"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

interface Props {
  idProducto: number;
  stock: number;
}

export function AgregarAlCarrito({ idProducto, stock }: Props) {
  const [cantidad, setCantidad] = useState(1);
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  const handleSubmit = async () => {
    setLoading(true);
    try {
      const res = await fetch("/api/carrito", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ id_producto: idProducto, cantidad }),
      });

      if (res.status === 401) {
        router.push("/login");
        return;
      }

      if (!res.ok) {
        const data = await res.json();
        alert(data.error || "Error al agregar al carrito");
        return;
      }

      router.refresh();
    } finally {
      setLoading(false);
    }
  };

  if (stock === 0) {
    return (
      <Button disabled className="w-full">
        Sin stock
      </Button>
    );
  }

  return (
    <div className="flex items-center gap-3 pt-4">
      <Input
        type="number"
        min={1}
        max={stock}
        value={cantidad}
        onChange={(e) => setCantidad(Number(e.target.value))}
        className="w-20"
      />
      <Button onClick={handleSubmit} disabled={loading} className="flex-1">
        {loading ? "Agregando..." : "Agregar al carrito"}
      </Button>
    </div>
  );
}
