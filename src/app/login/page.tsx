import { redirect } from "next/navigation";

import { LoginForm } from "./login-form";
import { createClient } from "@/lib/supabase/server";

export default async function LoginPage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (user) {
    redirect("/privado");
  }

  return (
    <main className="page-shell page-shell--centered">
      <section className="card auth-card" aria-labelledby="login-title">
        <p className="eyebrow">Clausura 2026</p>
        <h1 id="login-title">Prode Liga</h1>
        <p className="muted">Ingresá con el usuario privado que recibiste.</p>
        <LoginForm />
      </section>
    </main>
  );
}
