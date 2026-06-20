import Link from "next/link";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";

export default function CheckoutSuccessPage() {
  return (
    <div className="max-w-lg mx-auto px-4 py-16 text-center">
      <Card>
        <CardContent className="p-8 space-y-4">
          <div className="text-5xl">✅</div>
          <h1 className="text-2xl font-bold">¡Pago exitoso!</h1>
          <p className="text-gray-600">
            Tu pedido ha sido registrado. Recibirás un email con los detalles.
          </p>
          <Link href="/pedidos">
            <Button>Ver mis pedidos</Button>
          </Link>
        </CardContent>
      </Card>
    </div>
  );
}
