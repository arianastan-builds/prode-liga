"use client";

import { useActionState } from "react";

import { signOut, type SignOutState } from "./actions";

const initialState: SignOutState = { error: null };

export function LogoutForm() {
  const [state, formAction, isPending] = useActionState(signOut, initialState);

  return (
    <form action={formAction}>
      {state.error ? (
        <p className="form-error" role="alert">
          {state.error}
        </p>
      ) : null}
      <button className="button-secondary" type="submit" disabled={isPending}>
        {isPending ? "Cerrando sesión…" : "Cerrar sesión"}
      </button>
    </form>
  );
}
