-- ============================================
-- dudidu Tickets — Datenbank-Schema
-- PostgreSQL / Supabase
-- Phase 0: Foundation Tables
-- ============================================

-- ------------------------------------------
-- 1. Veranstalter (eure Kunden)
-- ------------------------------------------
CREATE TABLE organizers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  company_name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,            -- z.B. "kulturbrauerei"
  contact_email TEXT NOT NULL,
  contact_phone TEXT,
  
  -- Adresse
  street TEXT,
  city TEXT,
  postal_code TEXT,
  country TEXT NOT NULL DEFAULT 'DE',   -- DE, AT, CH, EU-other, non-EU
  
  -- Steuer
  vat_id TEXT,                          -- USt-ID
  default_vat_rate NUMERIC(5,2) DEFAULT 19.00,  -- 7, 19, 13, 20 etc.
  
  -- Stripe Connect
  stripe_account_id TEXT UNIQUE,
  stripe_account_status TEXT DEFAULT 'pending',  -- pending, active, restricted
  stripe_charges_enabled BOOLEAN DEFAULT false,
  stripe_payouts_enabled BOOLEAN DEFAULT false,
  stripe_connected_at TIMESTAMPTZ,
  
  -- Meta
  branding_json JSONB DEFAULT '{}',     -- Logo-URL, Farben, etc.
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ------------------------------------------
-- 2. Events
-- ------------------------------------------
CREATE TABLE events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organizer_id UUID NOT NULL REFERENCES organizers(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  slug TEXT NOT NULL,
  description TEXT,
  
  -- Zeit & Ort
  starts_at TIMESTAMPTZ NOT NULL,
  ends_at TIMESTAMPTZ,
  doors_open_at TIMESTAMPTZ,
  venue_name TEXT,
  venue_address TEXT,
  venue_city TEXT,
  
  -- Ticket-Limits
  max_tickets INTEGER,
  max_tickets_per_order INTEGER DEFAULT 10,
  
  -- MwSt
  vat_rate NUMERIC(5,2) NOT NULL DEFAULT 19.00,  -- 7% Kultur, 19% Sport in DE
  
  -- Status
  status TEXT DEFAULT 'draft',          -- draft, published, sold_out, cancelled, done
  visibility TEXT DEFAULT 'public',     -- public, unlisted, private
  
  -- Meta
  image_url TEXT,
  category TEXT,                        -- Konzert, Theater, Sport, Party...
  tags TEXT[],
  seo_json JSONB DEFAULT '{}',
  
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  
  UNIQUE(organizer_id, slug)
);

-- ------------------------------------------
-- 3. Ticket-Kategorien
-- ------------------------------------------
CREATE TABLE ticket_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  name TEXT NOT NULL,                   -- "Early Bird", "VIP", "Regulär"
  description TEXT,
  price_cents INTEGER NOT NULL,         -- Preis in Cent (Stripe-Konvention!)
  currency TEXT DEFAULT 'eur',
  
  -- Kontingent
  quantity_total INTEGER NOT NULL,
  quantity_sold INTEGER DEFAULT 0,
  quantity_reserved INTEGER DEFAULT 0,  -- Im Checkout reserviert
  
  -- Steuerung
  sales_start_at TIMESTAMPTZ,
  sales_end_at TIMESTAMPTZ,
  min_per_order INTEGER DEFAULT 1,
  max_per_order INTEGER DEFAULT 10,
  is_active BOOLEAN DEFAULT true,
  sort_order INTEGER DEFAULT 0,
  
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ------------------------------------------
-- 4. Bestellungen
-- ------------------------------------------
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id),
  organizer_id UUID NOT NULL REFERENCES organizers(id),
  
  -- Käufer
  buyer_email TEXT NOT NULL,
  buyer_first_name TEXT,
  buyer_last_name TEXT,
  
  -- Stripe
  stripe_payment_intent_id TEXT UNIQUE,
  stripe_checkout_session_id TEXT,
  stripe_charge_id TEXT,
  stripe_account_id TEXT,               -- Veranstalter Stripe Account
  
  -- Beträge
  total_amount_cents INTEGER NOT NULL,
  application_fee_cents INTEGER,        -- Plattform-Provision
  refund_amount_cents INTEGER,
  application_fee_refunded_cents INTEGER DEFAULT 0,
  currency TEXT DEFAULT 'eur',
  
  -- Status
  status TEXT DEFAULT 'pending',        -- pending, paid, refunded, partially_refunded, cancelled
  paid_at TIMESTAMPTZ,
  refunded_at TIMESTAMPTZ,
  refund_reason TEXT,                   -- voluntary, event_cancelled, force_majeure, platform_fault
  
  -- DSGVO
  consent_terms_accepted BOOLEAN DEFAULT false,
  consent_privacy_accepted BOOLEAN DEFAULT false,
  
  -- Meta
  metadata_json JSONB DEFAULT '{}',
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ------------------------------------------
-- 5. Einzeltickets (QR-Codes)
-- ------------------------------------------
CREATE TABLE tickets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  event_id UUID NOT NULL REFERENCES events(id),
  category_id UUID REFERENCES ticket_categories(id),
  
  -- QR-Daten
  qr_code_data TEXT NOT NULL,           -- HMAC-signierter Payload
  qr_code_hash TEXT,                    -- Optional: Hash für schnelle Lookups
  
  -- Status
  status TEXT DEFAULT 'active',         -- active, used, refunded, void
  checked_in_at TIMESTAMPTZ,
  checked_in_by TEXT,                   -- User-ID des Einlass-Personals
  
  -- Ticket-Info
  ticket_number TEXT,                   -- Lesbare Ticket-Nummer (z.B. "EB-001")
  first_name TEXT,                      -- Kann abweichen vom Käufer (Weitergabe)
  last_name TEXT,
  
  -- Meta
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ------------------------------------------
-- 6. Webhook-Events (Idempotency-Tracker)
-- ------------------------------------------
CREATE TABLE webhook_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  stripe_event_id TEXT UNIQUE NOT NULL,
  event_type TEXT NOT NULL,             -- z.B. "checkout.session.completed"
  payload JSONB,
  processed BOOLEAN DEFAULT false,
  processed_at TIMESTAMPTZ,
  error TEXT,
  retry_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ------------------------------------------
