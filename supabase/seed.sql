-- F5: fish domain data seed (species / variants / personality traits).
-- Spec: docs/specs/2026-08-30-f5-fish-domain-data.md
--
-- IMPORTANT: apply against the `postgres` database, NOT `_supabase`.
-- GoTrue (supabase-auth) lives in `postgres`; its migrations populate
-- `auth.uid()` / `auth.role()` RLS helpers there. _supabase has none
-- of those helpers, so the policies below would always deny. See
-- commits 60fa6545 (F3) and 422fd972 (F4) for the prior lessons.
--
-- Apply after the F3 + F4 migrations have run (those create the
-- profiles and tanks rows; F5 does not depend on them logically
-- but the spec recommends applying in order for clarity).
--
-- The F5 migration owns table definitions and RLS. This file is only the
-- reference catalogue and is safe to execute repeatedly after that migration.

-- ============================================================
-- personality_traits (4 reference rows, UUIDs consumed by F6 fish.traits)
-- ============================================================
insert into public.personality_traits
  (id, code, name_zh, name_en, description, behavior_hint)
values
  ('5f19d1f0-14d0-4e6a-9d0e-1bf389850001', 'bold',    '大胆', 'Bold',    '这条鱼对玩家的在场反应直接,靠近时游得更急,常浮到水面',         '{"swim_speed":"fast","surface_preference":"high","reaction_radius":"large"}'),
  ('5f19d1f0-14d0-4e6a-9d0e-1bf389850002', 'shy',     '害羞', 'Shy',     '这条鱼倾向躲在装饰物后,玩家靠近时游远',                          '{"swim_speed":"slow","surface_preference":"low","reaction_radius":"small"}'),
  ('5f19d1f0-14d0-4e6a-9d0e-1bf389850003', 'curious', '好奇', 'Curious', '这条鱼被移动的物体吸引,会主动游向光标或装饰',                 '{"swim_speed":"medium","surface_preference":"mid","reaction_radius":"large"}'),
  ('5f19d1f0-14d0-4e6a-9d0e-1bf389850004', 'lazy',    '慵懒', 'Lazy',    '这条鱼动得少,常停在缸中段,只在喂食时明显动',                    '{"swim_speed":"slow","surface_preference":"mid","reaction_radius":"small"}')
on conflict (code) do update set
  id = excluded.id,
  name_zh = excluded.name_zh,
  name_en = excluded.name_en,
  description = excluded.description,
  behavior_hint = excluded.behavior_hint;

-- ============================================================
-- fish_species (8 curated rows)
-- ============================================================
insert into public.fish_species
  (id, common_name_zh, common_name_en, scientific_name, asset_base_path, preferred_temp_min, preferred_temp_max, growth_days_to_juvenile, growth_days_to_adult)
values
  ('goldfish', '金鱼',   'Goldfish',       'Carassius auratus',         'assets/fish/goldfish/', 18.0, 28.0,  7, 21),
  ('guppy',    '孔雀鱼', 'Guppy',          'Poecilia reticulata',       'assets/fish/guppy/',    22.0, 28.0,  7, 21),
  ('tropical', '热带鱼', 'Tropical fish',  'Paracheirodon innesi',      'assets/fish/tropical/', 24.0, 28.0,  7, 21),
  ('betta',    '斗鱼',   'Betta',          'Betta splendens',           'assets/fish/betta/',    24.0, 30.0,  7, 21),
  ('koi',      '锦鲤',   'Koi',            'Cyprinus rubrofuscus',      'assets/fish/koi/',      16.0, 28.0, 14, 42),
  ('puffer',   '河豚',   'Puffer',         'Tetraodon nigroviridis',    'assets/fish/puffer/',   24.0, 28.0, 14, 42),
  ('angel',    '神仙鱼', 'Angelfish',      'Pterophyllum scalare',      'assets/fish/angel/',    24.0, 30.0, 14, 42),
  ('tetra',    '灯科鱼', 'Tetra',          'Paracheirodon axelrodi',    'assets/fish/tetra/',    22.0, 28.0,  7, 21)
