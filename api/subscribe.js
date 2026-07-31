const { createClient } = require('@supabase/supabase-js');

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    res.setHeader('Allow', 'POST');
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const email = String(req.body?.email || '').trim().toLowerCase();
  if (!EMAIL_RE.test(email)) {
    return res.status(400).json({ error: 'Enter a valid email address.' });
  }

  const supabase = createClient(
    process.env.SUPABASE_URL,
    process.env.SUPABASE_SERVICE_ROLE_KEY
  );

  const { error } = await supabase
    .from('subscribers')
    .insert({ email, source: req.body?.source || 'homepage' });

  if (error && error.code !== '23505') {
    // 23505 = unique_violation — already subscribed, treat as success.
    console.error('subscribe insert failed:', error);
    return res.status(500).json({ error: 'Something went wrong. Try again in a moment.' });
  }

  return res.status(200).json({ ok: true });
};
