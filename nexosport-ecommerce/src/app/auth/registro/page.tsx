"use client";

import { useState, FormEvent } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { sileo } from "sileo";

export default function RegistroPage() {
  const router = useRouter();
  const [form, setForm] = useState({
    nombre: "",
    apellido: "",
    email: "",
    password: "",
    telefono: "",
    direccion: "",
  });
  const [loading, setLoading] = useState(false);

  function updateField(field: string, value: string) {
    setForm((prev) => ({ ...prev, [field]: value }));
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setLoading(true);

    try {
      const res = await fetch("/api/auth/registro", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(form),
      });

      const data = await res.json();

      if (!res.ok) {
        sileo.error({
          title: "Error al registrarse",
          description: data.error || "Intentá de nuevo",
        });
        return;
      }

      sileo.success({ title: "Cuenta creada", description: "¡Bienvenido a NexoSport!" });
      router.push("/productos");
      router.refresh();
    } catch {
      sileo.error({ title: "Error de conexión" });
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="flex-grow flex items-center justify-center p-margin-mobile md:p-margin-desktop pt-24 bg-gradient-to-br from-primary-container to-on-primary-fixed-variant relative overflow-hidden min-h-[calc(100vh-4rem)]">
      <div className="absolute inset-0 opacity-10 bg-[radial-gradient(#ffffff_1px,transparent_1px)]" style={{ backgroundSize: "20px 20px" }}></div>
      <div className="w-full max-w-lg bg-surface-container-lowest rounded-xl shadow-xl p-8 relative z-10 border border-border-subtle/50">
        <div className="text-center mb-8">
          <h1 className="font-headline-md text-headline-md text-on-surface">Crear Cuenta</h1>
          <p className="font-body-sm text-body-sm text-on-surface-variant mt-2">Unite a la comunidad de alto rendimiento.</p>
        </div>
        <form onSubmit={handleSubmit} className="space-y-5">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
            <div>
              <label className="block font-label-md text-label-md text-on-surface mb-1" htmlFor="nombre">Nombre</label>
              <input
                className="w-full bg-surface-container-lowest border border-border-subtle rounded-lg px-3 py-2 text-body-md font-body-md text-on-surface placeholder:text-text-muted focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
                id="nombre"
                placeholder="Ej. Juan"
                type="text"
                value={form.nombre}
                onChange={(e) => updateField("nombre", e.target.value)}
                required
              />
            </div>
            <div>
              <label className="block font-label-md text-label-md text-on-surface mb-1" htmlFor="apellido">Apellido</label>
              <input
                className="w-full bg-surface-container-lowest border border-border-subtle rounded-lg px-3 py-2 text-body-md font-body-md text-on-surface placeholder:text-text-muted focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
                id="apellido"
                placeholder="Ej. Pérez"
                type="text"
                value={form.apellido}
                onChange={(e) => updateField("apellido", e.target.value)}
                required
              />
            </div>
          </div>
          <div>
            <label className="block font-label-md text-label-md text-on-surface mb-1" htmlFor="email">Correo electrónico</label>
            <input
              className="w-full bg-surface-container-lowest border border-border-subtle rounded-lg px-3 py-2 text-body-md font-body-md text-on-surface focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
              id="email"
              type="email"
              value={form.email}
              onChange={(e) => updateField("email", e.target.value)}
              required
            />
          </div>
          <div>
            <label className="block font-label-md text-label-md text-on-surface mb-1" htmlFor="password">Contraseña</label>
            <input
              className="w-full bg-surface-container-lowest border border-border-subtle rounded-lg px-3 py-2 text-body-md font-body-md text-on-surface placeholder:text-text-muted focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
              id="password"
              placeholder="Mínimo 8 caracteres"
              type="password"
              value={form.password}
              onChange={(e) => updateField("password", e.target.value)}
              minLength={6}
              required
            />
          </div>
          <div>
            <label className="block font-label-md text-label-md text-on-surface mb-1" htmlFor="telefono">Teléfono (opcional)</label>
            <input
              className="w-full bg-surface-container-lowest border border-border-subtle rounded-lg px-3 py-2 text-body-md font-body-md text-on-surface placeholder:text-text-muted focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
              id="telefono"
              type="text"
              value={form.telefono}
              onChange={(e) => updateField("telefono", e.target.value)}
            />
          </div>
          <div>
            <label className="block font-label-md text-label-md text-on-surface mb-1" htmlFor="direccion">Dirección (opcional)</label>
            <input
              className="w-full bg-surface-container-lowest border border-border-subtle rounded-lg px-3 py-2 text-body-md font-body-md text-on-surface placeholder:text-text-muted focus:outline-none focus:ring-1 focus:ring-primary focus:border-primary transition-colors"
              id="direccion"
              type="text"
              value={form.direccion}
              onChange={(e) => updateField("direccion", e.target.value)}
            />
          </div>
          <button
            type="submit"
            disabled={loading}
            className="w-full bg-primary text-on-primary font-label-md text-label-md py-3 rounded-lg hover:bg-on-primary-fixed-variant shadow-md hover:shadow-lg transition-all mt-6 active:scale-[0.98]"
          >
            {loading ? "Creando cuenta..." : "Crear Cuenta"}
          </button>
        </form>
        <div className="mt-6 text-center">
          <p className="font-body-sm text-body-sm text-on-surface-variant">
            ¿Ya tenés cuenta? <Link href="/auth/login" className="text-primary font-bold hover:underline">Iniciá sesión</Link>
          </p>
        </div>
      </div>
    </main>
  );
}
