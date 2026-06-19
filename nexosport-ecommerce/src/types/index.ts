export type Rol = "administrador" | "vendedor" | "cliente";

export type PedidoEstado =
  | "pendiente"
  | "confirmado"
  | "en_preparacion"
  | "en_transito"
  | "entregado"
  | "cancelado";

export interface JwtPayload {
  sub: number;
  rol: number;
  email: string;
}

export interface AuthUser {
  id: number;
  email: string;
  rol: Rol;
  nombre: string;
  apellido: string;
}
