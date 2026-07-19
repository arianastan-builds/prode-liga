import { redirect } from "next/navigation";

import { LogoutForm } from "./logout-form";
import { getAppRole } from "@/lib/auth/role";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

export default async function PrivatePage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    redirect("/login");
  }

  const role = getAppRole(user.app_metadata);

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

        <p className="muted">
          La carga de partidos y pronósticos se incorporará en los próximos
          bloques aprobados.
        </p>

        <LogoutForm />
      </section>
    </main>
  );
}
