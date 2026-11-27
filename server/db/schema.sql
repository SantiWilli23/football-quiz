CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  avatar TEXT,
  avatar_config TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS groups_t (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  avatar TEXT,
  invite_code TEXT UNIQUE NOT NULL,
  created_by INTEGER NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS group_members (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  joined_at TEXT NOT NULL DEFAULT (datetime('now')),
  rival_id INTEGER REFERENCES users(id),
  UNIQUE(group_id, user_id)
);

CREATE TABLE IF NOT EXISTS questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  question TEXT NOT NULL,
  category TEXT NOT NULL,
  difficulty TEXT NOT NULL,
  option_a TEXT NOT NULL,
  option_b TEXT NOT NULL,
  option_c TEXT NOT NULL,
  option_d TEXT NOT NULL,
  correct_answer TEXT NOT NULL CHECK (correct_answer IN ('a','b','c','d')),
  scheduled_date TEXT NOT NULL,
  slot INTEGER NOT NULL DEFAULT 1,
  UNIQUE(scheduled_date, slot)
);

CREATE INDEX IF NOT EXISTS idx_questions_date ON questions(scheduled_date);

CREATE TABLE IF NOT EXISTS answers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  question_id INTEGER NOT NULL REFERENCES questions(id),
  answer TEXT NOT NULL CHECK (answer IN ('a','b','c','d')),
  is_correct INTEGER NOT NULL,
  points INTEGER NOT NULL DEFAULT 0,
  answered_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, question_id)
);

CREATE INDEX IF NOT EXISTS idx_answers_user ON answers(user_id);
CREATE INDEX IF NOT EXISTS idx_group_members_group ON group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_group_members_user ON group_members(user_id);

CREATE TABLE IF NOT EXISTS bonus_questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  prompt TEXT NOT NULL,
  scheduled_date TEXT UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS bonus_votes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  bonus_question_id INTEGER NOT NULL REFERENCES bonus_questions(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  voter_id INTEGER NOT NULL REFERENCES users(id),
  voted_for_id INTEGER NOT NULL REFERENCES users(id),
  voted_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(bonus_question_id, group_id, voter_id)
);

CREATE INDEX IF NOT EXISTS idx_bonus_votes_lookup ON bonus_votes(bonus_question_id, group_id);

CREATE TABLE IF NOT EXISTS special_questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  type TEXT NOT NULL CHECK (type IN ('quien_es_mas', 'que_prefieres')),
  prompt TEXT NOT NULL,
  option_a TEXT,
  option_b TEXT,
  scheduled_date TEXT NOT NULL,
  UNIQUE(type, scheduled_date)
);

