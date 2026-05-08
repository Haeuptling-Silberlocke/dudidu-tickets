# 🎫 dudidu Tickets — Demo

> Ticketing-Plattform für Veranstalter im DACH-Raum  
> **Status:** Brainstorming / Demo-Phase  
> **Co-Founder:** Michael + Ernesto

---

## 🚀 Quickstart

```bash
# 1. Dependencies installieren
npm install

# 2. Environment-Variablen setzen
cp .env.example .env.local
# → Trage deine Stripe + Supabase Keys ein!

# 3. Dev-Server starten
npm run dev
# → http://localhost:3000
```

## 📁 Projekt-Struktur

```
src/
├── app/
│   ├── page.tsx                    # Landing Page
│   ├── layout.tsx                  # Root Layout
│   ├── events/
│   │   └── sommerfest-berlin-2026/ # Demo-Event (statisch)
│   └── api/
│       └── checkout/route.ts       # Stripe Checkout Session
├── lib/
│   ├── stripe.ts                   # Stripe Client
│   ├── supabase.ts                 # Supabase Client
│   └── pricing.ts                  # Provisions-Berechnung
└── middleware.ts                   # (kommt in Phase 2)
```

## 🛠 Tech-Stack

- **Next.js 16** (App Router)
- **TypeScript**
- **Tailwind CSS**
- **Stripe** (Connect Standard, Direct Charges)
- **Supabase** (Self-hosted, PostgreSQL)

## 📊 Geschäftsmodell

**Provisions-Modell:** 8% des Ticketpreises, min. 5€, max. 12€

| Ticketpreis | Provision | Veranstalter |
|-------------|-----------|--------------|
| 30 € | 5,00 € | 25,00 € |
| 70 € | 5,60 € | 64,40 € |
| 100 € | 8,00 € | 92,00 € |
| 150 € | 12,00 € | 138,00 € |

## 🗺 Roadmap

- [x] **Phase 0:** Co-Founder-Findung (aktuell)
- [x] **Phase 1:** Foundation — Next.js Setup, Lib-Dateien
- [ ] **Phase 2:** MVP-Bau — DB-Schema, Stripe-Integration live
- [ ] **Phase 3:** Hardening — Tests, DSGVO, AGB
- [ ] **Phase 4:** Soft Launch — Pilot-Event
- [ ] **Phase 5:** Growth — PayPal, Versicherung, KI
- [ ] **Phase 6:** Multi-Tenancy — Self-Service

## 🔐 Environment-Variablen

Siehe `.env.example` für alle benötigten Keys:

- `STRIPE_SECRET_KEY`
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`

## 📝 Lizenz

Private — Co-Founder-Projekt Michael & Ernesto
