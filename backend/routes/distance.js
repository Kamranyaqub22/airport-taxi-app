const express = require('express');
const axios = require('axios');
const { query, validationResult } = require('express-validator');

const router = express.Router();

/**
 * GET /api/distance
 * Uses Google Distance Matrix API to get road distance & duration
 * Query params: originLat, originLng, destLat, destLng
 */
router.get(
  '/',
  [
    query('originLat').isFloat({ min: -90, max: 90 }),
    query('originLng').isFloat({ min: -180, max: 180 }),
    query('destLat').isFloat({ min: -90, max: 90 }),
    query('destLng').isFloat({ min: -180, max: 180 }),
  ],
  async (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { originLat, originLng, destLat, destLng } = req.query;

    try {
      const url = 'https://maps.googleapis.com/maps/api/distancematrix/json';
      const response = await axios.get(url, {
        params: {
          origins: `${originLat},${originLng}`,
          destinations: `${destLat},${destLng}`,
          units: 'imperial', // miles
          key: process.env.GOOGLE_API_KEY,
        },
      });

      const data = response.data;

      if (
        data.status !== 'OK' ||
        !data.rows?.[0]?.elements?.[0] ||
        data.rows[0].elements[0].status !== 'OK'
      ) {
        return res.status(422).json({ error: 'Could not calculate distance' });
      }

      const element = data.rows[0].elements[0];
      const distanceMetres = element.distance.value;
      const distanceMiles = distanceMetres / 1609.344;
      const durationSeconds = element.duration.value;
      const durationMinutes = Math.ceil(durationSeconds / 60);

      return res.json({
        distanceMiles: Math.round(distanceMiles * 100) / 100,
        durationMinutes,
        distanceText: element.distance.text,
        durationText: element.duration.text,
      });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
