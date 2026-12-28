// Optional free TURN relay so voice works on strict networks.
// Option A (simple): TURN_USERNAME + TURN_PASSWORD (+ optional TURN_HOST, default standard.relay.metered.ca)
// Option B: METERED_DOMAIN + METERED_KEY (Metered credentials API)
export default async function handler(req, res) {
  const s = [{ urls: 'stun:stun.l.google.com:19302' }], e = process.env;
  try {
    if (e.TURN_USERNAME && e.TURN_PASSWORD) {
      const h = e.TURN_HOST || 'standard.relay.metered.ca';
      s.push({ urls: [`stun:${h}:80`, `turn:${h}:80`, `turn:${h}:80?transport=tcp`, `turn:${h}:443`, `turns:${h}:443?transport=tcp`], username: e.TURN_USERNAME, credential: e.TURN_PASSWORD });
    } else if (e.METERED_DOMAIN && e.METERED_KEY) {
      s.push(...await (await fetch(`https://${e.METERED_DOMAIN}/api/v1/turn/credentials?apiKey=${e.METERED_KEY}`)).json());
    }
  } catch (x) {}
  res.setHeader('Cache-Control', 's-maxage=600'); res.json(s);
}
