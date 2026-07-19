"use client";

export default function ErrorPage({ reset }: { reset: () => void }) {
  return (
    <main className="page-shell page-shell--centered">
      <section className="card auth-card" aria-labelledby="error-title">
        <p className="eyebrow">Prode Liga</p>
        <h1 id="error-title">Algo salió mal</h1>
        <p className="muted">
          No pudimos completar la operación. Revisá tu conexión e intentá
          nuevamente.
        </p>
        <button type="button" onClick={reset}>
          Reintentar
        </button>
      </section>
    </main>
  );
}
