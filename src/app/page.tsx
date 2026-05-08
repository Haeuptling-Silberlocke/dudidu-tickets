export default function Home() {
  return (
    <main className="flex-1">
      {/* Hero */}
      <section className="max-w-4xl mx-auto px-6 py-24 text-center">
        <h1 className="text-5xl font-bold tracking-tight mb-6">
          Deine Events.<br />
          <span className="text-blue-600">Deine Tickets.</span>
        </h1>
        <p className="text-lg text-zinc-500 max-w-2xl mx-auto mb-10">
          Professionelle Ticketing-Plattform für Veranstalter im DACH-Raum.
          Direkt, transparent, ohne Mondpreise.
        </p>
        <div className="flex gap-4 justify-center">
          <a
            href="/events/sommerfest-berlin-2026"
            className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-6 py-3 text-sm font-semibold text-white hover:bg-blue-700 transition-colors"
          >
            🎫 Demo-Event ansehen
          </a>
          <a
            href="https://github.com"
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 rounded-lg border border-zinc-200 px-6 py-3 text-sm font-medium text-zinc-700 hover:bg-zinc-50 transition-colors"
          >
            GitHub →
          </a>
        </div>
      </section>

      {/* Features */}
      <section className="max-w-5xl mx-auto px-6 py-20 border-t border-zinc-100">
        <div className="grid md:grid-cols-3 gap-10">
          {[
            {
              emoji: "💳",
              title: "Stripe Connect",
              desc: "Direct Charges — Geld fließt direkt zum Veranstalter. Plattform-Provision via Application Fee.",
            },
            {
              emoji: "📱",
              title: "QR-Einlass",
              desc: "HMAC-signierte QR-Codes auf jedem Ticket. Fälschungssicher & offline-fähig.",
            },
            {
              emoji: "🇩🇪",
              title: "DACH-Ready",
              desc: "MwSt-Automatik (7%/19%), SEPA-Lastschrift, bald TWINT & PostFinance.",
            },
          ].map((f) => (
            <div key={f.title} className="text-center">
              <div className="text-3xl mb-3">{f.emoji}</div>
              <h3 className="font-semibold mb-2">{f.title}</h3>
              <p className="text-sm text-zinc-500">{f.desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Pricing Preview */}
      <section className="max-w-3xl mx-auto px-6 py-20 border-t border-zinc-100">
        <h2 className="text-2xl font-bold text-center mb-10">
          Provisions-Modell
        </h2>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-zinc-200 text-left text-zinc-500">
                <th className="py-3 pr-6">Ticketpreis</th>
                <th className="py-3 pr-6">Provision</th>
                <th className="py-3">Veranstalter bekommt</th>
              </tr>
            </thead>
            <tbody>
              {[
                [30, 5, 25],
                [70, 5.6, 64.4],
                [100, 8, 92],
                [150, 12, 138],
              ].map(([price, fee, net]) => (
                <tr key={price} className="border-b border-zinc-100">
                  <td className="py-2.5">{price.toFixed(0)} €</td>
                  <td className="py-2.5 text-blue-600 font-medium">
                    {fee.toFixed(2).replace(".", ",")} €
                  </td>
                  <td className="py-2.5 text-zinc-500">
                    {net.toFixed(2).replace(".", ",")} €
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <p className="text-xs text-zinc-400 text-center mt-4">
          8% des Ticketpreises, min. 5€, max. 12€
        </p>
      </section>
    </main>
  );
}
