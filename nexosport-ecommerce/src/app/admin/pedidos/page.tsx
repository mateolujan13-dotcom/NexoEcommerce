"use client";

import { useQuery } from "@tanstack/react-query";
import { DataGrid, type GridColDef } from "@mui/x-data-grid";
import { Box } from "@mui/material";

async function fetchPedidos() {
  const res = await fetch("/api/admin/pedidos");
  if (!res.ok) throw new Error("Error al obtener pedidos");
  return res.json();
}

const columns: GridColDef[] = [
  { field: "id_pedido", headerName: "ID", width: 70 },
  { field: "numero_pedido", headerName: "N° Pedido", width: 140 },
  {
    field: "cliente",
    headerName: "Cliente",
    flex: 1,
    valueGetter: (_value, row) => {
      const u = row.clientes?.usuarios;
      return u ? `${u.nombre} ${u.apellido}` : "-";
    },
  },
  {
    field: "total",
    headerName: "Total",
    width: 110,
    valueFormatter: (value: number) =>
      `$${Number(value).toLocaleString("es-AR")}`,
  },
  {
    field: "estado",
    headerName: "Estado",
    width: 130,
    renderCell: (params) => {
      const colors: Record<string, string> = {
        pendiente: "bg-[#fef9c3] text-[#854d0e]",
        confirmado: "bg-[#dbeafe] text-[#1e40af]",
        en_preparacion: "bg-purple-100 text-purple-800",
        en_transito: "bg-[#dbeafe] text-[#1e40af]",
        entregado: "bg-[#dcfce7] text-[#166534]",
        cancelado: "bg-error-container text-on-error-container",
      };
      return (
        <span className={`inline-flex items-center px-2 py-0.5 rounded-full text-xs font-bold uppercase tracking-wide ${colors[params.value ?? "pendiente"] || "bg-surface-container-low text-text-muted"}`}>
          {params.value}
        </span>
      );
    },
  },
  {
    field: "fecha",
    headerName: "Fecha",
    width: 130,
    valueFormatter: (value: string) =>
      value ? new Date(value).toLocaleDateString("es-AR") : "-",
  },
];

export default function AdminPedidosPage() {
  const { data, isLoading } = useQuery({
    queryKey: ["admin-pedidos"],
    queryFn: fetchPedidos,
  });

  return (
    <div className="space-y-4">
      <div className="flex items-center gap-4">
        <span className="material-symbols-outlined text-primary">shopping_cart</span>
        <h1 className="font-headline-lg text-headline-lg text-on-surface">Pedidos</h1>
      </div>
      <div className="bg-surface-card border border-border-subtle rounded-xl shadow-sm overflow-hidden">
        <Box sx={{ height: 600, width: "100%" }}>
          <DataGrid
            rows={data?.pedidos ?? []}
            columns={columns}
            getRowId={(row) => row.id_pedido}
            loading={isLoading}
            pageSizeOptions={[10, 25, 50]}
            disableRowSelectionOnClick
          />
        </Box>
      </div>
    </div>
  );
}
