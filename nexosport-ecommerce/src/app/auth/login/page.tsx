"use client";

import { useState, FormEvent } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { sileo } from "sileo";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setLoading(true);

    try {
      const res = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password }),
      });

      const data = await res.json();

      if (!res.ok) {
        sileo.error({
          title: "Error al iniciar sesión",
          description: data.error || "Verificá tus credenciales",
        });
        return;
      }

      sileo.success({ title: `¡Bienvenido, ${data.user.nombre}!` });
      router.push("/productos");
      router.refresh();
    } catch {
      sileo.error({ title: "Error de conexión" });
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="flex-grow flex items-center justify-center p-margin-mobile md:p-margin-desktop pt-24 bg-background min-h-[calc(100vh-4rem)]">
      <div className="w-full max-w-md bg-surface-card rounded-xl shadow-sm border border-border-subtle overflow-hidden">
        <div className="p-8">
          <div className="text-center mb-8">
            <h1 className="text-text-primary font-headline-lg text-headline-lg mb-2">Iniciar Sesión</h1>
            <p className="text-text-secondary font-body-sm text-body-sm">Ingresá tus credenciales para acceder a tu cuenta</p>
          </div>
          <form onSubmit={handleSubmit} className="space-y-stack-md">
            <div className="space-y-stack-sm">
              <label className="block font-label-md text-label-md text-text-primary" htmlFor="email">Correo electrónico</label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                  <span className="material-symbols-outlined text-text-muted text-lg">mail</span>
                </div>
                <input
                  className="block w-full pl-10 pr-3 py-2 border border-border-subtle rounded-lg focus:ring-1 focus:ring-primary-container focus:border-primary-container bg-surface-card text-text-primary font-body-sm text-body-sm"
                  id="email"
                  name="email"
                  placeholder="ejemplo@correo.com"
                  required
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                />
              </div>
            </div>
            <div className="space-y-stack-sm">
              <div className="flex items-center justify-between">
                <label className="block font-label-md text-label-md text-text-primary" htmlFor="password">Contraseña</label>
                <a className="font-label-sm text-label-sm text-primary-container hover:text-primary transition-colors" href="#">¿Olvidaste tu contraseña?</a>
              </div>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                  <span className="material-symbols-outlined text-text-muted text-lg">lock</span>
                </div>
                <input
                  className="block w-full pl-10 pr-3 py-2 border border-border-subtle rounded-lg focus:ring-1 focus:ring-primary-container focus:border-primary-container bg-surface-card text-text-primary font-body-sm text-body-sm"
                  id="password"
                  name="password"
                  placeholder="••••••••"
                  required
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                />
              </div>
            </div>
            <div className="pt-2">
              <button
                type="submit"
                disabled={loading}
                className="w-full flex justify-center py-2.5 px-4 border border-transparent rounded-lg shadow-sm font-label-md text-label-md text-on-primary bg-primary-container hover:bg-primary transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary-container"
              >
                {loading ? "Ingresando..." : "Ingresar"}
              </button>
            </div>
          </form>
        </div>
        <div className="bg-surface-container-low px-8 py-4 border-t border-border-subtle text-center">
          <p className="font-body-sm text-body-sm text-text-secondary">
            ¿No tenés cuenta? <Link href="/auth/registro" className="font-label-md text-label-md text-primary-container hover:text-primary transition-colors">Registrate</Link>
          </p>
        </div>
      </div>
    </main>
  );
}
