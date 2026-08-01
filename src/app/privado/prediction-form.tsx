"use client";

import { useActionState } from "react";

import {
  savePrediction,
  type PredictionState,
} from "./actions";

const initialState: PredictionState = {
  status: "idle",
  message: null,
};

type PredictionFormProps = {
  matchId: string;
  homeTeam: string;
  awayTeam: string;
  predictedHomeScore: number | null;
  predictedAwayScore: number | null;
};

export function PredictionForm({
  matchId,
  homeTeam,
  awayTeam,
  predictedHomeScore,
  predictedAwayScore,
}: PredictionFormProps) {
  const [state, formAction, isPending] = useActionState(
    savePrediction,
    initialState,
  );

  return (
    <form className="prediction-form" action={formAction}>
      <input type="hidden" name="matchId" value={matchId} />

      <div className="score-entry">
        <label>
          <span>{homeTeam}</span>
          <input
            name="homeScore"
            type="number"
            min="0"
            max="32767"
            step="1"
            inputMode="numeric"
            defaultValue={predictedHomeScore ?? ""}
            required
            disabled={isPending}
          />
        </label>

        <span className="score-separator" aria-hidden="true">
          –
        </span>

        <label>
          <span>{awayTeam}</span>
          <input
            name="awayScore"
            type="number"
            min="0"
            max="32767"
            step="1"
            inputMode="numeric"
            defaultValue={predictedAwayScore ?? ""}
            required
            disabled={isPending}
          />
        </label>
      </div>

      <button type="submit" disabled={isPending}>
        {isPending ? "Guardando…" : "Guardar pronóstico"}
      </button>

      {state.message ? (
        <p
          className={
            state.status === "success" ? "form-success" : "form-error"
          }
          role={state.status === "error" ? "alert" : "status"}
        >
          {state.message}
        </p>
      ) : null}
    </form>
  );
}
