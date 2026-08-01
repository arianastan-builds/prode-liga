import { redirect } from "next/navigation";

import { LogoutForm } from "./logout-form";
import { PredictionForm } from "./prediction-form";
import { getAppRole } from "@/lib/auth/role";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

type Competition = {
  id: number;
  name: string;
};

type Participation = {
  id: number;
  competition_id: number;
};

type Matchday = {
  id: number;
  number: number;
  name: string | null;
};

type Match = {
  id: number;
  matchday_id: number;
  home_team: string;
  away_team: string;
  starts_at: string;
  status: "scheduled" | "in_progress" | "finished";
};

type Prediction = {
  match_id: number;
  predicted_home_score: number;
  predicted_away_score: number;
};

const matchStatusLabels: Record<Match["status"], string> = {
  scheduled: "Programado",
  in_progress: "En juego",
  finished: "Finalizado",
};

const kickoffFormatter = new Intl.DateTimeFormat("es-AR", {
  timeZone: "America/Argentina/Buenos_Aires",
  weekday: "short",
  day: "2-digit",
  month: "2-digit",
  hour: "2-digit",
  minute: "2-digit",
});

function selectMatchday(matchdays: Matchday[], matches: Match[]) {
  if (matchdays.length === 0) {
    return null;
  }

  if (matchdays.length === 1) {
    return matchdays[0];
  }

  const unfinishedMatchdayIds = new Set(
    matches
      .filter((match) => match.status !== "finished")
      .map((match) => match.matchday_id),
  );

  return (
    matchdays.find((matchday) => unfinishedMatchdayIds.has(matchday.id)) ??
    matchdays.at(-1) ??
    null
  );
}

export default async function PrivatePage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    redirect("/login");
  }

  const role = getAppRole(user.app_metadata);
  const { data: participationData, error: participationError } = await supabase
    .from("participations")
    .select("id, competition_id")
    .eq("profile_id", user.id)
    .order("competition_id", { ascending: true });

  if (participationError) {
    throw new Error("No se pudieron cargar las participaciones.");
  }

  const participations = participationData as Participation[];
  const competitionIds = participations.map(
    (participation) => participation.competition_id,
  );

  let competitions: Competition[] = [];

  if (competitionIds.length > 0) {
    const { data, error } = await supabase
      .from("competitions")
      .select("id, name")
      .in("id", competitionIds)
      .order("id", { ascending: true });

    if (error) {
      throw new Error("No se pudieron cargar las competencias.");
    }

    competitions = data as Competition[];
  }

  const activeCompetition = competitions[0] ?? null;
  const activeParticipation = activeCompetition
    ? participations.find(
        (participation) =>
          participation.competition_id === activeCompetition.id,
      ) ?? null
    : null;

  let matchdays: Matchday[] = [];
  let matches: Match[] = [];
  let predictions: Prediction[] = [];

  if (activeCompetition && activeParticipation) {
    const [matchdayResult, matchResult, predictionResult] = await Promise.all([
      supabase
        .from("matchdays")
        .select("id, number, name")
        .eq("competition_id", activeCompetition.id)
        .order("number", { ascending: true }),
      supabase
        .from("matches")
        .select(
          "id, matchday_id, home_team, away_team, starts_at, status",
        )
        .eq("competition_id", activeCompetition.id)
        .order("starts_at", { ascending: true }),
      supabase
        .from("predictions")
        .select("match_id, predicted_home_score, predicted_away_score")
        .eq("participation_id", activeParticipation.id),
    ]);

    if (matchdayResult.error || matchResult.error || predictionResult.error) {
      throw new Error("No se pudo cargar la fecha seleccionada.");
    }

    matchdays = matchdayResult.data as Matchday[];
    matches = matchResult.data as Match[];
    predictions = predictionResult.data as Prediction[];
  }

  const selectedMatchday = selectMatchday(matchdays, matches);
  const selectedMatches = selectedMatchday
    ? matches.filter((match) => match.matchday_id === selectedMatchday.id)
    : [];
  const predictionsByMatch = new Map(
    predictions.map((prediction) => [String(prediction.match_id), prediction]),
  );
  // This forced-dynamic Server Component intentionally evaluates lock display
  // against the request time. PostgreSQL now() remains the authoritative lock.
  // eslint-disable-next-line react-hooks/purity
  const currentTime = Date.now();

  return (
    <main className="page-shell">
      <section className="card private-card" aria-labelledby="private-title">
        <div>
          <p className="eyebrow">Clausura 2026</p>
          <h1 id="private-title">Área privada</h1>
        </div>

        <div className="session-summary">
          <p>
            Sesión iniciada como <strong>{user.email}</strong>
          </p>
          <p>
            Rol: <strong>{role}</strong>
          </p>
        </div>

        <section aria-labelledby="competitions-title">
          <h2 id="competitions-title">Mis competencias</h2>

          {competitions.length > 0 ? (
            <ul className="competition-list">
              {competitions.map((competition) => (
                <li key={competition.id}>{competition.name}</li>
              ))}
            </ul>
          ) : (
            <p className="muted">No tenés competencias asignadas.</p>
          )}
        </section>

        {activeCompetition ? (
          <section className="matchday-section" aria-labelledby="matchday-title">
            <div>
              <p className="eyebrow">{activeCompetition.name}</p>
              <h2 id="matchday-title">
                {selectedMatchday
                  ? `Fecha ${selectedMatchday.number}${
                      selectedMatchday.name
                        ? ` · ${selectedMatchday.name}`
                        : ""
                    }`
                  : "Sin fechas cargadas"}
              </h2>
            </div>

            {selectedMatchday && selectedMatches.length === 0 ? (
              <p className="muted">Esta fecha todavía no tiene partidos.</p>
            ) : null}

            <div className="match-list">
              {selectedMatches.map((match) => {
                const prediction = predictionsByMatch.get(String(match.id));
                const isLocked =
                  new Date(match.starts_at).getTime() <= currentTime;

                return (
                  <article className="match-card" key={match.id}>
                    <div className="match-meta">
                      <time dateTime={match.starts_at}>
                        {kickoffFormatter.format(new Date(match.starts_at))}
                      </time>
                      <span>{matchStatusLabels[match.status]}</span>
                    </div>

                    {isLocked ? (
                      <div className="locked-prediction">
                        <p className="match-teams">
                          <span>{match.home_team}</span>
                          <strong>
                            {prediction
                              ? `${prediction.predicted_home_score} – ${prediction.predicted_away_score}`
                              : "–"}
                          </strong>
                          <span>{match.away_team}</span>
                        </p>
                        <p className="muted">
                          {prediction
                            ? "Pronóstico cerrado."
                            : "No cargaste pronóstico."}
                        </p>
                      </div>
                    ) : (
                      <PredictionForm
                        matchId={String(match.id)}
                        homeTeam={match.home_team}
                        awayTeam={match.away_team}
                        predictedHomeScore={
                          prediction?.predicted_home_score ?? null
                        }
                        predictedAwayScore={
                          prediction?.predicted_away_score ?? null
                        }
                      />
                    )}
                  </article>
                );
              })}
            </div>
          </section>
        ) : null}

        <LogoutForm />
      </section>
    </main>
  );
}
