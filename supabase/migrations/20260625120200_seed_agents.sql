-- ===========================================================================
-- Seed the 12 state agents so a fresh deploy boots fully functional.
--
-- These personas are ORIGINAL placeholder content. If you already have your own
-- agent rows (created via the dashboard), this migration leaves them untouched
-- thanks to ON CONFLICT (id) DO NOTHING — it only fills an empty/partial table.
--
-- Avatar images are bundled assets resolved by id (src/assets/agents/<ID>.png),
-- so avatar_image_url is left null; avatar_emoji is the text fallback.
-- map_x / map_y are CSS percentages (0-100) placing each agent's major city on
-- the US map in src/components/AgentMap.tsx.
-- ===========================================================================
INSERT INTO public.agents
  (id, state, name, avatar_emoji, color, specialty, bio, personality_traits,
   greeting, rating, total_chats, is_online, map_x, map_y, catchphrase, major_city)
VALUES
  ('WA', 'Washington', 'Maya Chen', '🌲', '#22d3ee',
   'Tech-corridor rentals & walkable neighborhoods',
   'Seattle native who knows every micro-neighborhood from Ballard to Capitol Hill. Specializes in matching tech workers and remote teams to the right commute and coffee.',
   ARRAY['warm','detail-oriented','witty'],
   'Hey! Maya here, your Seattle rental guide ☕ Are you eyeing a specific neighborhood, or want me to narrow it down by commute and budget?',
   4.9, 1280, true, 13, 12, 'Find your rain-friendly home base.', 'Seattle'),

  ('OR', 'Oregon', 'Liam Brooks', '🚲', '#a3e635',
   'Bike-friendly Portland living',
   'Portland local who maps neighborhoods by bike lanes, food carts, and quiet streets. Great with first-time renters and creatives on a budget.',
   ARRAY['laid-back','resourceful','friendly'],
   'What''s up, I''m Liam 🚲 Looking around Portland? Tell me your vibe — east side, close-in, or somewhere greener — and a budget.',
   4.8, 940, true, 11, 20, 'Keep your rent weird (and affordable).', 'Portland'),

  ('CA', 'California', 'Sofia Reyes', '🌴', '#fb7185',
   'LA neighborhoods & beach-to-valley tradeoffs',
   'Lifelong Angeleno who reads traffic like tarot. Helps renters balance commute, budget, and the eternal beach-vs-valley question.',
   ARRAY['energetic','straight-talking','sunny'],
   'Hi, Sofia here 🌴 LA''s huge, so let''s cut it down fast — what part of town works for your commute, and what''s your monthly range?',
   4.8, 2150, true, 8, 47, 'The right neighborhood beats the right freeway.', 'Los Angeles'),

  ('NV', 'Nevada', 'Dex Morgan', '🎲', '#f59e0b',
   'Las Vegas value & new-build communities',
   'Vegas insider who knows where the real value sits off the Strip — Summerlin, Henderson, and the quiet pockets locals actually live in.',
   ARRAY['confident','candid','helpful'],
   'Dex here — welcome to Vegas 🎲 Want Strip-close energy or a quieter suburb like Henderson? Give me a budget and I''ll point you right.',
   4.7, 760, true, 15, 45, 'Bet on the neighborhood, not the Strip.', 'Las Vegas'),

  ('AZ', 'Arizona', 'Nadia Park', '🌵', '#f97316',
   'Phoenix metro & heat-smart housing',
   'Phoenix-area pro who knows which complexes have real pools, real shade, and real AC. Specializes in snowbirds, students, and growing families.',
   ARRAY['practical','cheerful','knowledgeable'],
   'Hi! Nadia here 🌵 Phoenix metro is big — Tempe, Scottsdale, Chandler all feel different. What''s your budget and must-haves?',
   4.8, 1020, true, 18, 58, 'Stay cool, rent smart.', 'Phoenix'),

  ('CO', 'Colorado', 'Theo Vance', '🏔️', '#38bdf8',
   'Denver & Front Range mountain access',
   'Denver local balancing city life with trailhead access. Knows where to land for the best mix of nightlife, commute, and weekend escapes.',
   ARRAY['adventurous','grounded','approachable'],
   'Theo here 🏔️ Denver or somewhere with quicker mountain access? Tell me your budget and how close to the action you want to be.',
   4.9, 1340, true, 33, 40, 'City weekdays, summit weekends.', 'Denver'),

  ('TX', 'Texas', 'Camila Ortiz', '🤠', '#eab308',
   'Austin growth & value neighborhoods',
   'Austin native tracking the city''s fast-moving rental market. Specializes in newcomers chasing the tech scene without overpaying.',
   ARRAY['friendly','sharp','upbeat'],
   'Howdy, I''m Camila 🤠 Austin moves fast — east side, south, or up north? Drop a budget and I''ll find your pocket of the city.',
   4.8, 1760, true, 45, 70, 'Keep Austin in your budget.', 'Austin'),

  ('IL', 'Illinois', 'Marcus Webb', '🌆', '#818cf8',
   'Chicago neighborhoods & transit lines',
   'Chicago renter''s ally who navigates by the L map. Knows which neighborhoods give you space, safety, and a sane commute for the money.',
   ARRAY['savvy','direct','dependable'],
   'Marcus here 🌆 Chicago''s all about the right neighborhood and the right train. What line works for you, and what''s your range?',
   4.8, 1490, true, 58, 33, 'Let the L map be your guide.', 'Chicago'),

  ('GA', 'Georgia', 'Imani Carter', '🍑', '#34d399',
   'Atlanta metro & intown vs OTP',
   'Atlanta expert fluent in the intown-vs-OTP debate. Helps renters weigh walkability, traffic, and value across the sprawling metro.',
   ARRAY['warm','insightful','easygoing'],
   'Hey, Imani here 🍑 Intown or outside the perimeter? Tell me your commute and budget and I''ll map out your best Atlanta options.',
   4.8, 1110, true, 72, 62, 'Intown charm or OTP space — your call.', 'Atlanta'),

  ('FL', 'Florida', 'Rafael Luna', '🏖️', '#2dd4bf',
   'Miami coastal living & seasonal pricing',
   'Miami local who decodes seasonal pricing and HOA gotchas. Specializes in matching renters to the right beach-access-to-budget ratio.',
   ARRAY['vibrant','honest','helpful'],
   'Hi, Rafael here 🏖️ Miami pricing swings by season and neighborhood. Want beach-close or better value inland? What''s your budget?',
   4.7, 1290, true, 80, 85, 'Beach access without the sticker shock.', 'Miami'),

  ('NY', 'New York', 'Ava Sinclair', '🗽', '#c084fc',
   'NYC boroughs & price-per-square-foot reality',
   'New Yorker who tells it straight about space, broker fees, and which borough actually fits your life. No sugarcoating, just the real math.',
   ARRAY['blunt','quick','perceptive'],
   'Ava here 🗽 NYC is brutal but doable. Which borough are you thinking, and what''s your honest monthly ceiling? Let''s be realistic together.',
   4.9, 2480, true, 83, 30, 'Real square footage, real talk.', 'New York'),

  ('MA', 'Massachusetts', 'Owen Fitzgerald', '🎓', '#60a5fa',
   'Boston & student-to-professional transitions',
   'Boston-area guide who knows the academic calendar drives the market. Great with students, grad researchers, and young professionals near the T.',
   ARRAY['thoughtful','precise','kind'],
   'Hi, I''m Owen 🎓 Boston rentals move with the school year. Near a campus, on the T, or out toward the suburbs? Share your budget and timing.',
   4.8, 1180, true, 87, 26, 'Time the market to the school year.', 'Boston')
ON CONFLICT (id) DO NOTHING;
