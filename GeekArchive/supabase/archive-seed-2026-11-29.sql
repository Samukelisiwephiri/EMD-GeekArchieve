-- Archive update (2026-11-29): adds FraudLens and SafeBank to the built-in projects and
-- hides the UbuntuAid / MzansiFleet placeholders they replace. The app plays their demo
-- videos from public/ (matched by slug). Safe to run more than once. Same as schema.sql.
insert into public.prototypes
  (slug, title, aliases, summary, description, tech_stack, domain, is_illustrative,
   completion_pct, suggested_price, included_tailoring)
values
  (
    'imbewu-learn',
    'Imbewu Learn',
    '{}',
    'AI-powered learning that preserves Indigenous knowledge across generations.',
    'Imbewu Learn is an AI-powered educational platform designed to preserve indigenous and generational knowledge and make it accessible to younger generations. The platform enables knowledge holders to digitally contribute cultural knowledge, while Imbewu Ask allows users to ask questions about traditions, languages, cultural practices and everyday indigenous knowledge. The platform aims to provide culturally relevant responses based on the user''s cultural background and context. By combining AI with community-driven knowledge preservation, Imbewu Learn creates an interactive bridge between generations and helps ensure valuable African knowledge is not lost. Its vision is to grow from South Africa to a broader African platform for preserving, discovering and learning from indigenous knowledge.',
    array['AI'],
    'Education & Indigenous Knowledge',
    false,
    null,
    null,
    '{}'
  ),
  (
    'reka-loka',
    'RekaLoka',
    array['Reka Local'],
    'An inclusive local marketplace that helps vendors grow and sell independently.',
    'RekaLoka is an inclusive, vendor-first digital marketplace that connects local vendors, informal traders, home growers and customers through one platform for buying and selling products and services. Its main purpose is to empower entrepreneurs with disabilities, particularly visually impaired business owners, by giving them accessible tools to manage and grow their businesses independently.',
    '{}',
    'Inclusive Local Commerce',
    false,
    null,
    null,
    '{}'
  ),
  (
    'hlokomela-ai',
    'Hlokomela AI',
    '{}',
    'Civic infrastructure monitoring that connects community reports, AI, and IoT sensors.',
    'Hlokomela AI is an AI-powered civic infrastructure platform that connects communities, municipalities and IoT devices in one system. Community members can report infrastructure problems through a digital platform, while AI assists with analysing and categorising reports, including images, to help identify potential issues and prioritise them. Its IoT component uses physical sensors connected to an ESP32 to monitor infrastructure conditions and send real-time readings to a dashboard. Municipalities can view community reports and sensor data through a dedicated dashboard, allowing them to identify issues, monitor infrastructure and respond more efficiently. The platform creates a continuous feedback loop: communities report problems, AI helps interpret the information, IoT devices provide real-time data, and municipalities use the combined information to make informed decisions and take action. It can expand to additional municipalities and infrastructure use cases as the business grows.',
    array['AI', 'IoT', 'ESP32'],
    'Civic Infrastructure & IoT',
    false,
    null,
    null,
    '{}'
  ),
  (
    'inkanini-rs485',
    'Inkanini RS485',
    '{}',
    'An industrial OT intrusion-detection firewall with live RS485 bus monitoring.',
    'Inkanini RS485 is an industrial operational technology (OT) intrusion detection firewall and RS485 bus telemetry monitoring system built by Team Embedded Intelligence for HackSecure 2026. It protects industrial RS485 serial communication lines and perimeter/sensor nodes from unauthorized write attacks and physical line faults, pairing hardware-level isolation with a live web monitoring dashboard.',
    array['RS485', 'OT security', 'Web dashboard'],
    'Industrial OT Security & Telemetry',
    false,
    null,
    null,
    '{}'
  ),
  (
    'example-kasi-ledger',
    'KasiLedger',
    '{}',
    'An illustrative mobile stock and customer-credit tracker for neighborhood shops.',
    'Illustrative example concept: a mobile-friendly tool for a neighborhood shop to record stock, sales, and customer credit in one place. This sample package shows how an existing project could be tailored for a local business.',
    '{}',
    'SMME Commerce & Local Retail',
    true,
    70,
    14500,
    array['Low-data stock and credit flows', 'Custom product and category list', 'Shop handover and usage guide']
  ),
  (
    'example-fraud-lens',
    'FraudLens',
    '{}',
    'A cybersecurity prototype helping South African SMMEs identify invoice fraud, suspicious supplier banking changes, and social engineering indicators.',
    'FraudLens is a cybersecurity-focused hackathon prototype designed to help South African small, medium and micro enterprises (SMMEs) identify potential invoice fraud, suspicious supplier banking changes, and social engineering indicators. Developed during the HackSecure Innovation Challenge 2026, FraudLens explores how accessible digital tools can help small businesses make safer payment decisions without requiring advanced cybersecurity knowledge. The solution focuses on affordability, usability, and practical fraud prevention for businesses with limited security resources. Project status: Completed hackathon demonstration prototype. FraudLens is not a production-ready financial security service.',
    array['Cybersecurity', 'Invoice fraud', 'SMME safety'],
    'Cybersecurity & SMME Safety',
    false,
    null,
    null,
    '{}'
  ),
  (
    'example-safe-bank',
    'SafeBank',
    '{}',
    'A fintech prototype helping South Africans budget, save, learn, and make safer financial decisions.',
    'SafeBank is a fintech prototype developed by Team Finovators for the FNB App of the Year challenge. The project explores how digital technology can make financial management more accessible, understandable, and secure for South Africans. SafeBank brings together budgeting, savings, financial education, and scam awareness in a single user-friendly experience. Our vision is to help users not only manage their money, but also develop the knowledge and confidence to make safer financial decisions. Project status: Hackathon prototype. SafeBank is not a licensed banking platform and does not provide real banking services.',
    array['Budgeting', 'Financial education', 'Scam awareness'],
    'Fintech & Financial Inclusion',
    false,
    null,
    null,
    '{}'
  )
on conflict (slug) do update set
  title = excluded.title,
  aliases = excluded.aliases,
  summary = excluded.summary,
  description = excluded.description,
  tech_stack = excluded.tech_stack,
  domain = excluded.domain,
  is_illustrative = excluded.is_illustrative,
  completion_pct = excluded.completion_pct,
  suggested_price = excluded.suggested_price,
  included_tailoring = excluded.included_tailoring,
  active = true;

-- Placeholders replaced by FraudLens and SafeBank: keep the rows (pods may point at them)
-- but stop showing them.
update public.prototypes set active = false
 where slug in ('example-ubuntu-aid', 'example-mzansi-fleet');
