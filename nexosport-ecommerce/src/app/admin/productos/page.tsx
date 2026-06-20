"use client";

import { useQuery } from "@tanstack/react-query";
import { DataGrid, type GridColDef } from "@mui/x-data-grid";
import { Box } from "@mui/material";

async function fetchProductos() {
  const res = await fetch("/api/admin/productos");
  if (!res.ok) throw new Error("Error al obtener productos");
  return res.json();
}

const columns: GridColDef[] = [
  { field: "id_producto", headerName: "ID", width: 70 },
  { field: "nombre", headerName: "Nombre", flex: 1 },
  {
    field: "categorias",
    headerName: "Categoría",
    width: 130,
    valueGetter: (_value, row) => row.categorias?.nombre ?? "-",
  },
  {
    field: "precio_base",
    headerName: "Precio",
    width: 110,
    valueFormatter: (value: number) =>
      `$${Number(value).toLocaleString("es-AR")}`,
  },
  {
    field: "inventario",
    headerName: "Stock",
    width: 80,
    valueGetter: (_value, row) => row.inventario?.stock_actual ?? 0,
  },
  {
    field: "estado",
    headerName: "Estado",
    width: 100,
    renderCell: (params) => (
      <span className={`inline-flex items-center px-2 py-0.5 rounded-full text-xs font-bold uppercase tracking-wide ${params.value === "activo" ? "bg-secondary-container text-on-secondary-container" : "bg-surface-container-low text-text-muted"}`}>
        {params.value}
      </span>
    ),
  },
];

export default function AdminProductosPage() {
  const { data, isLoading } = useQuery({
    queryKey: ["admin-productos"],
    queryFn: fetchProductos,
  });

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-4">
          <span className="material-symbols-outlined text-primary">inventory_2</span>
          <h1 className="font-headline-lg text-headline-lg text-on-surface">Productos</h1>
        </div>
      </div>
      <div className="bg-surface-card border border-border-subtle rounded-xl shadow-sm overflow-hidden">
        <Box sx={{ height: 600, width: "100%" }}>
          <DataGrid
            rows={data?.productos ?? []}
            columns={columns}
            getRowId={(row) => row.id_producto}
            loading={isLoading}
            pageSizeOptions={[10, 25, 50]}
            disableRowSelectionOnClick
          />
        </Box>
      </div>
    </div>
  );
}
