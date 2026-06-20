import Link from "next/link";

export function Footer() {
  return (
    <footer className="bg-surface-container-highest w-full py-8 mt-stack-lg border-t border-border-subtle">
      <div className="max-w-container-max mx-auto px-margin-mobile md:px-margin-desktop flex flex-col md:flex-row justify-between items-center gap-stack-md">
        <div className="flex flex-col items-center md:items-start">
          <Link href="/" className="font-headline-md text-headline-md font-bold text-text-primary flex items-center gap-2 mb-2">
            <span className="material-symbols-outlined" style={{ fontVariationSettings: "'FILL' 1" }}>sports_soccer</span>
            NexoSport
          </Link>
          <p className="font-body-sm text-body-sm text-text-muted text-center md:text-left">
            Proyecto EGI — ITU Mendoza 2026
          </p>
        </div>
        <nav className="flex flex-wrap justify-center gap-4 md:gap-6">
          <Link href="/about" className="text-text-muted hover:text-primary transition-colors font-body-sm text-body-sm hover:underline">Sobre Nosotros</Link>
          <Link href="/terms" className="text-text-muted hover:text-primary transition-colors font-body-sm text-body-sm hover:underline">Términos y Condiciones</Link>
          <Link href="/privacy" className="text-text-muted hover:text-primary transition-colors font-body-sm text-body-sm hover:underline">Política de Privacidad</Link>
          <Link href="/contact" className="text-text-muted hover:text-primary transition-colors font-body-sm text-body-sm hover:underline">Contacto</Link>
        </nav>
        <div className="text-center md:text-right">
          <p className="font-label-sm text-label-sm text-text-muted">
            &copy; {new Date().getFullYear()} NexoSport. Todos los derechos reservados.
          </p>
        </div>
      </div>
    </footer>
  );
}
