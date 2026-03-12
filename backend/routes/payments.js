const express = require('express');
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
const { body, validationResult } = require('express-validator');

const router = express.Router();

/**
 * POST /api/payments/create-intent
 * Creates a Stripe PaymentIntent and returns the clientSecret
 */
router.post(
  '/create-intent',
  [
    body('amount').isInt({ min: 100 }),   // pence, minimum £1
    body('currency').equals('gbp'),
    body('bookingId').isString().notEmpty(),
  ],
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { amount, currency, bookingId, metadata = {} } = req.body;

    try {
      const paymentIntent = await stripe.paymentIntents.create({
        amount,
        currency,
        automatic_payment_methods: { enabled: true },
        metadata: {
          bookingId,
          ...metadata,
        },
        description: `Airport Taxi Hub — Booking ${bookingId}`,
      });

      return res.json({ clientSecret: paymentIntent.client_secret });
    } catch (err) {
      next(err);
    }
  }
);

/**
 * POST /api/payments/webhook
 * Stripe webhook — receives payment confirmation
 * Body is raw (configured in server.js)
 */
router.post('/webhook', async (req, res) => {
  const sig = req.headers['stripe-signature'];
  let event;

  try {
    event = stripe.webhooks.constructEvent(
      req.body,
      sig,
      process.env.STRIPE_WEBHOOK_SECRET
    );
  } catch (err) {
    console.error('[Stripe Webhook] Signature verification failed:', err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  switch (event.type) {
    case 'payment_intent.succeeded': {
      const paymentIntent = event.data.object;
      const { bookingId } = paymentIntent.metadata;
      console.log(`[Payment] Succeeded for booking ${bookingId}`);
      // Update booking status in your DB here
      break;
    }
    case 'payment_intent.payment_failed': {
      const paymentIntent = event.data.object;
      const { bookingId } = paymentIntent.metadata;
      console.log(`[Payment] Failed for booking ${bookingId}`);
      break;
    }
    default:
      console.log(`[Stripe Webhook] Unhandled event: ${event.type}`);
  }

  res.json({ received: true });
});

module.exports = router;
