import { NextResponse } from 'next/server';
import { stripe } from '@/lib/stripe';
import { calculateTotalPlatformFee } from '@/lib/pricing';

/**
 * POST /api/checkout
 *
 * Erstellt eine Stripe Checkout Session mit Application Fee.
 * In Phase 2: Daten aus Supabase, Käufer-Daten aus Formular.
 */
export async function POST(request: Request) {
  try {
    const body = await request.json();
    const { ticketSelections, buyerEmail } = body;

    if (!ticketSelections?.length) {
      return NextResponse.json({ error: 'Keine Tickets ausgewählt' }, { status: 400 });
    }

    // Beträge berechnen
    const totalAmount = ticketSelections.reduce(
      (sum: number, s: { price_cents: number; quantity: number }) =>
        sum + s.price_cents * s.quantity,
      0
    );

    const applicationFee = calculateTotalPlatformFee(ticketSelections);

    // Checkout Session (Test-Mode!)
    const session = await stripe.checkout.sessions.create({
      mode: 'payment',
      line_items: ticketSelections.map(
        (s: { name: string; price_cents: number; quantity: number }) => ({
          price_data: {
            currency: 'eur',
            product_data: { name: s.name },
            unit_amount: s.price_cents,
          },
          quantity: s.quantity,
        })
      ),
      payment_intent_data: {
        // application_fee_amount: applicationFee,
        // TODO: In Phase 2 mit Stripe Connect Account ID wieder aktivieren
      },
      customer_email: buyerEmail || undefined,
      success_url: `${process.env.NEXT_PUBLIC_URL || 'http://localhost:3000'}/checkout/success?session_id={CHECKOUT_SESSION_ID}`,
      cancel_url: `${process.env.NEXT_PUBLIC_URL || 'http://localhost:3000'}/events/sommerfest-berlin-2026?cancelled=true`,
      metadata: {
        source: 'dudidu-demo',
      },
    });

    return NextResponse.json({ url: session.url });
  } catch (error: any) {
    console.error('Checkout Error:', error);
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
