import Link from "next/link";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";

export default function CheckoutFailurePage() {
  return (
    <div className="max-w-lg mx-auto px-4 py-16 text-center">
      <Card>
        <CardContent className="p-8 space-y-4">
          <div className="text-5xl">❌</div>
          <h1 className="text-2xl font-bold">Pago rechazado</h1>
          <p className="text-gray-600">
            El pago no pudo completarse. Podés intentar de nuevo.
          </p>
          <Link href="/checkout">
            <Button>Intentar de nuevo</Button>
          </Link>
        </CardContent>
      </Card>
    </div>
  );
}
