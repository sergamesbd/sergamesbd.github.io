-- Optional: run this in the Supabase SQL editor after schema.sql to give the
-- devlog some real starting content instead of launching empty. Safe to skip,
-- edit, or delete any of these rows — they're just a starting point.

insert into posts (slug, title, body, published, published_at) values
(
  'building-mpsc-warriors-classes',
  'Building the class system in MPSC Warriors',
  'MPSC Warriors started as a straightforward multiplayer shooter, but the class system is what turned it into something worth finishing. Soldier, sniper, medic, engineer — each one needed a weapon and a skill that changed how a match actually played, not just a different skin on the same gun. The medic in particular took the longest to get right: heal too fast and nobody dies, heal too slow and the class is dead weight. We ended up tuning it match by match, watching real games at school before we called it done.',
  true,
  now() - interval '14 days'
),
(
  'shipping-sphere-flyer-on-android',
  'Shipping Sphere Flyer on Android',
  'Sphere Flyer is a much smaller game than MPSC Warriors, and that was the point — after a multiplayer FPS, we wanted something we could ship end-to-end quickly. Tilt controls turned out to be the hard part, not the flying itself. Every phone calibrates its accelerometer slightly differently, so "tilt to steer" needs a dead zone and a sensitivity curve or it either does nothing or oversteers on every device that isn''t the one you tested on. We shipped, then spent the first week after launch just tuning that curve against real player feedback.',
  true,
  now() - interval '6 days'
),
(
  'something-new',
  'Something new, still unnamed',
  'We''re heads-down on the next project and not ready to say what it is yet — not because we''re being coy, but because we''d rather show it once it actually looks like the thing we''re building instead of what it looks like six months out. What we can say: it''s the biggest thing we''ve taken on since MPSC Warriors, and the "notify me" list on the homepage is the first place we''ll say more.',
  true,
  now()
);