CREATE TABLE IF NOT EXISTS special_answers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  special_question_id INTEGER NOT NULL REFERENCES special_questions(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  answer_value TEXT NOT NULL,
  answered_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(special_question_id, group_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_special_answers_lookup ON special_answers(special_question_id, group_id);

CREATE TABLE IF NOT EXISTS personality_questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  personality_name TEXT NOT NULL,
  prompt_template TEXT NOT NULL,
  option_a TEXT NOT NULL,
  option_b TEXT NOT NULL,
  option_c TEXT NOT NULL,
  option_d TEXT NOT NULL,
  scheduled_date TEXT NOT NULL,
  UNIQUE(group_id, scheduled_date)
);

CREATE INDEX IF NOT EXISTS idx_special_questions_date ON special_questions(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_personality_questions_date ON personality_questions(scheduled_date);

CREATE TABLE IF NOT EXISTS personality_answers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  personality_question_id INTEGER NOT NULL REFERENCES personality_questions(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  answer TEXT NOT NULL CHECK (answer IN ('a','b','c','d')),
  answered_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(personality_question_id, group_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_personality_answers_lookup ON personality_answers(personality_question_id, group_id);

CREATE TABLE IF NOT EXISTS mode_b_predictions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  question_kind TEXT NOT NULL CHECK (question_kind IN ('quien_es_mas', 'que_prefieres', 'personalidad', 'grupal')),
  question_id INTEGER NOT NULL,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  predicted_value TEXT NOT NULL,
  predicted_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(question_kind, question_id, group_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_mode_b_predictions_lookup ON mode_b_predictions(question_kind, question_id, group_id);

CREATE TABLE IF NOT EXISTS mode_b_reactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  question_kind TEXT NOT NULL CHECK (question_kind IN ('quien_es_mas', 'que_prefieres', 'personalidad', 'grupal')),
  question_id INTEGER NOT NULL,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  emoji TEXT NOT NULL,
  reacted_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(question_kind, question_id, group_id, user_id, emoji)
);

CREATE INDEX IF NOT EXISTS idx_mode_b_reactions_lookup ON mode_b_reactions(question_kind, question_id, group_id);

CREATE TABLE IF NOT EXISTS mode_b_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  scheduled_date TEXT NOT NULL,
  answered_count INTEGER NOT NULL DEFAULT 0,
  correct_predictions INTEGER NOT NULL DEFAULT 0,
  points INTEGER NOT NULL DEFAULT 0,
  settled_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, group_id, scheduled_date)
);

CREATE INDEX IF NOT EXISTS idx_mode_b_scores_group ON mode_b_scores(group_id, scheduled_date);
CREATE INDEX IF NOT EXISTS idx_mode_b_scores_user ON mode_b_scores(user_id);

CREATE TABLE IF NOT EXISTS group_questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  author_id INTEGER NOT NULL REFERENCES users(id),
  prompt TEXT NOT NULL,
  option_a TEXT NOT NULL,
  option_b TEXT NOT NULL,
  option_c TEXT,
  option_d TEXT,
  scheduled_date TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(group_id, scheduled_date)
);

CREATE TABLE IF NOT EXISTS group_question_answers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_question_id INTEGER NOT NULL REFERENCES group_questions(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  answer TEXT NOT NULL CHECK (answer IN ('a','b','c','d')),
  answered_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(group_question_id, group_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_group_questions_date ON group_questions(group_id, scheduled_date);
CREATE INDEX IF NOT EXISTS idx_group_question_answers_lookup ON group_question_answers(group_question_id, group_id);

CREATE TABLE IF NOT EXISTS app_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS push_subscriptions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  endpoint TEXT UNIQUE NOT NULL,
  p256dh TEXT NOT NULL,
  auth TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_push_subscriptions_user ON push_subscriptions(user_id);

CREATE TABLE IF NOT EXISTS push_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  scheduled_date TEXT UNIQUE NOT NULL,
  sent_count INTEGER NOT NULL DEFAULT 0,
  sent_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS group_question_bank (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  author_id INTEGER NOT NULL REFERENCES users(id),
  prompt TEXT NOT NULL,
  option_a TEXT NOT NULL,
  option_b TEXT NOT NULL,
  option_c TEXT,
  option_d TEXT,
  used_on TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_group_question_bank_pending ON group_question_bank(group_id, used_on);

CREATE TABLE IF NOT EXISTS duel_questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  question TEXT UNIQUE NOT NULL,
  option_a TEXT NOT NULL,
  option_b TEXT NOT NULL,
  option_c TEXT NOT NULL,
  option_d TEXT NOT NULL,
  correct_answer TEXT NOT NULL CHECK (correct_answer IN ('a','b','c','d')),
  difficulty TEXT NOT NULL DEFAULT 'dificil' CHECK (difficulty IN ('dificil','ultra','demonio'))
);

CREATE TABLE IF NOT EXISTS duels (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  challenger_id INTEGER NOT NULL REFERENCES users(id),
  opponent_id INTEGER NOT NULL REFERENCES users(id),
  question_ids TEXT NOT NULL,
  difficulty TEXT NOT NULL DEFAULT 'dificil' CHECK (difficulty IN ('dificil','ultra','demonio')),
  challenger_correct INTEGER,
  opponent_correct INTEGER,
  winner_id INTEGER REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'esperando' CHECK (status IN ('esperando', 'terminado')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  resolved_at TEXT,
  challenger_wildcard INTEGER NOT NULL DEFAULT 0,
  opponent_wildcard INTEGER NOT NULL DEFAULT 0,
  tournament_match_id INTEGER REFERENCES duel_tournament_matches(id)
);

CREATE INDEX IF NOT EXISTS idx_duels_group ON duels(group_id, status);
CREATE INDEX IF NOT EXISTS idx_duels_players ON duels(challenger_id, opponent_id);

CREATE TABLE IF NOT EXISTS duel_answers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  duel_id INTEGER NOT NULL REFERENCES duels(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  question_id INTEGER NOT NULL REFERENCES duel_questions(id),
  answer TEXT NOT NULL CHECK (answer IN ('a','b','c','d')),
  is_correct INTEGER NOT NULL,
  answered_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(duel_id, user_id, question_id)
);

-- Torneo de duelos: bracket de eliminación directa dentro de un grupo. Cada
-- cruce del bracket (duel_tournament_matches) es, en el fondo, un duelo
-- normal de la tabla `duels` de arriba — se identifica con
-- duels.tournament_match_id para que al resolverse dispare el avance de
-- ronda (ver server/routes/duel-tournaments.js).
CREATE TABLE IF NOT EXISTS duel_tournaments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  name TEXT NOT NULL,
  difficulty TEXT NOT NULL DEFAULT 'dificil',
  status TEXT NOT NULL DEFAULT 'abierto' CHECK (status IN ('abierto', 'en_curso', 'terminado')),
  created_by INTEGER NOT NULL REFERENCES users(id),
  champion_id INTEGER REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS duel_tournament_players (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tournament_id INTEGER NOT NULL REFERENCES duel_tournaments(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  joined_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(tournament_id, user_id)
);

CREATE TABLE IF NOT EXISTS duel_tournament_matches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tournament_id INTEGER NOT NULL REFERENCES duel_tournaments(id),
  round INTEGER NOT NULL,
  slot INTEGER NOT NULL,
  player_a_id INTEGER REFERENCES users(id),
  player_b_id INTEGER REFERENCES users(id),
  duel_id INTEGER REFERENCES duels(id),
  winner_id INTEGER REFERENCES users(id),
  decided_by_coin INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_tourn_matches_tournament ON duel_tournament_matches(tournament_id, round);
CREATE INDEX IF NOT EXISTS idx_tourn_players_tournament ON duel_tournament_players(tournament_id);

-- "Fulbodle": un jugador real secreto por día, igual para todos (elegido
-- determinísticamente a partir de la fecha, ver server/routes/wordle.js —
-- no hace falta guardar cuál es, se recalcula solo). Cada intento de cada
-- usuario queda acá — wordle_results guarda el resultado final una sola vez
-- por persona por día, para que sume al ranking del grupo como cualquier
-- otro puntaje.
-- "league" separa el jugador secreto general ('global') del de cada liga
-- (premier/laliga/seriea/bundesliga) — cada una tiene su propio secreto del
-- día y su propio resultado, por eso entra en la UNIQUE de ambas tablas.
CREATE TABLE IF NOT EXISTS wordle_guesses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  league TEXT NOT NULL DEFAULT 'global',
  attempt_number INTEGER NOT NULL,
  guess_name TEXT NOT NULL,
  is_correct INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, date, league, attempt_number)
);

CREATE TABLE IF NOT EXISTS wordle_results (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  league TEXT NOT NULL DEFAULT 'global',
  attempts INTEGER NOT NULL,
  points INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, date, league)
);

CREATE INDEX IF NOT EXISTS idx_wordle_guesses_user_date ON wordle_guesses(user_id, date);
CREATE INDEX IF NOT EXISTS idx_wordle_results_date ON wordle_results(date);

-- Quiniela semanal: predicción de resultado exacto sobre partidos reales
-- (misma API externa que ya usa Fútbol en vivo — ver server/utils/football-api.js).
-- No hay corrector automático: se resuelve "perezoso", igual que el walkover
-- de Liga Online DT — cada vez que alguien pide sus predicciones, las que ya
-- tienen resultado real se puntúan ahí mismo y quedan marcadas (scored),
-- para no recalcular de nuevo.
CREATE TABLE IF NOT EXISTS quiniela_predictions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  league TEXT NOT NULL,
  fixture_id INTEGER NOT NULL,
  fixture_date TEXT NOT NULL,
  home_team TEXT NOT NULL,
  away_team TEXT NOT NULL,
  predicted_home INTEGER NOT NULL,
  predicted_away INTEGER NOT NULL,
  actual_home INTEGER,
  actual_away INTEGER,
  points INTEGER,
  scored INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, fixture_id)
);

CREATE INDEX IF NOT EXISTS idx_quiniela_user_date ON quiniela_predictions(user_id, fixture_date);

-- Predicción de campeón y descenso: al arrancar la temporada real de una
-- liga, cada quien predice quién sale campeón y quién baja (hasta 3 equipos).
-- Se resuelve "perezoso" como la quiniela: cada vez que alguien pide sus
-- predicciones, se mira la tabla real (getStandings) y si ya casi no quedan
-- partidos por jugar (temporada terminada en la práctica) se puntúa ahí
-- mismo. Nunca se puntúa contra la tabla de muestra (demo) de una temporada
-- vieja — sólo contra datos reales de la temporada que se predijo.
CREATE TABLE IF NOT EXISTS season_predictions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  league TEXT NOT NULL,
  season_year INTEGER NOT NULL,
  champion_team_id INTEGER NOT NULL,
  champion_team_name TEXT NOT NULL,
  relegated_team_ids TEXT NOT NULL,
  relegated_team_names TEXT NOT NULL,
  actual_champion_team_id INTEGER,
  actual_relegated_team_ids TEXT,
  points INTEGER,
  scored INTEGER NOT NULL DEFAULT 0,
  phase TEXT NOT NULL DEFAULT 'inicio',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, league, season_year)
);

CREATE INDEX IF NOT EXISTS idx_season_predictions_user ON season_predictions(user_id, scored);

CREATE INDEX IF NOT EXISTS idx_duel_answers_lookup ON duel_answers(duel_id, user_id);