-- 7. Audit-Log
-- ------------------------------------------
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_type TEXT NOT NULL,             -- 'organizer', 'admin', 'system', 'buyer'
  actor_id UUID,
  action TEXT NOT NULL,                 -- 'order.created', 'event.published', etc.
  resource_type TEXT NOT NULL,          -- 'order', 'event', 'organizer', 'ticket'
  resource_id UUID,
  details JSONB DEFAULT '{}',
  ip_address TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ------------------------------------------
-- 8. E-Mail-Logs
-- ------------------------------------------
CREATE TABLE email_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID REFERENCES orders(id),
  to_email TEXT NOT NULL,
  email_type TEXT NOT NULL,             -- 'order_confirmation', 'refund', 'reminder'
  resend_id TEXT,                       -- Resend Message ID
  status TEXT DEFAULT 'pending',        -- pending, sent, failed, bounced
  error TEXT,
  sent_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================
-- Indexes (Performance!)
-- ============================================
CREATE INDEX idx_events_organizer ON events(organizer_id);
CREATE INDEX idx_events_slug ON events(slug);
CREATE INDEX idx_events_status ON events(status);
CREATE INDEX idx_ticket_categories_event ON ticket_categories(event_id);
CREATE INDEX idx_orders_event ON orders(event_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_stripe_pi ON orders(stripe_payment_intent_id);
CREATE INDEX idx_tickets_order ON tickets(order_id);
CREATE INDEX idx_tickets_event ON tickets(event_id);
CREATE INDEX idx_tickets_qr_hash ON tickets(qr_code_hash);
CREATE INDEX idx_webhook_events_stripe ON webhook_events(stripe_event_id);
CREATE INDEX idx_audit_logs_resource ON audit_logs(resource_type, resource_id);
CREATE INDEX idx_email_logs_order ON email_logs(order_id);

-- ============================================
-- RLS (Row Level Security) — Grundstruktur
-- ============================================
ALTER TABLE organizers ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE webhook_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE email_logs ENABLE ROW LEVEL SECURITY;

-- Public read auf veröffentlichte Events
CREATE POLICY "Public can read published events" ON events
  FOR SELECT USING (status = 'published' AND visibility = 'public');

-- Public read auf Ticket-Kategorien von veröffentlichten Events
CREATE POLICY "Public can read categories of published events" ON ticket_categories
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM events
      WHERE events.id = ticket_categories.event_id
      AND events.status = 'published'
    )
  );

-- Organizer kann eigene Daten sehen
CREATE POLICY "Organizer can read own data" ON organizers
  FOR SELECT USING (user_id = auth.uid());

-- Organizer kann eigene Events verwalten
CREATE POLICY "Organizer can CRUD own events" ON events
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM organizers
      WHERE organizers.id = events.organizer_id
      AND organizers.user_id = auth.uid()
    )
  );

-- ============================================
-- Hilfsfunktion: quantity_sold erhöhen
-- ============================================
CREATE OR REPLACE FUNCTION increment_quantity_sold(
  category_id UUID,
  amount INTEGER
) RETURNS void AS $$
BEGIN
  UPDATE ticket_categories
  SET quantity_sold = quantity_sold + amount,
      updated_at = now()
  WHERE id = category_id;
  
  -- Check: Event auf sold_out setzen wenn alles weg
  UPDATE events
  SET status = 'sold_out',
      updated_at = now()
  WHERE id = (
    SELECT event_id FROM ticket_categories WHERE id = category_id
  )
  AND status = 'published'
  AND (
    SELECT SUM(quantity_sold) >= SUM(quantity_total)
    FROM ticket_categories
    WHERE event_id = events.id
  );
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- Trigger: updated_at automatisch setzen
-- ============================================
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_organizers_updated_at
  BEFORE UPDATE ON organizers
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER tg_events_updated_at
  BEFORE UPDATE ON events
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER tg_ticket_categories_updated_at
  BEFORE UPDATE ON ticket_categories
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER tg_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER tg_tickets_updated_at
  BEFORE UPDATE ON tickets
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
