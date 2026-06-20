import { getAuthUser } from "@/lib/auth";
import { redirect } from "next/navigation";
import Link from "next/link";

export default async function VendedorLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const user = await getAuthUser();
  if (!user || user.rol !== "vendedor") redirect("/");

  const links = [
    { href: "/vendedor", label: "Dashboard" },
    { href: "/vendedor/ventas", label: "Mis ventas" },
  ];

  return (
    <div className="flex min-h-[calc(100vh-4rem)]">
      <aside className="w-56 bg-gray-50 border-r p-4 space-y-2 shrink-0">
        <p className="text-sm font-semibold text-gray-500 uppercase tracking-wider mb-4">
          Vendedor
        </p>
        {links.map((link) => (
          <Link
            key={link.href}
            href={link.href}
            className="block px-3 py-2 rounded-md text-sm hover:bg-gray-200 transition"
          >
            {link.label}
          </Link>
        ))}
      </aside>
      <main className="flex-1 p-6">{children}</main>
    </div>
  );
}
