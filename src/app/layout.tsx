import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "dudidu Tickets — Deine Ticketing-Plattform",
  description: "Professioneller Ticketverkauf für Veranstalter im DACH-Raum",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="de"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col bg-white text-zinc-900">
        <nav className="border-b border-zinc-200 px-6 py-4">
          <div className="max-w-6xl mx-auto flex items-center justify-between">
            <a href="/" className="text-xl font-bold tracking-tight">
              🎫 dudidu
            </a>
            <span className="text-xs text-zinc-400">Demo-Modus</span>
          </div>
        </nav>
        {children}
        <footer className="border-t border-zinc-200 px-6 py-4 mt-auto">
          <div className="max-w-6xl mx-auto text-center text-xs text-zinc-400">
            dudidu Tickets · Demo · {new Date().getFullYear()}
          </div>
        </footer>
      </body>
    </html>
  );
}
