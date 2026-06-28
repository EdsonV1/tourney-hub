CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. organizations
CREATE TABLE organizations (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT NOT NULL,
  slug       TEXT NOT NULL UNIQUE,
  logo_url   TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. sports
CREATE TABLE sports (
  id       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name     TEXT NOT NULL,
  slug     TEXT NOT NULL UNIQUE,
  icon_url TEXT
);

-- 3. formats
CREATE TABLE formats (
  id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type    TEXT NOT NULL UNIQUE,
  options JSONB NOT NULL DEFAULT '{}'
);

-- 4. rulesets
CREATE TABLE rulesets (
  id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sport_id  UUID NOT NULL REFERENCES sports(id),
  org_id    UUID REFERENCES organizations(id),
  name      TEXT NOT NULL,
  is_preset BOOLEAN NOT NULL DEFAULT false,
  config    JSONB NOT NULL DEFAULT '{}'
);

CREATE INDEX rulesets_sport_idx ON rulesets(sport_id);
CREATE INDEX rulesets_org_idx ON rulesets(org_id) WHERE org_id IS NOT NULL;

-- 5. tournaments
CREATE TABLE tournaments (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id     UUID NOT NULL REFERENCES organizations(id),
  sport_id   UUID NOT NULL REFERENCES sports(id),
  name       TEXT NOT NULL,
  status     TEXT NOT NULL DEFAULT 'draft'
               CHECK (status IN ('draft','published','registrations_locked','active','completed','cancelled')),
  settings   JSONB NOT NULL DEFAULT '{}',
  starts_at  TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX tournaments_org_idx    ON tournaments(org_id);
CREATE INDEX tournaments_sport_idx  ON tournaments(sport_id);
CREATE INDEX tournaments_status_idx ON tournaments(status);

-- 6. tournament_formats
CREATE TABLE tournament_formats (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tournament_id UUID NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  format_id     UUID NOT NULL REFERENCES formats(id),
  ruleset_id    UUID NOT NULL REFERENCES rulesets(id),
  UNIQUE(tournament_id)
);

-- 7. tournament_roles
CREATE TABLE tournament_roles (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tournament_id UUID NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  user_id       UUID NOT NULL,
  role          TEXT NOT NULL
                  CHECK (role IN ('head_organizer','co_organizer','score_reporter','venue_manager')),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(tournament_id, user_id)
);

-- 8. players
CREATE TABLE players (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID UNIQUE,
  name       TEXT NOT NULL,
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 9. participants
CREATE TABLE participants (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tournament_id UUID NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  type          TEXT NOT NULL CHECK (type IN ('player','team')),
  name          TEXT NOT NULL,
  seed          INTEGER,
  checked_in    BOOLEAN NOT NULL DEFAULT false,
  status        TEXT NOT NULL DEFAULT 'registered'
                  CHECK (status IN ('registered','confirmed','disqualified','withdrawn'))
);

CREATE INDEX participants_tournament_idx ON participants(tournament_id);

-- 10. team_members
CREATE TABLE team_members (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  participant_id UUID NOT NULL REFERENCES participants(id) ON DELETE CASCADE,
  player_id      UUID NOT NULL REFERENCES players(id),
  role           TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('captain','member')),
  joined_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(participant_id, player_id)
);

-- 11. phases
CREATE TABLE phases (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tournament_id    UUID NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  format_id        UUID NOT NULL REFERENCES formats(id),
  name             TEXT NOT NULL,
  order_index      INTEGER NOT NULL,
  status           TEXT NOT NULL DEFAULT 'pending'
                     CHECK (status IN ('pending','active','completed')),
  config           JSONB NOT NULL DEFAULT '{}',
  advancement_rule JSONB NOT NULL DEFAULT '{}',
  UNIQUE(tournament_id, order_index)
);

CREATE INDEX phases_tournament_idx ON phases(tournament_id);

-- 12. matches
CREATE TABLE matches (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phase_id     UUID NOT NULL REFERENCES phases(id) ON DELETE CASCADE,
  round        INTEGER NOT NULL,
  position     INTEGER NOT NULL,
  status       TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending','in_progress','completed','cancelled','bye')),
  scheduled_at TIMESTAMPTZ
);

CREATE INDEX matches_phase_idx ON matches(phase_id);
CREATE INDEX matches_round_idx ON matches(phase_id, round);

-- 13. match_participants
CREATE TABLE match_participants (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id       UUID NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  participant_id UUID NOT NULL REFERENCES participants(id),
  slot           TEXT NOT NULL CHECK (slot IN ('home','away')),
  UNIQUE(match_id, slot)
);

-- 14. results
CREATE TABLE results (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id   UUID NOT NULL UNIQUE REFERENCES matches(id),
  winner_id  UUID NOT NULL REFERENCES participants(id),
  scores     JSONB NOT NULL DEFAULT '[]',
  end_reason TEXT NOT NULL DEFAULT 'normal'
               CHECK (end_reason IN ('normal','forfeit','disqualification','override','draw','bye')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 15. standings
CREATE TABLE standings (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phase_id       UUID NOT NULL REFERENCES phases(id) ON DELETE CASCADE,
  participant_id UUID NOT NULL REFERENCES participants(id),
  rank           INTEGER NOT NULL,
  stats          JSONB NOT NULL DEFAULT '{}',
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(phase_id, participant_id)
);

CREATE INDEX standings_phase_idx ON standings(phase_id, rank);

-- 16. disputes
CREATE TABLE disputes (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id    UUID NOT NULL REFERENCES matches(id),
  raised_by   UUID NOT NULL,
  reason      TEXT NOT NULL,
  status      TEXT NOT NULL DEFAULT 'open'
                CHECK (status IN ('open','under_review','resolved')),
  resolution  TEXT CHECK (resolution IN ('upheld','overturned')),
  resolved_at TIMESTAMPTZ,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 17. dispute_verdicts
CREATE TABLE dispute_verdicts (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  dispute_id    UUID NOT NULL REFERENCES disputes(id),
  arbitrator_id UUID NOT NULL,
  winner_id     UUID NOT NULL REFERENCES participants(id),
  notes         TEXT,
  submitted_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(dispute_id, arbitrator_id)
);

-- 18. notifications
CREATE TABLE notifications (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL,
  tournament_id UUID REFERENCES tournaments(id),
  type          TEXT NOT NULL,
  payload       JSONB NOT NULL DEFAULT '{}',
  read_at       TIMESTAMPTZ,
  sent_channels TEXT[] NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX notifications_user_idx ON notifications(user_id, created_at DESC);

-- 19. player_stats
CREATE TABLE player_stats (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  player_id          UUID NOT NULL REFERENCES players(id),
  sport_id           UUID NOT NULL REFERENCES sports(id),
  tournaments_played INTEGER NOT NULL DEFAULT 0,
  wins               INTEGER NOT NULL DEFAULT 0,
  losses             INTEGER NOT NULL DEFAULT 0,
  titles             INTEGER NOT NULL DEFAULT 0,
  sport_stats        JSONB NOT NULL DEFAULT '{}',
  rating             NUMERIC,
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(player_id, sport_id)
);

-- seed formats
INSERT INTO formats (type) VALUES
  ('single_elimination'),
  ('round_robin'),
  ('round_robin_groups'),
  ('swiss'),
  ('groups_then_knockouts');