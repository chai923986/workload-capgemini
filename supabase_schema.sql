-- ══════════════════════════════════════════════════════════
-- WORKLOAD MANAGER — Schema Supabase
-- Copiez-collez ce SQL dans :
-- Supabase Dashboard → SQL Editor → New Query → Run
-- ══════════════════════════════════════════════════════════

-- ── 1. TABLE CONSEILLERS ──
CREATE TABLE IF NOT EXISTS advisors (
  id          TEXT PRIMARY KEY DEFAULT gen_random_uuid()::TEXT,
  first_name  TEXT NOT NULL,
  last_name   TEXT NOT NULL,
  password    TEXT NOT NULL DEFAULT 'cap2026',
  team        TEXT NOT NULL DEFAULT 'fb',
  domain      TEXT,
  capacity    INTEGER DEFAULT 40,
  mat_id      TEXT DEFAULT 'import',
  color       TEXT DEFAULT '#2563EB',
  status      TEXT DEFAULT 'active',
  role        TEXT DEFAULT 'conseiller',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── 2. TABLE SAISIES WORKLOAD ──
CREATE TABLE IF NOT EXISTS entries (
  id          TEXT PRIMARY KEY DEFAULT gen_random_uuid()::TEXT,
  advisor_id  TEXT REFERENCES advisors(id) ON DELETE CASCADE,
  year        INTEGER DEFAULT 2026,
  month       TEXT,
  week        TEXT,
  liverable   TEXT,
  task        TEXT,
  qty         NUMERIC DEFAULT 1,
  workload    NUMERIC DEFAULT 0,
  comment     TEXT DEFAULT '',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── 3. TABLE KPI (données Excel importées) ──
CREATE TABLE IF NOT EXISTS kpi_data (
  id          SERIAL PRIMARY KEY,
  advisor_id  TEXT,
  year        INTEGER DEFAULT 2026,
  month       TEXT,
  week        TEXT,
  workload_h  NUMERIC DEFAULT 0,
  UNIQUE(advisor_id, week, year)
);

-- ── 4. TABLE COMPÉTENCES ──
CREATE TABLE IF NOT EXISTS competences (
  id      SERIAL PRIMARY KEY,
  name    TEXT NOT NULL,
  func    TEXT,
  min_lvl INTEGER DEFAULT 0,
  target  INTEGER DEFAULT 2
);

CREATE TABLE IF NOT EXISTS competence_scores (
  id          SERIAL PRIMARY KEY,
  person_name TEXT NOT NULL,
  person_title TEXT DEFAULT 'Conseiller',
  comp_id     INTEGER REFERENCES competences(id),
  score       INTEGER DEFAULT 0,
  year        INTEGER DEFAULT 2026,
  UNIQUE(person_name, comp_id, year)
);

-- ── 5. INDEX pour performances ──
CREATE INDEX IF NOT EXISTS idx_entries_advisor ON entries(advisor_id);
CREATE INDEX IF NOT EXISTS idx_entries_week ON entries(week);
CREATE INDEX IF NOT EXISTS idx_kpi_advisor_week ON kpi_data(advisor_id, week);

-- ── 6. ROW LEVEL SECURITY (sécurité) ──
ALTER TABLE advisors ENABLE ROW LEVEL SECURITY;
ALTER TABLE entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE kpi_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE competences ENABLE ROW LEVEL SECURITY;
ALTER TABLE competence_scores ENABLE ROW LEVEL SECURITY;

-- Politique : accès via la clé API (anon key)
CREATE POLICY "Allow all via anon" ON advisors FOR ALL USING (true);
CREATE POLICY "Allow all via anon" ON entries FOR ALL USING (true);
CREATE POLICY "Allow all via anon" ON kpi_data FOR ALL USING (true);
CREATE POLICY "Allow all via anon" ON competences FOR ALL USING (true);
CREATE POLICY "Allow all via anon" ON competence_scores FOR ALL USING (true);

-- ══════════════════════════════════════════════════════════
-- DONNÉES INITIALES — Conseillers
-- ══════════════════════════════════════════════════════════

INSERT INTO advisors (id, first_name, last_name, password, team, domain, capacity, mat_id, color, status, role)
VALUES
  ('redouan',        'Redouan',        'BASSOR',       'redouan123',  'rb', 'Transport',       40, 'transport',  '#2563EB', 'active', 'conseiller'),
  ('hasnaa',         'Hasnaa',         'ELHAJJI',      'hasnaa123',   'rb', 'Transport',       40, 'transport',  '#0891B2', 'active', 'conseiller'),
  ('issa',           'Issa',           'BENCHEIKH',    'issa123',     'rb', 'Export Algeria',  40, 'export',     '#374151', 'active', 'conseiller'),
  ('insaf',          'Insaf',          'ZOULAFI',      'insaf123',    'rb', 'Gestion de Crise',40, 'crise',      '#7C3AED', 'active', 'conseiller'),
  ('salma',          'Salma',          'BENALI',       'salma123',    'fb', 'Import',          40, 'import',     '#2563EB', 'active', 'conseiller'),
  ('soumia',         'Soumia',         'BELHAJ',       'soumia123',   'fb', 'Import',          40, 'import',     '#7C3AED', 'active', 'conseiller'),
  ('fatima_ez',      'Fatima Ezzahraa','BAYOUMY',      'fatima123',   'fb', 'Import',          40, 'import',     '#BE185D', 'active', 'conseiller'),
  ('najoua',         'Najoua',         'ALILOUTE',     'najoua123',   'rb', 'Transfert',       40, 'transfert',  '#059669', 'active', 'conseiller'),
  ('mouad',          'Mouad',          'EL ABOUDI',    'mouad123',    'fb', 'xP Export',       40, 'xp',         '#059669', 'active', 'conseiller'),
  ('kawtar',         'Kawtar',         'MOUSSAID',     'kawtar123',   'fb', 'xP Export',       40, 'xp',         '#D97706', 'active', 'conseiller'),
  ('chaimaa',        'Chaimaa',        'HABKI',        'chaimaa123',  'fb', 'xP Export',       40, 'xp',         '#DC2626', 'active', 'conseiller'),
  ('mohammed_dali',  'Mohammed',       'DALI',         'mohammed123', 'fb', 'xP Export',       40, 'xp',         '#374151', 'active', 'conseiller'),
  ('zineb',          'Zineb',          'EL-IDRISSI',   'zineb123',    'fb', 'xP Export',       40, 'xp',         '#7C3AED', 'active', 'conseiller'),
  ('mehdi',          'Mehdi',          'TAHRI',        'mehdi123',    'fb', 'xP Export',       40, 'xp',         '#0891B2', 'active', 'conseiller'),
  ('loay',           'Loay',           'MOKHTARI',     'loay123',     'fb', 'xF Export',       40, 'xf',         '#0891B2', 'active', 'conseiller'),
  ('mouna',          'Mouna',          'LAMRANI',      'mouna123',    'fb', 'xF Export',       40, 'xf',         '#059669', 'active', 'conseiller'),
  ('zaina',          'Zaina',          'ALAOUI',       'zaina123',    'fb', 'xF Export',       40, 'xf',         '#7C3AED', 'active', 'conseiller'),
  ('marwane',        'Marwane',        'CHERROUD',     'marwane123',  'fb', 'xF Export',       40, 'xf',         '#D97706', 'active', 'conseiller'),
  ('ahlam',          'Ahlam',          'HASSEN',       'ahlam123',    'ah', 'Ouverture de Flux',40,'of',         '#059669', 'active', 'conseiller'),
  ('sara',           'Sara',           'SABILI',       'sara123',     'ah', 'Ouverture de Flux',40,'of',         '#2563EB', 'active', 'conseiller'),
  ('khadija_benn',   'Khadija',        'BENNACIR',     'khadija123',  'ah', 'Ouverture de Flux',40,'of',         '#D97706', 'active', 'conseiller'),
  ('siham',          'Siham',          'MOUSSAOUI',    'siham123',    'ah', 'Ouverture de Flux',40,'of',         '#BE185D', 'active', 'conseiller'),
  ('houda',          'Houda',          'EL HARCHI',    'houda123',    'ah', 'Ouverture de Flux',40,'of',         '#D97706', 'active', 'conseiller'),
  ('youssra',        'Youssra',        'TAOUMY',       'youssra123',  'ah', 'Ouverture de Flux',40,'of',         '#374151', 'active', 'conseiller'),
  ('khadija_bay',    'Khadija',        'BAYROUK',      'khadijab123', 'ah', 'Ouverture de Flux',40,'of',         '#059669', 'active', 'conseiller'),
  ('imane',          'Imane',          'EL HADEG',     'imane123',    'ah', 'Ouverture de Flux',40,'of',         '#2563EB', 'active', 'conseiller'),
  ('salma_of',       'Salma',          'ILIOU',        'salmaof123',  'ah', 'Ouverture de Flux',40,'of',         '#7C3AED', 'active', 'conseiller'),
  ('doha',           'Doha',           'EL-IDRISSI',   'doha123',     'ah', 'Ouverture de Flux',40,'of',         '#DC2626', 'active', 'conseiller'),
  ('basma',          'Basma',          'AIT BOUMALLOUT','basma123',   'ah', 'Ouverture de Flux',40,'of',         '#059669', 'active', 'conseiller'),
  ('saad',           'Saad',           'BOUJADI',      'saad123',     'ah', 'Ouverture de Flux',40,'of',         '#D97706', 'active', 'conseiller'),
  ('ayoub',          'Ayoub',          'HACHOUCH',     'ayoub123',    'ah', 'Ouverture de Flux',40,'of',         '#0891B2', 'active', 'conseiller'),
  ('manager',        'Manager',        'CAPGEMINI',    'manager2026', 'all','Management',      40, 'import',     '#2563EB', 'active', 'manager')
ON CONFLICT (id) DO NOTHING;