on conflict (id) do update set
  common_name_zh = excluded.common_name_zh,
  common_name_en = excluded.common_name_en,
  scientific_name = excluded.scientific_name,
  asset_base_path = excluded.asset_base_path,
  preferred_temp_min = excluded.preferred_temp_min,
  preferred_temp_max = excluded.preferred_temp_max,
  growth_days_to_juvenile = excluded.growth_days_to_juvenile,
  growth_days_to_adult = excluded.growth_days_to_adult;

-- ============================================================
-- fish_variants (3-4 per species, 26 total)
-- ============================================================
insert into public.fish_variants
  (id, species_id, variant_label, color_hex, asset_filename)
values
  -- goldfish
  ('goldfish_classic', 'goldfish', '经典金', '#E6A23C', 'goldfish_classic.png'),
  ('goldfish_red',    'goldfish', '红帽',   '#C0392B', 'goldfish_red.png'),
  ('goldfish_calico',  'goldfish', '五花',   '#D4A574', 'goldfish_calico.png'),
  -- guppy
  ('guppy_classic',    'guppy',    '经典',   '#5BA8B5', 'guppy_classic.png'),
  ('guppy_sunset',     'guppy',    '日落',   '#D4A574', 'guppy_sunset.png'),
  ('guppy_blue',       'guppy',    '蓝调',   '#3A7BD5', 'guppy_blue.png'),
  ('guppy_green',      'guppy',    '青绿',   '#7E9B7E', 'guppy_green.png'),
  -- tropical (neon tetra)
  ('tropical_neon',    'tropical', '霓虹',   '#5BA8B5', 'tropical_neon.png'),
  ('tropical_black',   'tropical', '黑裙',   '#1A2733', 'tropical_black.png'),
  ('tropical_red',     'tropical', '红衣',   '#C0392B', 'tropical_red.png'),
  -- betta
  ('betta_red',        'betta',    '红斗',   '#C0392B', 'betta_red.png'),
  ('betta_blue',       'betta',    '蓝斗',   '#3A7BD5', 'betta_blue.png'),
  ('betta_butterfly',  'betta',    '蝶尾',   '#D4A574', 'betta_butterfly.png'),
  ('betta_crown',      'betta',    '冠尾',   '#7E9B7E', 'betta_crown.png'),
  -- koi
  ('koi_kohaku',       'koi',      '红白',   '#E8EEF2', 'koi_kohaku.png'),
  ('koi_sanke',        'koi',      '三色',   '#1A2733', 'koi_sanke.png'),
  ('koi_showa',        'koi',      '昭和',   '#0E1620', 'koi_showa.png'),
  -- puffer
  ('puffer_green',     'puffer',   '绿河豚', '#7E9B7E', 'puffer_green.png'),
  ('puffer_figure8',   'puffer',   '八字',   '#D4A574', 'puffer_figure8.png'),
  ('puffer_dwarf',     'puffer',   '迷你',   '#5BA8B5', 'puffer_dwarf.png'),
  -- angel
  ('angel_silver',     'angel',    '银',     '#E8EEF2', 'angel_silver.png'),
  ('angel_marble',     'angel',    '大理石', '#8A9BA8', 'angel_marble.png'),
  ('angel_koi',        'angel',    '云石',   '#D4A574', 'angel_koi.png'),
  -- tetra
  ('tetra_neon',       'tetra',    '霓虹',   '#5BA8B5', 'tetra_neon.png'),
  ('tetra_cardinal',   'tetra',    '红衣',   '#C0392B', 'tetra_cardinal.png'),
  ('tetra_glow',       'tetra',    '日光',   '#D4A574', 'tetra_glow.png')
on conflict (id) do update set
  species_id = excluded.species_id,
  variant_label = excluded.variant_label,
  color_hex = excluded.color_hex,
  asset_filename = excluded.asset_filename;
