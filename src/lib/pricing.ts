/**
 * dudidu Pricing — Hybrid-Provisionsmodell
 *
 * Formel: max(5€, min(12€, ticket_preis × 0.08))
 *
 * Alles in Cent (kleinste Währungseinheit) wegen Stripe!
 */

const MIN_FEE_CENTS = 5 * 100;   // 5€
const MAX_FEE_CENTS = 12 * 100;  // 12€
const FEE_PERCENTAGE = 0.08;     // 8%

/**
 * Berechnet Plattform-Provision für EIN Ticket
 */
export function calculatePlatformFee(ticketPriceCents: number): number {
  const eightPercent = ticketPriceCents * FEE_PERCENTAGE;
  return Math.round(Math.max(MIN_FEE_CENTS, Math.min(MAX_FEE_CENTS, eightPercent)));
}

/**
 * Berechnet Gesamt-Provision für mehrere Ticket-Selektionen
 */
export function calculateTotalPlatformFee(
  selections: Array<{ price_cents: number; quantity: number }>
): number {
  return selections.reduce((total, item) => {
    const feePerTicket = calculatePlatformFee(item.price_cents);
    return total + feePerTicket * item.quantity;
  }, 0);
}

// Format für Anzeige (nicht für Stripe!)
export function formatEuro(cents: number): string {
  return `${(cents / 100).toFixed(2).replace('.', ',')} €`;
}

// Beispiele:
// calculatePlatformFee(3000)   // → 500  (= 5€ min)
// calculatePlatformFee(7000)   // → 560  (= 5,60€)
// calculatePlatformFee(10000)  // → 800  (= 8€)
// calculatePlatformFee(20000)  // → 1200 (= 12€ max)
