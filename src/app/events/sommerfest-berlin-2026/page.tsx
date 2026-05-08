export default function EventPage() {
  // Demo-Daten — später aus Supabase
  const event = {
    title: "Sommerfest Berlin 2026",
    date: "28. Juni 2026",
    time: "18:00 – 02:00 Uhr",
    location: "Kulturbrauerei, Berlin",
    description:
      "Das legendäre Sommerfest ist zurück! Open-Air, Live-Musik, Food-Trucks und die beste Stimmung der Stadt. Sichere dir jetzt deine Tickets.",
    categories: [
      { id: "early", name: "Early Bird", price: 50, remaining: 45 },
      { id: "regular", name: "Regulär", price: 75, remaining: 200 },
      { id: "vip", name: "VIP", price: 150, remaining: 8 },
    ],
  };

  return (
    <main className="flex-1 max-w-4xl mx-auto px-6 py-16">
      {/* Event Header */}
      <div className="mb-12">
        <span className="text-xs font-semibold text-blue-600 uppercase tracking-wider">
          Demo-Event
        </span>
        <h1 className="text-4xl font-bold mt-2 mb-4">{event.title}</h1>
        <div className="flex flex-wrap gap-4 text-sm text-zinc-500">
          <span>📅 {event.date}</span>
          <span>🕐 {event.time}</span>
          <span>📍 {event.location}</span>
        </div>
        <p className="mt-6 text-zinc-600 max-w-2xl leading-relaxed">
          {event.description}
        </p>
      </div>

      {/* Ticket Categories */}
      <div className="border-t border-zinc-200 pt-10">
        <h2 className="text-xl font-bold mb-6">Tickets</h2>
        <div className="space-y-4">
          {event.categories.map((cat) => (
            <div
              key={cat.id}
              className="flex items-center justify-between p-5 border border-zinc-200 rounded-xl hover:border-blue-300 transition-colors"
            >
              <div>
                <h3 className="font-semibold">{cat.name}</h3>
                <p className="text-sm text-zinc-400">
                  Noch {cat.remaining} verfügbar
                </p>
              </div>
              <div className="flex items-center gap-4">
                <span className="text-xl font-bold">
                  {cat.price.toFixed(2).replace(".", ",")} €
                </span>
                <button
                  className="px-5 py-2.5 bg-blue-600 text-white text-sm font-semibold rounded-lg hover:bg-blue-700 transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                  disabled={cat.remaining === 0}
                  onClick={() => {
                    // Platzhalter — hier kommt später der echte Checkout
                    alert(
                      `Checkout: ${cat.name} — ${cat.price.toFixed(2).replace(".", ",")} €\n\n(Stripe Integration folgt in Phase 2!)`
                    );
                  }}
                >
                  Kaufen
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Info Box */}
      <div className="mt-12 p-5 bg-blue-50 border border-blue-200 rounded-xl">
        <p className="text-sm text-blue-800">
          💡 <strong>Demo-Modus:</strong> Dies ist ein statisches Demo-Event.
          In Phase 2 werden Events aus der Datenbank geladen und der echte
          Stripe-Checkout integriert.
        </p>
      </div>
    </main>
  );
}
