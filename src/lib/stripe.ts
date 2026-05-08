import Stripe from 'stripe';

if (!process.env.STRIPE_SECRET_KEY) {
  throw new Error('STRIPE_SECRET_KEY fehlt — leg sie in .env.local an!');
}

export const stripe = new Stripe(process.env.STRIPE_SECRET_KEY, {
  apiVersion: '2025-03-31.basil' as any, // Stripe API Version
  appInfo: {
    name: 'dudidu-tickets',
    version: '0.1.0',
  },
});
