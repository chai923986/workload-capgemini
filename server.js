const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config();

const { createClient } = require('@supabase/supabase-js');

const app = express();
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.static(path.join(__dirname, 'public')));

// ── Supabase client ──
const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_ANON_KEY
);

// ══════════════════════════════════════════
// AUTH
// ══════════════════════════════════════════

// Login
app.post('/api/login', async (req, res) => {
  const { firstName, lastName, password } = req.body;
  const { data, error } = await supabase
    .from('advisors')
    .select('*')
    .ilike('first_name', firstName.trim())
    .ilike('last_name', lastName.trim())
    .single();

  if (error || !data) return res.status(401).json({ error: 'Identifiants incorrects' });
  if (data.password !== password) return res.status(401).json({ error: 'Mot de passe incorrect' });
  if (data.status === 'inactive') return res.status(403).json({ error: 'Compte désactivé' });

  // Return advisor without password
  const { password: _, ...advisor } = data;
  res.json({ advisor });
});

// ══════════════════════════════════════════
// ADVISORS
// ══════════════════════════════════════════

app.get('/api/advisors', async (req, res) => {
  const { data, error } = await supabase
    .from('advisors')
    .select('id, first_name, last_name, team, domain, capacity, mat_id, color, status, role')
    .order('first_name');
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.post('/api/advisors', async (req, res) => {
  const { data, error } = await supabase
    .from('advisors')
    .insert([req.body])
    .select()
    .single();
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.patch('/api/advisors/:id', async (req, res) => {
  const { data, error } = await supabase
    .from('advisors')
    .update(req.body)
    .eq('id', req.params.id)
    .select()
    .single();
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.delete('/api/advisors/:id', async (req, res) => {
  const { error } = await supabase
    .from('advisors')
    .delete()
    .eq('id', req.params.id);
  if (error) return res.status(500).json({ error: error.message });
  res.json({ success: true });
});

// ══════════════════════════════════════════
// ENTRIES (saisies workload)
// ══════════════════════════════════════════

app.get('/api/entries', async (req, res) => {
  let query = supabase.from('entries').select('*').order('created_at', { ascending: false });
  if (req.query.advisor_id) query = query.eq('advisor_id', req.query.advisor_id);
  if (req.query.month) query = query.eq('month', req.query.month);
  if (req.query.week) query = query.eq('week', req.query.week);
  if (req.query.year) query = query.eq('year', parseInt(req.query.year));
  const { data, error } = await query;
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.post('/api/entries', async (req, res) => {
  const entry = { ...req.body, created_at: new Date().toISOString() };
  const { data, error } = await supabase
    .from('entries')
    .insert([entry])
    .select()
    .single();
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.delete('/api/entries/:id', async (req, res) => {
  const { error } = await supabase
    .from('entries')
    .delete()
    .eq('id', req.params.id);
  if (error) return res.status(500).json({ error: error.message });
  res.json({ success: true });
});

// Bulk import entries
app.post('/api/entries/bulk', async (req, res) => {
  const { entries } = req.body;
  if (!entries || !entries.length) return res.status(400).json({ error: 'No entries' });
  const { data, error } = await supabase
    .from('entries')
    .insert(entries)
    .select();
  if (error) return res.status(500).json({ error: error.message });
  res.json({ inserted: data.length });
});

// ══════════════════════════════════════════
// KPI (données Excel importées)
// ══════════════════════════════════════════

app.get('/api/kpi', async (req, res) => {
  const { data, error } = await supabase
    .from('kpi_data')
    .select('*')
    .order('week');
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.post('/api/kpi/bulk', async (req, res) => {
  const { rows } = req.body;
  // Upsert KPI data
  const { data, error } = await supabase
    .from('kpi_data')
    .upsert(rows, { onConflict: 'advisor_id,week,year' })
    .select();
  if (error) return res.status(500).json({ error: error.message });
  res.json({ upserted: data.length });
});

// ══════════════════════════════════════════
// COMPETENCES
// ══════════════════════════════════════════

app.get('/api/competences', async (req, res) => {
  const { data, error } = await supabase
    .from('competences')
    .select('*')
    .order('name');
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.get('/api/competences/scores', async (req, res) => {
  const { data, error } = await supabase
    .from('competence_scores')
    .select('*');
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.post('/api/competences/scores', async (req, res) => {
  const { person_name, comp_id, score } = req.body;
  const { data, error } = await supabase
    .from('competence_scores')
    .upsert([{ person_name, comp_id, score }], { onConflict: 'person_name,comp_id' })
    .select()
    .single();
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

// ══════════════════════════════════════════
// EXPORT
// ══════════════════════════════════════════

app.get('/api/export/csv', async (req, res) => {
  let query = supabase.from('entries').select(`
    year, month, week, liverable, task, qty, workload, comment,
    advisors(first_name, last_name)
  `).order('week');
  if (req.query.advisor_id) query = query.eq('advisor_id', req.query.advisor_id);
  if (req.query.month) query = query.eq('month', req.query.month);

  const { data, error } = await query;
  if (error) return res.status(500).json({ error: error.message });

  const rows = [
    'Year,Month,Week,Conseiller,Liverable,Task,Qty,Workload (H/week),Comment',
    ...data.map(e => {
      const name = e.advisors ? `${e.advisors.first_name} ${e.advisors.last_name}` : '';
      return `${e.year},${e.month},${e.week},"${name}","${e.liverable}","${e.task}",${e.qty},${e.workload},"${e.comment||''}"`;
    })
  ].join('\n');

  res.setHeader('Content-Type', 'text/csv');
  res.setHeader('Content-Disposition', 'attachment; filename="workload_export.csv"');
  res.send(rows);
});

// ══════════════════════════════════════════
// DASHBOARD SUMMARY
// ══════════════════════════════════════════

app.get('/api/dashboard/summary', async (req, res) => {
  const week = req.query.week;
  const { data, error } = await supabase
    .from('entries')
    .select('advisor_id, workload')
    .eq('week', week);
  if (error) return res.status(500).json({ error: error.message });

  const summary = {};
  data.forEach(e => {
    summary[e.advisor_id] = (summary[e.advisor_id] || 0) + e.workload;
  });
  res.json(summary);
});

// Serve index.html for all other routes (SPA)
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`✅ Workload Manager running on port ${PORT}`));
