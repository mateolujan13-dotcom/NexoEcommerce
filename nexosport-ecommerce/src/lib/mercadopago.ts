const MP_ACCESS_TOKEN = process.env.MERCADOPAGO_ACCESS_TOKEN!;
const API_BASE = "https://api.mercadopago.com";

interface PreferenceItem {
  id: string;
  title: string;
  quantity: number;
  unit_price: number;
  currency_id: string;
}

interface PreferenceResponse {
  id: string;
  init_point: string;
  sandbox_init_point: string;
}

export async function createPreference(
  items: PreferenceItem[],
  externalReference: string,
  payerEmail?: string
): Promise<PreferenceResponse> {
  const body: Record<string, unknown> = {
    items,
    external_reference: externalReference,
    back_urls: {
      success: `${process.env.NEXT_PUBLIC_URL}/checkout/success`,
      failure: `${process.env.NEXT_PUBLIC_URL}/checkout/failure`,
      pending: `${process.env.NEXT_PUBLIC_URL}/checkout/pending`,
    },
    auto_return: "approved",
    notification_url: `${process.env.NEXT_PUBLIC_URL}/api/webhook/mercadopago`,
  };

  if (payerEmail) {
    body.payer = { email: payerEmail };
  }

  const res = await fetch(`${API_BASE}/checkout/preferences`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${MP_ACCESS_TOKEN}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    const error = await res.text();
    throw new Error(`Mercado Pago error: ${error}`);
  }

  return res.json();
}

export async function getPaymentInfo(paymentId: string) {
  const res = await fetch(`${API_BASE}/v1/payments/${paymentId}`, {
    headers: { Authorization: `Bearer ${MP_ACCESS_TOKEN}` },
  });

  if (!res.ok) return null;
  return res.json();
}
