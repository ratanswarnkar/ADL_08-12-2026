import express from 'express';
import bodyParser from 'body-parser';
import Stripe from 'stripe';
import dotenv from 'dotenv';
dotenv.config();

const app = express();
app.use(bodyParser.json());

// Stripe Secret Key
const stripe = new Stripe(process.env.STRIPE_SECRET, {
  apiVersion: '2023-10-16', // latest stable version
});

app.post('/create-payment-sheet', async (req, res) => {
  try {
    const { amount, currency = 'inr' } = req.body;

    if (!amount) {
      return res.status(400).json({ error: 'Missing amount parameter' });
    }

    // Create a new customer
    const customer = await stripe.customers.create();

    // Create Payment Intent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount, // in paise -> ₹500 = 50000
      currency: currency,
      customer: customer.id,
      automatic_payment_methods: { enabled: true },
    });

    // Create Ephemeral Key
    const ephemeralKey = await stripe.ephemeralKeys.create(
      { customer: customer.id },
      { apiVersion: '2023-10-16' }
    );

    // Send to client app (Flutter, React Native, Android, iOS)
    res.json({
      paymentIntent: paymentIntent.client_secret,
      ephemeralKey: ephemeralKey.secret,
      customer: customer.id,
    });

  } catch (error) {
    console.error("Stripe Error:", error);
    res.status(500).json({ error: error.message });
  }
});

const PORT = process.env.PORT || 5105;
app.listen(PORT, () =>
  console.log(`Server running on port ${PORT}`)
);