CREATE TABLE IF NOT EXISTS football_cache (
  cache_key TEXT PRIMARY KEY,
  payload TEXT NOT NULL,
  fetched_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Equipo-Jugador: cadena de conexiones futbolísticas (jugador -> equipo -> jugador...).
-- Datos cargados una sola vez desde server/data/equipo-jugador-players.json
-- (ver server/db/seed-equipo-jugador.js), sin scraping ni API en vivo dentro del juego.
CREATE TABLE IF NOT EXISTS ej_clubs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  normalized_name TEXT UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS ej_players (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  normalized_name TEXT UNIQUE NOT NULL,
  nationality TEXT,
  position TEXT,
  birth_year INTEGER
);

CREATE TABLE IF NOT EXISTS ej_player_clubs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  player_id INTEGER NOT NULL REFERENCES ej_players(id),
  club_id INTEGER NOT NULL REFERENCES ej_clubs(id),
  start_year INTEGER,
  end_year INTEGER,
  UNIQUE(player_id, club_id, start_year)
);

CREATE INDEX IF NOT EXISTS idx_ej_pc_player ON ej_player_clubs(player_id);
CREATE INDEX IF NOT EXISTS idx_ej_pc_club ON ej_player_clubs(club_id);
CREATE INDEX IF NOT EXISTS idx_ej_players_name ON ej_players(normalized_name);
CREATE INDEX IF NOT EXISTS idx_ej_clubs_name ON ej_clubs(normalized_name);

-- Puntajes de los "retos" (versión semanal de cada juego + trivia diaria),
-- para el ranking de grupo. period_key es "YYYY-MM-DD" para trivia (se
-- resetea cada día) o "YYYY-Www" (semana ISO) para el resto. Guarda el MEJOR
-- puntaje de cada usuario en ese período — el ranking/los puntos (100/50/30/10)
-- se calculan al leer, no se guardan, así no hay que recalcular nada si
-- alguien mejora su marca a mitad de semana.
CREATE TABLE IF NOT EXISTS challenge_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  game_key TEXT NOT NULL,
  period_key TEXT NOT NULL,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  score REAL NOT NULL,
  submitted_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(game_key, period_key, group_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_challenge_scores_lookup ON challenge_scores(game_key, period_key, group_id);

-- Juegos diarios: una fila por usuario, día y juego (solo cuenta la primera
-- partida del día). Los puntos ya vienen normalizados al tope común de todos
-- los diarios (DAILY_GAME_MAX_POINTS en server/utils/points-config.js). Son del
-- usuario, no del grupo, como trivia y Fichado.
CREATE TABLE IF NOT EXISTS daily_game_results (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  game_key TEXT NOT NULL,
  score REAL NOT NULL DEFAULT 0,
  points INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, date, game_key)
);

CREATE INDEX IF NOT EXISTS idx_daily_game_results_date ON daily_game_results(date, game_key);

-- Modo Carrera DT Online: una liga que arma un usuario e invita a amigos por
-- código. Cada uno elige un club real de la liga elegida (Premier/La Liga) y
-- el resto de los clubes de esa liga quedan controlados por la CPU. Fase 1:
-- solo lobby (crear/unirse/elegir equipo) — la fixture y los resultados de
-- partido son la fase siguiente.
CREATE TABLE IF NOT EXISTS dt_leagues (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  league_key TEXT NOT NULL CHECK (league_key IN ('premier', 'laliga')),
  invite_code TEXT UNIQUE NOT NULL,
  created_by INTEGER NOT NULL REFERENCES users(id),
  -- La liga pertenece a UN grupo general (Trivia/Duelos/etc): solo esos
  -- miembros pueden unirse. Nullable por compatibilidad con ligas viejas de
  -- antes de esta columna, que no se restringen retroactivamente.
  group_id INTEGER REFERENCES groups_t(id),
  status TEXT NOT NULL DEFAULT 'lobby' CHECK (status IN ('lobby', 'in_progress', 'finished')),
  current_week INTEGER NOT NULL DEFAULT 0,
  total_weeks INTEGER NOT NULL DEFAULT 0,
  weeks_per_month INTEGER NOT NULL DEFAULT 4,
  -- Draft de liga (opcional): en vez de elegir equipo libremente, se sortea
  -- un orden de turnos entre los miembros que había en el lobby quien se
  -- congela apenas hay 2+ (draft_order, JSON de user_ids) y cada quien elige
  -- por turno — de quién es el turno se calcula solo (el primero del orden
  -- que todavía no tiene equipo), no hace falta guardar un índice aparte.
  draft_mode INTEGER NOT NULL DEFAULT 0,
  draft_order TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS dt_league_members (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  team_id TEXT,
  joined_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_dt_league_members_league ON dt_league_members(league_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_dt_league_members_team ON dt_league_members(league_id, team_id) WHERE team_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS dt_league_fixtures (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  week INTEGER NOT NULL,
  month INTEGER NOT NULL DEFAULT 1,
  home_team_id TEXT NOT NULL,
  away_team_id TEXT NOT NULL,
  home_goals INTEGER,
  away_goals INTEGER,
  played INTEGER NOT NULL DEFAULT 0,
  -- Partidos humano-vs-humano: velocidad elegida, cuándo se conectó el
  -- primero (para el walkover a los 3 días) y quién de los dos ya entró.
  speed REAL NOT NULL DEFAULT 1,
  live_started_at TEXT,
  live_home_joined INTEGER NOT NULL DEFAULT 0,
  live_away_joined INTEGER NOT NULL DEFAULT 0,
  walkover TEXT
);

CREATE INDEX IF NOT EXISTS idx_dt_fixtures_league_week ON dt_league_fixtures(league_id, week);

-- Táctica que cada usuario elige para SU club (mentalidad + pressing + tempo,
-- versión resumida de la del modo Carrera single-player). Los clubes CPU no
-- tienen fila acá y usan los valores por defecto al resolver sus partidos.
CREATE TABLE IF NOT EXISTS dt_league_tactics (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  team_id TEXT NOT NULL,
  mentality INTEGER NOT NULL DEFAULT 3,
  pressing INTEGER NOT NULL DEFAULT 50,
  tempo INTEGER NOT NULL DEFAULT 50,
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, team_id)
);

-- Carrera de cada manager de la Liga Online DT: plantel, formacion, energia, cantera y
-- tacticas, guardada como JSON por liga y usuario. power es la fuerza del once titular
-- calculada en el servidor y es lo que se usa para resolver sus partidos.
CREATE TABLE IF NOT EXISTS dt_league_squads (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  team_id TEXT NOT NULL,
  state TEXT NOT NULL,
  power REAL,
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, user_id)
);

-- Puntos semanales de la Liga Online DT hacia el ranking general del grupo
-- (mismo ranking que trivia/duelos/Modo B, ver rankingBetween en stats.js).
-- Se suma UNA fila por jornada jugada por cada usuario — no por partido de
-- CPU, esos no puntúan porque nadie los jugó. El puntaje ya viene ajustado
-- por diferencia de nivel entre los dos clubes (ver dtWeeklyPoints en
-- utils/dt-match.js): ganarle a un club más grande vale mucho más que
-- ganarle al que "tenía" que ganarte, y un club grande que pierde contra uno
-- chico resta — la Real Sociedad y el Barça no parten del mismo objetivo.
CREATE TABLE IF NOT EXISTS dt_league_weekly_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  week INTEGER NOT NULL,
  points INTEGER NOT NULL DEFAULT 0,
  settled_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, user_id, week)
);

