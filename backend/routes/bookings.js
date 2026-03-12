const express = require('express');
const { body, param, query, validationResult } = require('express-validator');
const nodemailer = require('nodemailer');
const { v4: uuidv4 } = require('uuid');

const router = express.Router();

// ── In-memory store (swap for PostgreSQL/MongoDB in production) ──────────────
const bookingsStore = new Map();

// ── Email transporter ────────────────────────────────────────────────────────
const transporter = nodemailer.createTransport({
  host: process.env.SMTP_HOST || 'smtp.gmail.com',
  port: parseInt(process.env.SMTP_PORT || '587'),
  secure: false,
  auth: {
    user: process.env.SMTP_USER,
    pass: process.env.SMTP_PASS,
  },
});

async function sendConfirmationEmail(booking) {
  if (!process.env.SMTP_USER) return; // skip if not configured

  const pickupDate = new Date(booking.pickupDate).toLocaleString('en-GB', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });

  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
      <div style="background: #1A1A2E; padding: 24px; border-radius: 12px 12px 0 0; text-align: center;">
        <h1 style="color: #FFC107; margin: 0; font-size: 24px;">✅ Booking Confirmed</h1>
        <p style="color: #ffffff80; margin: 8px 0 0;">Airport Taxi Hub</p>
      </div>
      <div style="background: #f8f9fa; padding: 24px; border-radius: 0 0 12px 12px;">
        <p>Hi <strong>${booking.passengerName}</strong>,</p>
        <p>Your taxi has been booked and confirmed. Here are your journey details:</p>
        <table width="100%" style="border-collapse: collapse; margin: 16px 0;">
          <tr>
            <td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Booking Ref</td>
            <td style="padding: 10px 0; font-weight: bold;">${booking.id.substring(0, 8).toUpperCase()}</td>
          </tr>
          <tr style="border-top: 1px solid #E5E7EB;">
            <td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Pickup</td>
            <td style="padding: 10px 0;">${booking.pickupAddress}</td>
          </tr>
          <tr style="border-top: 1px solid #E5E7EB;">
            <td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Destination</td>
            <td style="padding: 10px 0;">${booking.destinationAddress}</td>
          </tr>
          <tr style="border-top: 1px solid #E5E7EB;">
            <td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Date & Time</td>
            <td style="padding: 10px 0;">${pickupDate}</td>
          </tr>
          <tr style="border-top: 1px solid #E5E7EB;">
            <td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Vehicle</td>
            <td style="padding: 10px 0;">${booking.vehicleType.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())}</td>
          </tr>
          <tr style="border-top: 1px solid #E5E7EB;">
            <td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Fare Paid</td>
            <td style="padding: 10px 0; font-weight: bold; color: #1A1A2E;">£${booking.fare.toFixed(0)}</td>
          </tr>
          ${booking.flightNumber ? `<tr style="border-top: 1px solid #E5E7EB;"><td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Flight</td><td style="padding: 10px 0;">${booking.flightNumber}</td></tr>` : ''}
          ${booking.meetGreet ? `<tr style="border-top: 1px solid #E5E7EB;"><td style="padding: 10px 0; color: #6B7280; font-size: 14px;">Meet & Greet</td><td style="padding: 10px 0;">✓ Included</td></tr>` : ''}
        </table>
        <p style="font-size: 13px; color: #6B7280;">Need to change or cancel? Contact us at <a href="mailto:support@airporttaxihub.com">support@airporttaxihub.com</a> at least 24 hours before pickup.</p>
        <div style="background: #FFC107; padding: 12px; border-radius: 8px; text-align: center; margin-top: 16px;">
          <p style="margin: 0; font-weight: bold; color: #1A1A2E;">Free cancellation up to 24 hours before pickup</p>
        </div>
      </div>
    </div>
  `;

  await transporter.sendMail({
    from: `"Airport Taxi Hub" <${process.env.SMTP_USER}>`,
    to: booking.passengerEmail,
    subject: `Booking Confirmed — ${booking.id.substring(0, 8).toUpperCase()}`,
    html,
  });
}

// ────────────────────────────────────────────────────────────────────────────
// Routes
// ────────────────────────────────────────────────────────────────────────────

/**
 * POST /api/bookings
 * Create and confirm a new booking
 */
router.post(
  '/',
  [
    body('pickupAddress').isString().notEmpty(),
    body('destinationAddress').isString().notEmpty(),
    body('pickupDate').isISO8601(),
    body('passengers').isInt({ min: 1, max: 16 }),
    body('vehicleType').isString().notEmpty(),
    body('fare').isFloat({ min: 1 }),
    body('passengerName').isString().notEmpty(),
    body('passengerEmail').isEmail(),
    body('passengerPhone').isString().notEmpty(),
  ],
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const booking = {
        ...req.body,
        id: req.body.id || uuidv4(),
        status: 'confirmed',
        createdAt: new Date().toISOString(),
      };

      bookingsStore.set(booking.id, booking);
      console.log(`[Booking] Created: ${booking.id}`);

      // Send confirmation email (non-blocking)
      sendConfirmationEmail(booking).catch((err) => {
        console.error('[Email] Failed to send confirmation:', err.message);
      });

      return res.status(201).json(booking);
    } catch (err) {
      next(err);
    }
  }
);

/**
 * GET /api/bookings
 * Get bookings by passenger email
 */
router.get('/', async (req, res) => {
  const { email } = req.query;
  if (!email) {
    return res.status(400).json({ error: 'email query param required' });
  }
  const results = [...bookingsStore.values()].filter(
    (b) => b.passengerEmail?.toLowerCase() === email.toLowerCase()
  );
  res.json(results);
});

/**
 * GET /api/bookings/:id
 * Get a single booking by ID
 */
router.get('/:id', async (req, res) => {
  const booking = bookingsStore.get(req.params.id);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });
  res.json(booking);
});

/**
 * PATCH /api/bookings/:id/status
 * Update booking status (admin use)
 */
router.patch('/:id/status', async (req, res) => {
  const booking = bookingsStore.get(req.params.id);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });

  const { status, driverName, driverPhone, driverLicensePlate } = req.body;
  const updated = { ...booking, status };
  if (driverName) updated.driverName = driverName;
  if (driverPhone) updated.driverPhone = driverPhone;
  if (driverLicensePlate) updated.driverLicensePlate = driverLicensePlate;

  bookingsStore.set(booking.id, updated);
  res.json(updated);
});

/**
 * GET /api/bookings/:id/driver-location
 * Get driver's live GPS location (stub — integrate with driver app in production)
 */
router.get('/:id/driver-location', async (req, res) => {
  const booking = bookingsStore.get(req.params.id);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });

  if (booking.status !== 'confirmed' && booking.status !== 'inProgress') {
    return res.json(null);
  }

  // In production: query your driver app's location database or Firebase Realtime DB
  // This returns stub data — replace with real driver location lookup
  if (!booking.driverName) {
    return res.json(null); // No driver assigned yet
  }

  return res.json({
    lat: booking.pickupLat + (Math.random() - 0.5) * 0.01, // simulate movement
    lng: booking.pickupLng + (Math.random() - 0.5) * 0.01,
    driverName: booking.driverName,
    driverPhone: booking.driverPhone,
    licensePlate: booking.driverLicensePlate,
    etaMinutes: Math.ceil(Math.random() * 15) + 2,
  });
});

module.exports = router;
