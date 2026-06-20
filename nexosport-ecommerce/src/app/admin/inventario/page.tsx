"use client";

import { useQuery } from "@tanstack/react-query";
import { DataGrid, type GridColDef } from "@mui/x-data-grid";
import { Badge } from "@/components/ui/badge";
import { Box } from "@mui/material";

async function fetchInventario() {
  const res = await fetch("/api/admin/inventario");
  if (!res.ok) throw new Error("Error al obtener inventario");
  return res.json();
}

const columns: GridColDef[] = [
  { field: "id_inventario", headerName: "ID", width: 70 },
  {
    field: "producto",
    headerName: "Producto",
    flex: 1,
    valueGetter: (_value, row) => row.productos?.nombre ?? "-",
  },
  {
    field: "stock_actual",
    headerName: "Stock actual",
    width: 120,
    renderCell: (params) => {
      const min = params.row.stock_minimo ?? 5;
      const actual = params.value;
      return (
        <Badge variant={actual < min ? "destructive" : "default"}>
          {actual}
        </Badge>
      );
    },
  },
  { field: "stock_minimo", headerName: "Stock mínimo", width: 120 },
  { field: "ubicacion", headerName: "Ubicación", width: 130 },
];

export default function AdminInventarioPage() {
  const { data, isLoading } = useQuery({
    queryKey: ["admin-inventario"],
    queryFn: fetchInventario,
  });

  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-bold">Inventario</h1>
      <Box sx={{ height: 600, width: "100%" }}>
        <DataGrid
          rows={data?.inventario ?? []}
          columns={columns}
          getRowId={(row) => row.id_inventario}
          loading={isLoading}
          pageSizeOptions={[10, 25, 50]}
          disableRowSelectionOnClick
        />
      </Box>
    </div>
  );
}
