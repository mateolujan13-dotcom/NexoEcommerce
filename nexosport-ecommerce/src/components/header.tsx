import Link from "next/link";
import { getAuthUser } from "@/lib/auth";
import { UserMenu } from "./user-menu";

export async function Header() {
  const user = await getAuthUser();

  return (
    <header className="bg-surface-card border-b border-border-subtle shadow-sm fixed top-0 w-full z-50">
      <div className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop flex justify-between items-center h-16">
        <Link href="/" className="font-headline-md text-headline-md font-bold text-primary flex items-center gap-2">
          <span className="material-symbols-outlined text-[28px]" style={{ fontVariationSettings: "'FILL' 1" }}>sports_soccer</span>
          NexoSport
        </Link>

        <nav className="hidden md:flex items-center gap-8">
          <Link href="/productos" className="font-label-md text-label-md text-text-muted hover:text-primary transition-colors">
            Productos
          </Link>
          {user && (
            <Link href="/pedidos" className="font-label-md text-label-md text-text-muted hover:text-primary transition-colors">
              Mis Pedidos
            </Link>
          )}
          <Link href="/carrito" className="font-label-md text-label-md text-text-muted hover:text-primary transition-colors">
            Carrito
          </Link>
        </nav>

        <div className="flex items-center gap-4">
          <div className="hidden md:flex relative">
            <input
              className="bg-surface-container-lowest border border-border-subtle rounded-lg pl-4 pr-10 py-2 focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none w-64 transition-all font-body-sm text-body-sm"
              placeholder="Buscar productos..."
              type="text"
            />
            <span className="material-symbols-outlined absolute right-3 top-2.5 text-text-muted">search</span>
          </div>
          {user ? (
            <>
              <Link href="/carrito" className="text-text-primary hover:bg-surface-container-low p-2 rounded-full transition-colors">
                <span className="material-symbols-outlined">shopping_cart</span>
              </Link>
              <UserMenu nombre={user.nombre} apellido={user.apellido} rol={user.rol} />
            </>
          ) : (
            <div className="flex items-center gap-3">
              <Link href="/auth/login" className="font-label-md text-label-md text-text-muted hover:text-primary transition-colors">
                Ingresar
              </Link>
              <Link href="/auth/registro" className="bg-primary text-on-primary font-label-md text-label-md px-4 py-2 rounded-lg hover:opacity-90 transition-opacity shadow-sm">
                Registrarse
              </Link>
            </div>
          )}
        </div>
      </div>
    </header>
  );
}
