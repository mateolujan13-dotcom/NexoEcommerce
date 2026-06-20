"use client";

import { useQuery } from "@tanstack/react-query";
import { DataGrid, type GridColDef } from "@mui/x-data-grid";
import { Box } from "@mui/material";

async function fetchVentas() {
  const res = await fetch("/api/vendedor/ventas");
  if (!res.ok) throw new Error("Error al obtener ventas");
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
  { field: "estado", headerName: "Estado", width: 130 },
  {
    field: "fecha",
    headerName: "Fecha",
    width: 130,
    valueFormatter: (value: string) =>
      value ? new Date(value).toLocaleDateString("es-AR") : "-",
  },
];

export default function VendedorVentasPage() {
  const { data, isLoading } = useQuery({
    queryKey: ["vendedor-ventas"],
    queryFn: fetchVentas,
  });

  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-bold">Mis ventas</h1>
      <Box sx={{ height: 600, width: "100%" }}>
        <DataGrid
          rows={data?.ventas ?? []}
          columns={columns}
          getRowId={(row) => row.id_pedido}
          loading={isLoading}
          pageSizeOptions={[10, 25, 50]}
          disableRowSelectionOnClick
        />
      </Box>
    </div>
  );
}
