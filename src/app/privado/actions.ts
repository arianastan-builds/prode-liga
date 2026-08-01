"use server";

import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";

import { createClient } from "@/lib/supabase/server";

export type SignOutState = {
  error: string | null;
};

export type PredictionState = {
  status: "idle" | "success" | "error";
  message: string | null;
};

const maximumSmallint = 32767;
const maximumBigint = BigInt("9223372036854775807");

function readMatchId(value: FormDataEntryValue | null) {
  const rawValue = typeof value === "string" ? value.trim() : "";

  if (!/^[1-9]\d*$/.test(rawValue)) {
    return null;
  }

  const matchId = BigInt(rawValue);

  if (matchId > maximumBigint) {
    return null;
  }

  return matchId.toString();
}

function readScore(value: FormDataEntryValue | null) {
  const rawValue = typeof value === "string" ? value.trim() : "";

  if (!/^\d+$/.test(rawValue)) {
    return null;
  }

  const score = Number(rawValue);

  if (!Number.isInteger(score) || score > maximumSmallint) {
    return null;
  }

  return score;
}

export async function savePrediction(
  previousState: PredictionState,
  formData: FormData,
): Promise<PredictionState> {
  void previousState;

  const matchId = readMatchId(formData.get("matchId"));
  const homeScore = readScore(formData.get("homeScore"));
  const awayScore = readScore(formData.get("awayScore"));

  if (!matchId || homeScore === null || awayScore === null) {
    return {
      status: "error",
      message: "Ingresá dos marcadores enteros iguales o mayores que cero.",
    };
  }

  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    return {
      status: "error",
      message: "Tu sesión venció. Volvé a ingresar.",
    };
  }

  const { error } = await supabase.rpc("save_prediction", {
    p_match_id: matchId,
    p_home_score: homeScore,
    p_away_score: awayScore,
  });

  if (error) {
    if (error.message.includes("prediction_locked")) {
      return {
        status: "error",
        message: "El partido ya comenzó. El pronóstico está cerrado.",
      };
    }

    if (error.message.includes("prediction_already_scored")) {
      return {
        status: "error",
        message: "Este pronóstico ya fue puntuado y no puede modificarse.",
      };
    }

    return {
      status: "error",
      message: "No pudimos guardar el pronóstico. Intentá nuevamente.",
    };
  }

  revalidatePath("/privado");

  return {
    status: "success",
    message: "Pronóstico guardado.",
  };
}

export async function signOut(
  previousState: SignOutState,
  formData: FormData,
): Promise<SignOutState> {
  void previousState;
  void formData;

  const supabase = await createClient();
  const { error } = await supabase.auth.signOut();

  if (error) {
    return { error: "No pudimos cerrar la sesión. Intentá nuevamente." };
  }

  redirect("/login");
}
