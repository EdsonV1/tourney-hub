package model

import (
	"time"

	"github.com/google/uuid"
)

type Tournament struct {
	ID        uuid.UUID      `json:"id"`
	OrgID     uuid.UUID      `json:"org_id"`
	SportID   uuid.UUID      `json:"sport_id"`
	Name      string         `json:"name"`
	Status    string         `json:"status"`
	Settings  map[string]any `json:"settings"`
	StartsAt  *time.Time     `json:"starts_at,omitempty"`
	CreatedAt time.Time      `json:"created_at"`
}

type Sport struct {
	ID      uuid.UUID `json:"id"`
	Name    string    `json:"name"`
	Slug    string    `json:"slug"`
	IconURL string    `json:"icon_url"`
}

type RuleSet struct {
	ID       uuid.UUID      `json:"id"`
	SportID  uuid.UUID      `json:"sport_id"`
	OrgID    *uuid.UUID     `json:"org_id,omitempty"`
	Name     string         `json:"name"`
	IsPreset bool           `json:"is_preset"`
	Config   map[string]any `json:"config"`
}

type Format struct {
	ID      uuid.UUID      `json:"id"`
	Type    string         `json:"type"`
	Options map[string]any `json:"options"`
}

type Phase struct {
	ID              uuid.UUID      `json:"id"`
	TournamentID    uuid.UUID      `json:"tournament_id"`
	FormatID        uuid.UUID      `json:"format_id"`
	Name            string         `json:"name"`
	OrderIndex      int            `json:"order_index"`
	Status          string         `json:"status"`
	Config          map[string]any `json:"config"`
	AdvancementRule map[string]any `json:"advancement_rule"`
}

type Participant struct {
	ID           uuid.UUID `json:"id"`
	TournamentID uuid.UUID `json:"tournament_id"`
	Type         string    `json:"type"`
	Name         string    `json:"name"`
	Seed         *int      `json:"seed,omitempty"`
	CheckedIn    bool      `json:"checked_in"`
	Status       string    `json:"status"`
}

type Player struct {
	ID        uuid.UUID  `json:"id"`
	UserID    *uuid.UUID `json:"user_id,omitempty"`
	Name      string     `json:"name"`
	AvatarURL string     `json:"avatar_url"`
	CreatedAt time.Time  `json:"created_at"`
}

type TeamMember struct {
	ID            uuid.UUID `json:"id"`
	ParticipantID uuid.UUID `json:"participant_id"`
	PlayerID      uuid.UUID `json:"player_id"`
	Role          string    `json:"role"`
	JoinedAt      time.Time `json:"joined_at"`
}

type Match struct {
	ID          uuid.UUID  `json:"id"`
	PhaseID     uuid.UUID  `json:"phase_id"`
	Round       int        `json:"round"`
	Position    int        `json:"position"`
	Status      string     `json:"status"`
	ScheduledAt *time.Time `json:"scheduled_at,omitempty"`
	HomeID      *uuid.UUID `json:"home_id,omitempty"`
	AwayID      *uuid.UUID `json:"away_id,omitempty"`
	Result      *Result    `json:"result,omitempty"`
}

type Score struct {
	Home int `json:"home"`
	Away int `json:"away"`
}

type Result struct {
	ID        uuid.UUID `json:"id"`
	MatchID   uuid.UUID `json:"match_id"`
	WinnerID  uuid.UUID `json:"winner_id"`
	Scores    []Score   `json:"scores"`
	EndReason string    `json:"end_reason"`
	CreatedAt time.Time `json:"created_at"`
}

type Standing struct {
	ID            uuid.UUID      `json:"id"`
	PhaseID       uuid.UUID      `json:"phase_id"`
	ParticipantID uuid.UUID      `json:"participant_id"`
	Rank          int            `json:"rank"`
	Stats         map[string]any `json:"stats"`
	UpdatedAt     time.Time      `json:"updated_at"`
}

type TournamentRole struct {
	ID           uuid.UUID `json:"id"`
	TournamentID uuid.UUID `json:"tournament_id"`
	UserID       uuid.UUID `json:"user_id"`
	Role         string    `json:"role"`
	CreatedAt    time.Time `json:"created_at"`
}

type Dispute struct {
	ID         uuid.UUID  `json:"id"`
	MatchID    uuid.UUID  `json:"match_id"`
	RaisedBy   uuid.UUID  `json:"raised_by"`
	Reason     string     `json:"reason"`
	Status     string     `json:"status"`
	Resolution string     `json:"resolution"`
	ResolvedAt *time.Time `json:"resolved_at,omitempty"`
	CreatedAt  time.Time  `json:"created_at"`
}

type DisputeVerdict struct {
	ID           uuid.UUID `json:"id"`
	DisputeID    uuid.UUID `json:"dispute_id"`
	ArbitratorID uuid.UUID `json:"arbitrator_id"`
	WinnerID     uuid.UUID `json:"winner_id"`
	Notes        string    `json:"notes"`
	SubmittedAt  time.Time `json:"submitted_at"`
}

type Notification struct {
	ID           uuid.UUID      `json:"id"`
	UserID       uuid.UUID      `json:"user_id"`
	TournamentID *uuid.UUID     `json:"tournament_id,omitempty"`
	Type         string         `json:"type"`
	Payload      map[string]any `json:"payload"`
	ReadAt       *time.Time     `json:"read_at,omitempty"`
	SentChannels []string       `json:"sent_channels"`
	CreatedAt    time.Time      `json:"created_at"`
}

type PlayerStats struct {
	ID                uuid.UUID      `json:"id"`
	PlayerID          uuid.UUID      `json:"player_id"`
	SportID           uuid.UUID      `json:"sport_id"`
	TournamentsPlayed int            `json:"tournaments_played"`
	Wins              int            `json:"wins"`
	Losses            int            `json:"losses"`
	Titles            int            `json:"titles"`
	SportStats        map[string]any `json:"sport_stats"`
	Rating            *float64       `json:"rating,omitempty"`
	UpdatedAt         time.Time      `json:"updated_at"`
}
