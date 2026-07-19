"use server";

import { redirect } from "next/navigation";

import { createClient } from "@/lib/supabase/server";

export type SignOutState = {
  error: string | null;
};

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