CREATE INDEX IF NOT EXISTS idx_dt_weekly_scores_group ON dt_league_weekly_scores(group_id, settled_at);
CREATE INDEX IF NOT EXISTS idx_dt_weekly_scores_user ON dt_league_weekly_scores(user_id);

-- Mercado de pases entre DTs humanos de una Liga Online DT: como acá no hay
-- plantilla jugador por jugador (cada manager dirige un CLUB entero, ver
-- dt_league_members), "negociar un fichaje" se traduce en proponerle a otro
-- manager INTERCAMBIAR los clubes que dirigen de ahí en más. Los resultados
-- ya jugados quedan como estaban — sólo cambia quién controla cada club de
-- ahí en adelante.
CREATE TABLE IF NOT EXISTS dt_league_trades (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  from_user_id INTEGER NOT NULL REFERENCES users(id),
  to_user_id INTEGER NOT NULL REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'cancelled')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  resolved_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_dt_league_trades_league ON dt_league_trades(league_id, status);

-- Copa grupal: torneo de eliminación directa dentro de un grupo. Cada
-- participante arma su "equipo" draftando jugadores reales del mismo pool de
-- Equipo-Jugador (ej_players) — no hay un rating oficial de esos jugadores en
-- la base, así que la fuerza del plantel se deriva de forma determinística
-- del id de cada jugador (ver ratingForPlayer en group-cup.js). Los cupos que
-- nadie eligió se llenan con CPU (plantel al azar) para completar el bracket.
CREATE TABLE IF NOT EXISTS group_cups (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  name TEXT NOT NULL,
  bracket_size INTEGER NOT NULL,
  squad_size INTEGER NOT NULL DEFAULT 5,
  status TEXT NOT NULL DEFAULT 'lobby' CHECK (status IN ('lobby', 'in_progress', 'finished')),
  round INTEGER NOT NULL DEFAULT 0,
  created_by INTEGER NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_group_cups_group ON group_cups(group_id);

CREATE TABLE IF NOT EXISTS group_cup_participants (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  cup_id INTEGER NOT NULL REFERENCES group_cups(id),
  user_id INTEGER REFERENCES users(id),
  is_cpu INTEGER NOT NULL DEFAULT 0,
  team_name TEXT NOT NULL,
  squad TEXT NOT NULL,
  rating REAL NOT NULL,
  seed INTEGER,
  eliminated INTEGER NOT NULL DEFAULT 0,
  UNIQUE(cup_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_group_cup_participants_cup ON group_cup_participants(cup_id);

CREATE TABLE IF NOT EXISTS group_cup_matches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  cup_id INTEGER NOT NULL REFERENCES group_cups(id),
  round INTEGER NOT NULL,
  slot_index INTEGER NOT NULL,
  participant_a_id INTEGER REFERENCES group_cup_participants(id),
  participant_b_id INTEGER REFERENCES group_cup_participants(id),
  score_a INTEGER,
  score_b INTEGER,
  winner_id INTEGER REFERENCES group_cup_participants(id),
  played INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_group_cup_matches_cup ON group_cup_matches(cup_id, round);

-- Encuesta relámpago: cualquier miembro tira una pregunta libre de sí/no o
-- A-B al grupo entero, resultados visibles en vivo (a diferencia de "Quién
-- es más"/"Qué preferís", que son contenido fijo del día — acá el contenido
-- lo pone el propio usuario). Solo una encuesta abierta a la vez por grupo.
CREATE TABLE IF NOT EXISTS polls (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  created_by INTEGER NOT NULL REFERENCES users(id),
  question TEXT NOT NULL,
  option_a TEXT NOT NULL,
  option_b TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'abierta' CHECK (status IN ('abierta', 'cerrada')),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS poll_votes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  poll_id INTEGER NOT NULL REFERENCES polls(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  choice TEXT NOT NULL CHECK (choice IN ('a', 'b')),
  voted_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(poll_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_polls_group ON polls(group_id, status);
CREATE INDEX IF NOT EXISTS idx_poll_votes_poll ON poll_votes(poll_id);

-- Apuestas cruzadas: cualquier miembro del grupo que NO sea parte de un
-- duelo abierto puede apostar puntos propios a quién lo gana. Se resuelve
-- solo, en el mismo momento en que el duelo se resuelve (ver duelSidePoints
-- y resolveIfComplete en duels.js) — result_points queda en null hasta ahí.
CREATE TABLE IF NOT EXISTS duel_bets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  duel_id INTEGER NOT NULL REFERENCES duels(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  picked_user_id INTEGER NOT NULL REFERENCES users(id),
  amount INTEGER NOT NULL,
  settled INTEGER NOT NULL DEFAULT 0,
  result_points INTEGER,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(duel_id, user_id)
);

-- FantasyFiction: liga fantasy simulada con todo el grupo. Cada uno arma un
-- plantel de jugadores reales (mismo pool que Equipo-Jugador) con un
-- presupuesto, y la liga arranca a simular jornadas recién cuando TODOS los
-- miembros del grupo se sumaron con su plantel. El mercado de pases (vender
-- un jugador y comprar otro) sólo está abierto los miércoles y domingos.
-- Las jornadas se resuelven solas, una por semana, la primera vez que
-- alguien entra a la liga después de que pasó una semana desde la última.
CREATE TABLE IF NOT EXISTS fantasy_leagues (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'active', 'finished')),
  budget_total INTEGER NOT NULL DEFAULT 100,
  squad_size INTEGER NOT NULL DEFAULT 13,
  jornada INTEGER NOT NULL DEFAULT 0,
  last_jornada_at TEXT,
  created_by INTEGER NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_fantasy_leagues_group ON fantasy_leagues(group_id);

CREATE TABLE IF NOT EXISTS fantasy_participants (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fantasy_leagues(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  squad TEXT NOT NULL,
  budget_remaining INTEGER NOT NULL,
  points_total INTEGER NOT NULL DEFAULT 0,
  joined_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_fantasy_participants_league ON fantasy_participants(league_id);

CREATE TABLE IF NOT EXISTS fantasy_jornada_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fantasy_leagues(id),
  jornada INTEGER NOT NULL,
  participant_id INTEGER NOT NULL REFERENCES fantasy_participants(id),
  points INTEGER NOT NULL,
  UNIQUE(league_id, jornada, participant_id)
);

CREATE INDEX IF NOT EXISTS idx_fantasy_jornada_scores_league ON fantasy_jornada_scores(league_id, jornada);

-- Cambios directos entre dos participantes de la misma liga (no pasan por el
-- mercado ni por presupuesto — es un intercambio 1x1 de jugadores). Solo el
-- destinatario puede aceptar o rechazar, y el que ofrece puede cancelar
-- mientras siga pendiente.
CREATE TABLE IF NOT EXISTS fantasy_trade_offers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fantasy_leagues(id),
  from_participant_id INTEGER NOT NULL REFERENCES fantasy_participants(id),
  to_participant_id INTEGER NOT NULL REFERENCES fantasy_participants(id),
  offer_player_id INTEGER NOT NULL,
  want_player_id INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'pendiente' CHECK (status IN ('pendiente', 'aceptada', 'rechazada', 'cancelada')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  resolved_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_fantasy_trade_offers_league ON fantasy_trade_offers(league_id, status);
CREATE INDEX IF NOT EXISTS idx_fantasy_trade_offers_to ON fantasy_trade_offers(to_participant_id, status);

CREATE INDEX IF NOT EXISTS idx_duel_bets_group ON duel_bets(group_id, settled);

-- Fichado (fusión de Fichado + Fulbodle): cada partida es una fila. Diaria
-- (una por usuario, día y liga, mismo secreto para todos) o aleatoria (el
-- secreto se sortea al crearla y solo lo sabe el servidor). Los intentos van
-- en fichado_guesses, las pistas gastadas en hints_used.
-- bonus_hints: pistas reveladas con el comodín de racha (ver fichado_wildcards
-- más abajo) — no cuentan como intentos gastados, a diferencia de hints_used.
CREATE TABLE IF NOT EXISTS fichado_games (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  mode TEXT NOT NULL,
  league TEXT NOT NULL DEFAULT 'global',
  difficulty TEXT NOT NULL DEFAULT 'normal',
  date TEXT NOT NULL,
  secret_name TEXT NOT NULL,
  max_attempts INTEGER NOT NULL DEFAULT 8,
  hints_used INTEGER NOT NULL DEFAULT 0,
  bonus_hints INTEGER NOT NULL DEFAULT 0,
  fail_hints INTEGER NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'playing',
  points INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Comodín de racha: cada 5 días seguidos ganando la diaria de Fichado se suma
-- un comodín (pista gratis, no resta intentos). "streak" es la racha de días
-- consecutivos con la diaria ganada, y "last_award_streak" evita otorgar el
-- mismo hito dos veces si se recalcula.
-- Liga mensual del grupo: cada mes, cada miembro cae en una división. Al
-- cerrar un mes, los primeros de cada división suben y los últimos bajan —
-- se recalcula sola al leer (mismo patrón "perezoso" que el resto del
-- ranking mensual), sin cron. Solo se activa con al menos DIV_MIN_SIZE
-- miembros en el grupo (ver server/routes/stats.js).
CREATE TABLE IF NOT EXISTS group_divisions (
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  month TEXT NOT NULL,
  division INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (group_id, user_id, month)
);

CREATE TABLE IF NOT EXISTS fichado_wildcards (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  streak INTEGER NOT NULL DEFAULT 0,
  last_award_streak INTEGER NOT NULL DEFAULT 0,
  available INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS fichado_guesses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  game_id INTEGER NOT NULL REFERENCES fichado_games(id),
  attempt_number INTEGER NOT NULL,
  guess_name TEXT NOT NULL,
  UNIQUE(game_id, attempt_number)
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_fichado_daily ON fichado_games(user_id, date, league) WHERE mode = 'daily';
CREATE INDEX IF NOT EXISTS idx_fichado_games_user ON fichado_games(user_id, status);

-- Liga del grupo (server/routes/group-league.js): un registro por persona y
-- temporada, para repartir los sobres de cierre una sola vez aunque la
-- pantalla se recalcule sola en cada visita (resolución perezosa).
CREATE TABLE IF NOT EXISTS league_rewards (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  season_key TEXT NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  division INTEGER NOT NULL,
  position INTEGER NOT NULL,
  packs INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(group_id, season_key, user_id)
);

-- Álbum de cartas (server/routes/cards.js): sobres, colección y equipo guardado.
CREATE TABLE IF NOT EXISTS card_packs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  source TEXT NOT NULL,
  opened_at TEXT,
  UNIQUE(user_id, date, source)
);

CREATE TABLE IF NOT EXISTS user_cards (
  user_id INTEGER NOT NULL REFERENCES users(id),
  player_name TEXT NOT NULL,
  count INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (user_id, player_name)
);

-- Moneda virtual de Cartas: nace de vender cartas y de completar SBCs, y se
-- gasta en la tienda de sobres o en duelos con apuesta. Nunca se compra con
-- dinero real — es un circuito cerrado, adentro del juego solamente.
CREATE TABLE IF NOT EXISTS card_wallets (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  balance INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS card_lineups (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  players TEXT NOT NULL,
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Mercado (server/routes/transfers.js), pase de temporada (season-pass.js) y copa semanal (weekly-cup.js).
CREATE TABLE IF NOT EXISTS transfer_rumors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  window TEXT NOT NULL,
  player_name TEXT NOT NULL,
  options TEXT NOT NULL,
  answer TEXT
);

CREATE TABLE IF NOT EXISTS transfer_predictions (
  user_id INTEGER NOT NULL REFERENCES users(id),
  rumor_id INTEGER NOT NULL REFERENCES transfer_rumors(id),
  pick TEXT NOT NULL,
  PRIMARY KEY (user_id, rumor_id)
);

CREATE TABLE IF NOT EXISTS season_claims (
  user_id INTEGER NOT NULL REFERENCES users(id),
  season TEXT NOT NULL,
  tier INTEGER NOT NULL,
  PRIMARY KEY (user_id, season, tier)
);

CREATE TABLE IF NOT EXISTS user_titles (
  user_id INTEGER NOT NULL REFERENCES users(id),
  title TEXT NOT NULL,
  season TEXT NOT NULL,
  PRIMARY KEY (user_id, title, season)
);

CREATE TABLE IF NOT EXISTS cup_signups (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  week TEXT NOT NULL,
  group_id INTEGER NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  UNIQUE(week, group_id, user_id)
);

CREATE TABLE IF NOT EXISTS cup_matches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  week TEXT NOT NULL,
  group_id INTEGER NOT NULL,
  round INTEGER NOT NULL,
  slot INTEGER NOT NULL,
  a INTEGER NOT NULL,
  b INTEGER,
  winner INTEGER,
  a_pts INTEGER,
  b_pts INTEGER,
  UNIQUE(week, group_id, round, slot)
);

-- Modalidad de la copa semanal de cada grupo: "puntos" (quien más suma ese día)
-- o "cartas" (partido simulado entre los equipos de Cartas). La elige quien
-- creó el grupo, solo durante la inscripción.
CREATE TABLE IF NOT EXISTS cup_modes (
  week TEXT NOT NULL,
  group_id INTEGER NOT NULL,
  mode TEXT NOT NULL DEFAULT 'puntos',
  PRIMARY KEY (week, group_id)
);

-- Historial de partidas (server/routes/game-history.js): una fila por partida
-- terminada de los juegos que se juegan en el cliente. "rating" es un puntaje
-- de rendimiento (dificultad x cómo te fue) y NO suma a ningún ranking.
CREATE TABLE IF NOT EXISTS game_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  game_key TEXT NOT NULL,
  difficulty INTEGER NOT NULL,
  performance REAL NOT NULL,
  rating INTEGER NOT NULL,
  detail TEXT,
  played_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_game_history_user ON game_history(user_id, played_at);

-- Juegos online (¿Quién es? en vivo, Supervivencia, Equipo-Jugador...): el
-- ganador suma 3 puntos por cada persona a la que le ganó. Una fila por partida
-- (room = código de sala o token de la partida) para que no se repita.
CREATE TABLE IF NOT EXISTS online_game_points (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  game_key TEXT NOT NULL,
  room TEXT NOT NULL,
  date TEXT NOT NULL,
  opponents INTEGER NOT NULL,
  points INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, game_key, room)
);
CREATE INDEX IF NOT EXISTS idx_online_game_points_group ON online_game_points(group_id, date);

-- Garantía de estrella de las Cartas: sobres seguidos sin una estrella. Cada uno
-- suma 3 puntos a la probabilidad de estrella del siguiente, hasta que salga una.
CREATE TABLE IF NOT EXISTS card_pity (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  misses INTEGER NOT NULL DEFAULT 0
);

-- Votación del grupo sobre una jugada del VAR (dentro de "¿Quién sabe más de
-- fútbol?"): cada miembro vota qué cobraría ANTES de ver el fallo real.
CREATE TABLE IF NOT EXISTS var_votes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  situation_id INTEGER NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  option_idx INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(group_id, situation_id, user_id)
);

-- Cache de fotos de futbolistas (se busca una vez por nombre, url vacía = no hay foto).
CREATE TABLE IF NOT EXISTS player_photos (
  name_key TEXT PRIMARY KEY,
  url TEXT NOT NULL DEFAULT ''
);

-- Cache de escudos de clubes por nombre (url vacía = no hay escudo).
CREATE TABLE IF NOT EXISTS club_crests (
  name_key TEXT PRIMARY KEY,
  url TEXT NOT NULL DEFAULT ''
);

-- Temporada de la Liga Online DT (meses con "Listo", multas, niveles, mercados, copas y puntaje).
-- Rating y presupuesto de cada club de la liga: el rating es el promedio de OVR del once y
-- de ahí sale el nivel (1-10) y el tier que se muestra (1-3). Para los clubes manejados por
-- humanos manda el plantel real que guardan, acá queda el valor de los clubes CPU.
CREATE TABLE IF NOT EXISTS dt_league_clubs (
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  team_id TEXT NOT NULL,
  rating REAL NOT NULL,
  budget REAL NOT NULL,
  PRIMARY KEY (league_id, team_id)
);

-- Multas por demorar el cierre del mes: 5 M€ por día de atraso, y al tercer día se expulsa.
CREATE TABLE IF NOT EXISTS dt_league_fines (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  month INTEGER NOT NULL,
  day INTEGER NOT NULL,
  amount REAL NOT NULL,
  applied INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, user_id, month, day)
);

-- Ofertas de clubes CPU por jugadores de un manager humano en los mercados (el humano acepta o no).
CREATE TABLE IF NOT EXISTS dt_league_cpu_offers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  season INTEGER NOT NULL DEFAULT 1,
  team_id TEXT NOT NULL,
  to_user_id INTEGER NOT NULL REFERENCES users(id),
  player_id TEXT NOT NULL,
  player_name TEXT NOT NULL,
  ovr INTEGER NOT NULL,
  amount REAL NOT NULL,
  window TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_dt_cpu_offers_user ON dt_league_cpu_offers(league_id, to_user_id, status);

-- Jornadas ya cerradas (todos los partidos de esa semana jugados) para no sumar el puntaje dos veces.
CREATE TABLE IF NOT EXISTS dt_league_week_settled (
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  season INTEGER NOT NULL,
  week INTEGER NOT NULL,
  settled_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (league_id, season, week)
);

-- Historial de temporadas: el puntaje se reinicia cada temporada pero acá queda lo que hizo cada uno.
CREATE TABLE IF NOT EXISTS dt_league_history (
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  season INTEGER NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  team_id TEXT,
  position INTEGER,
  points INTEGER NOT NULL DEFAULT 0,
  details TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (league_id, season, user_id)
);

-- Fantasy: liga de fantasy sobre una liga real (Premier o LaLiga) para un grupo. Cada participante
-- arma su plantel con un banco, una tienda de pujas ciegas los primeros 3 dias de cada temporada y
-- fichajes entre ellos. Cada jornada de la liga real se simula (una por dia) y los puntos salen de la
-- calificacion de 1 a 10 de cada jugador del once. Hasta 3 temporadas.
CREATE TABLE IF NOT EXISTS fx_leagues (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  name TEXT NOT NULL,
  league_key TEXT NOT NULL,
  mode TEXT NOT NULL DEFAULT 'actual',
  created_by INTEGER NOT NULL REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'lobby',
  season INTEGER NOT NULL DEFAULT 1,
  phase_started_at INTEGER,
  round INTEGER NOT NULL DEFAULT 0,
  seed INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_fx_leagues_group ON fx_leagues(group_id);

CREATE TABLE IF NOT EXISTS fx_members (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  cash REAL NOT NULL DEFAULT 0,
  formation TEXT NOT NULL DEFAULT '4-3-3',
  lineup TEXT NOT NULL DEFAULT '[]',
  mentality TEXT NOT NULL DEFAULT 'equilibrada',
  season_points REAL NOT NULL DEFAULT 0,
  UNIQUE(league_id, user_id)
);

CREATE TABLE IF NOT EXISTS fx_players (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  pid TEXT NOT NULL,
  name TEXT NOT NULL,
  pos TEXT NOT NULL,
  ovr INTEGER NOT NULL,
  age INTEGER NOT NULL DEFAULT 26,
  club TEXT NOT NULL,
  nat TEXT NOT NULL DEFAULT '',
  value REAL NOT NULL,
  legend INTEGER NOT NULL DEFAULT 0,
  owner_id INTEGER REFERENCES users(id),
  form REAL NOT NULL DEFAULT 6.5,
  played INTEGER NOT NULL DEFAULT 0,
  points REAL NOT NULL DEFAULT 0,
  goals INTEGER NOT NULL DEFAULT 0,
  assists INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_fx_players_league ON fx_players(league_id, owner_id);
CREATE INDEX IF NOT EXISTS idx_fx_players_club ON fx_players(league_id, club);

CREATE TABLE IF NOT EXISTS fx_shop (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  season INTEGER NOT NULL,
  day INTEGER NOT NULL,
  slot INTEGER NOT NULL,
  player_id INTEGER NOT NULL REFERENCES fx_players(id),
  resolved INTEGER NOT NULL DEFAULT 0,
  sold_to INTEGER REFERENCES users(id),
  price REAL
);
CREATE INDEX IF NOT EXISTS idx_fx_shop_league ON fx_shop(league_id, season, day);

CREATE TABLE IF NOT EXISTS fx_bids (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  shop_id INTEGER NOT NULL REFERENCES fx_shop(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  amount REAL NOT NULL,
  created_at INTEGER NOT NULL,
  UNIQUE(shop_id, user_id)
);

CREATE TABLE IF NOT EXISTS fx_matches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  season INTEGER NOT NULL,
  round INTEGER NOT NULL,
  home TEXT NOT NULL,
  away TEXT NOT NULL,
  hg INTEGER NOT NULL,
  ag INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_fx_matches_league ON fx_matches(league_id, season, round);

CREATE TABLE IF NOT EXISTS fx_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  season INTEGER NOT NULL,
  round INTEGER NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  points REAL NOT NULL,
  detail TEXT,
  UNIQUE(league_id, season, round, user_id)
);

CREATE TABLE IF NOT EXISTS fx_offers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  player_id INTEGER NOT NULL REFERENCES fx_players(id),
  from_user INTEGER NOT NULL REFERENCES users(id),
  to_user INTEGER NOT NULL REFERENCES users(id),
  amount REAL NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_fx_offers_league ON fx_offers(league_id, status);

CREATE TABLE IF NOT EXISTS fx_awards (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES fx_leagues(id),
  season INTEGER NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  position INTEGER NOT NULL,
  points INTEGER NOT NULL,
  UNIQUE(league_id, season, user_id)
);

-- Jovenes de la cantera de la Liga Online DT: todos los managers con red en el mismo pais ven a los mismos
-- chicos del mes y el primero que ficha a uno se lo lleva. prospect_id es el id compartido del joven.
CREATE TABLE IF NOT EXISTS dt_league_claims (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  prospect_id TEXT NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  claimed_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(league_id, prospect_id)
);

-- Futotal 2.0: libro único de puntos por club, club principal y medición.
CREATE TABLE IF NOT EXISTS points_ledger (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  date TEXT NOT NULL,
  month TEXT NOT NULL,
  source TEXT NOT NULL,
  points INTEGER NOT NULL,
  UNIQUE (user_id, group_id, date, source)
);

CREATE INDEX IF NOT EXISTS idx_points_ledger_group_month ON points_ledger(group_id, month);
CREATE INDEX IF NOT EXISTS idx_points_ledger_group_date ON points_ledger(group_id, date);

CREATE TABLE IF NOT EXISTS user_main_club (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  changed_month TEXT
);

CREATE TABLE IF NOT EXISTS analytics_events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  name TEXT NOT NULL,
  props TEXT,
  at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_analytics_events_name ON analytics_events(name, at);

-- Futotal 2.0: partido del día. El servidor guarda las respuestas correctas y calcula el puntaje.
CREATE TABLE IF NOT EXISTS daily_matches (
  date TEXT PRIMARY KEY,
  event_key TEXT,
  items_json TEXT NOT NULL,
  target_avg INTEGER NOT NULL DEFAULT 60
);

CREATE TABLE IF NOT EXISTS daily_match_runs (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  started_at INTEGER NOT NULL,
  last_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, date)
);

CREATE TABLE IF NOT EXISTS daily_match_answers (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  idx INTEGER NOT NULL,
  answer INTEGER,
  ms INTEGER NOT NULL,
  ok INTEGER NOT NULL,
  points REAL NOT NULL,
  PRIMARY KEY (user_id, date, idx)
);

CREATE TABLE IF NOT EXISTS daily_match_results (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  p1 INTEGER NOT NULL,
  p2 INTEGER NOT NULL,
  p3 INTEGER NOT NULL,
  total INTEGER NOT NULL,
  side INTEGER,
  PRIMARY KEY (user_id, date)
);

CREATE TABLE IF NOT EXISTS question_stats (
  question_key TEXT PRIMARY KEY,
  kind TEXT NOT NULL,
  shown INTEGER NOT NULL DEFAULT 0,
  correct INTEGER NOT NULL DEFAULT 0,
  total_ms INTEGER NOT NULL DEFAULT 0
);

-- Futotal 2.0: carta del día (edición con la fecha) e intercambios de repetidas entre amigos.
CREATE TABLE IF NOT EXISTS daily_cards (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  player_name TEXT NOT NULL,
  PRIMARY KEY (user_id, date)
);

CREATE TABLE IF NOT EXISTS card_trades (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  from_user INTEGER NOT NULL REFERENCES users(id),
  to_user INTEGER NOT NULL REFERENCES users(id),
  give TEXT NOT NULL,
  want TEXT NOT NULL,
  date TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending'
);

CREATE INDEX IF NOT EXISTS idx_card_trades_users ON card_trades(from_user, to_user, date);

-- Futotal 2.0: partidos temáticos (clásicos y finales reales) y lo que juega la gente alrededor.
CREATE TABLE IF NOT EXISTS events (
  date TEXT PRIMARY KEY,
  kit_key TEXT NOT NULL,
  league TEXT NOT NULL,
  event_id TEXT NOT NULL,
  home_name TEXT NOT NULL,
  home_id TEXT,
  away_name TEXT NOT NULL,
  away_id TEXT,
  kickoff TEXT,
  real_result TEXT,
  resolved_at TEXT
);

CREATE TABLE IF NOT EXISTS event_preds (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  pick TEXT NOT NULL,
  PRIMARY KEY (user_id, date)
);

CREATE TABLE IF NOT EXISTS event_sides (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  side TEXT NOT NULL,
  PRIMARY KEY (user_id, date)
);

CREATE TABLE IF NOT EXISTS event_badges (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  kit_key TEXT NOT NULL,
  kind TEXT NOT NULL DEFAULT 'partido',
  PRIMARY KEY (user_id, date, kind)
);

CREATE TABLE IF NOT EXISTS line_guesses (
  user_id INTEGER NOT NULL REFERENCES users(id),
  event_date TEXT NOT NULL,
  team TEXT NOT NULL,
  xi_json TEXT NOT NULL,
  hits INTEGER,
  revealed_at TEXT,
  PRIMARY KEY (user_id, event_date)
);

CREATE TABLE IF NOT EXISTS figure_votes (
  user_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  event_date TEXT NOT NULL,
  player TEXT NOT NULL,
  PRIMARY KEY (user_id, group_id, event_date)
);

-- Futotal 2.0: cierre de mes, amistosos entre clubes, leyendas, errores y tareas programadas.
CREATE TABLE IF NOT EXISTS month_closes (
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  month TEXT NOT NULL,
  podium_json TEXT NOT NULL,
  closed_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (group_id, month)
);

CREATE TABLE IF NOT EXISTS club_trophies (
  user_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  month TEXT NOT NULL,
  place INTEGER NOT NULL,
  points INTEGER NOT NULL,
  PRIMARY KEY (user_id, group_id, month)
);

CREATE TABLE IF NOT EXISTS month_seen (
  user_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  month TEXT NOT NULL,
  PRIMARY KEY (user_id, group_id, month)
);

CREATE TABLE IF NOT EXISTS club_friendlies (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  group_a INTEGER NOT NULL REFERENCES groups_t(id),
  group_b INTEGER NOT NULL REFERENCES groups_t(id),
  week TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  avg_a REAL,
  avg_b REAL,
  winner INTEGER
);

CREATE TABLE IF NOT EXISTS career_scores (
  user_id INTEGER NOT NULL REFERENCES users(id),
  game TEXT NOT NULL,
  score INTEGER NOT NULL,
  label TEXT,
  pos TEXT,
  name TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, game)
);

CREATE TABLE IF NOT EXISTS app_errors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  source TEXT NOT NULL,
  message TEXT NOT NULL,
  count INTEGER NOT NULL DEFAULT 1,
  last_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE (source, message)
);

CREATE TABLE IF NOT EXISTS job_runs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  at TEXT NOT NULL,
  result_json TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS push_day (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  n INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, date)
);

-- Desafíos de plantilla (SBC) creados por el dueño desde /admin. Mientras uno está activo
-- reemplaza a la temática que rota sola cada 14 días.
CREATE TABLE IF NOT EXISTS custom_sbcs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  label TEXT NOT NULL,
  filter_type TEXT NOT NULL,
  filter_value TEXT NOT NULL DEFAULT '',
  start_date TEXT NOT NULL,
  end_date TEXT NOT NULL,
  bonus_coins INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Logros de Futotal 2.0: los ganados quedan escritos acá y de acá se leen (marcos incluidos).
-- `legacy` = logro del catálogo anterior, congelado una sola vez por usuario (achievement_freeze)
-- para que borrar las funciones viejas no le quite nada a nadie.
CREATE TABLE IF NOT EXISTS user_achievements (
  user_id INTEGER NOT NULL REFERENCES users(id),
  key TEXT NOT NULL,
  earned_at TEXT NOT NULL DEFAULT (datetime('now')),
  legacy INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, key)
);

CREATE TABLE IF NOT EXISTS achievement_freeze (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Días en que le ganaste al fantasma de tu rival (para «Cazafantasmas»).
CREATE TABLE IF NOT EXISTS ghost_wins (
  user_id INTEGER NOT NULL REFERENCES users(id),
  date TEXT NOT NULL,
  PRIMARY KEY (user_id, date)
);

-- Torneos de selecciones (Mundial, Copa América…): los crea el dueño desde /admin. Mientras
-- dura uno hay álbum de selecciones, banner en Hoy y una carta de selección en cada sobre.
CREATE TABLE IF NOT EXISTS tournaments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  starts TEXT NOT NULL,
  ends TEXT NOT NULL,
  groups_end TEXT,
  nations_json TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS tournament_claims (
  user_id INTEGER NOT NULL REFERENCES users(id),
  tournament_id INTEGER NOT NULL REFERENCES tournaments(id),
  reward TEXT NOT NULL,
  claimed_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, tournament_id, reward)
);

-- Carreras de Cotrero jugadas contra el servidor (Futotal 2.0): el servidor guarda el estado, tira
-- el azar con la semilla y calcula el puntaje. Una carrera activa por juego y por usuario.
CREATE TABLE IF NOT EXISTS careers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  game TEXT NOT NULL,
  mode TEXT,
  seed INTEGER NOT NULL,
  step INTEGER NOT NULL DEFAULT 0,
  state_json TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'activa',
  score INTEGER,
  label TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  finished_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_careers_user ON careers(user_id, game, status);

-- Partidas del Draft 8a2 (solo) jugadas contra el servidor.
CREATE TABLE IF NOT EXISTS draft_runs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id),
  seed INTEGER NOT NULL,
  step INTEGER NOT NULL DEFAULT 0,
  state_json TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'activa',
  champion INTEGER,
  average REAL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  finished_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_draft_runs_user ON draft_runs(user_id, status);

-- Draft 8a2 contra un amigo (en línea): cada uno arma su equipo con la misma formación, modo y
-- estilo. Cuando los dos están listos el servidor simula el partido y decide quién ganó.
CREATE TABLE IF NOT EXISTS draft_rooms (
  code TEXT PRIMARY KEY,
  creator_id INTEGER NOT NULL REFERENCES users(id),
  guest_id INTEGER REFERENCES users(id),
  formation TEXT NOT NULL,
  mode TEXT NOT NULL,
  style TEXT NOT NULL,
  run_a INTEGER,
  run_b INTEGER,
  status TEXT NOT NULL DEFAULT 'waiting',
  winner_id INTEGER,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_draft_rooms_creator ON draft_rooms(creator_id, status);

-- Fichajes entre managers de la Liga Online DT: un humano le oferta a otro por un jugador. El
-- vendedor acepta, rechaza o contraoferta (counter_amount). El comprador acepta o no la contraoferta.
-- Aceptada, cada club aplica el movimiento (jugador y plata) la próxima vez que abre su club y lo
-- marca con buyer_applied / seller_applied.
CREATE TABLE IF NOT EXISTS dt_league_player_offers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  league_id INTEGER NOT NULL REFERENCES dt_leagues(id),
  season INTEGER NOT NULL DEFAULT 1,
  buyer_id INTEGER NOT NULL REFERENCES users(id),
  seller_id INTEGER NOT NULL REFERENCES users(id),
  player_id TEXT NOT NULL,
  player_name TEXT NOT NULL,
  ovr INTEGER NOT NULL DEFAULT 0,
  amount REAL NOT NULL,
  counter_amount REAL,
  status TEXT NOT NULL DEFAULT 'pending',
  player_json TEXT,
  buyer_applied INTEGER NOT NULL DEFAULT 0,
  seller_applied INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  resolved_at TEXT
);

-- Futotal 2.0: celebración de gol elegida (se desbloquean por nivel, ver utils/progreso.js).
CREATE TABLE IF NOT EXISTS user_celebration (
  user_id INTEGER PRIMARY KEY REFERENCES users(id),
  id TEXT NOT NULL
);

-- Futotal 2.0: mercado de cartas. Subastas entre miembros de un club con las monedas del juego.
CREATE TABLE IF NOT EXISTS market_listings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  seller_id INTEGER NOT NULL REFERENCES users(id),
  group_id INTEGER NOT NULL REFERENCES groups_t(id),
  card TEXT NOT NULL,
  base INTEGER NOT NULL,
  ends_at TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open',
  winner_id INTEGER,
  price INTEGER
);

CREATE INDEX IF NOT EXISTS idx_market_open ON market_listings(status, group_id, ends_at);

CREATE TABLE IF NOT EXISTS market_bids (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  listing_id INTEGER NOT NULL REFERENCES market_listings(id),
  user_id INTEGER NOT NULL REFERENCES users(id),
  amount INTEGER NOT NULL,
  at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_market_bids_listing ON market_bids(listing_id, amount);

-- Historial de cada carta: de quien a quien paso (subastas y trueques).
CREATE TABLE IF NOT EXISTS card_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  card TEXT NOT NULL,
  from_user INTEGER,
  to_user INTEGER,
  kind TEXT NOT NULL,
  price INTEGER,
  at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_card_history_card ON card_history(card, id);

-- Datos internos del servidor (por ejemplo, la huella del último seed aplicado).
CREATE TABLE IF NOT EXISTS app_meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
