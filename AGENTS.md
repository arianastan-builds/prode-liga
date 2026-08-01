# Mission

Build a private football prediction application for Argentina's Clausura.

The current objective is the MVP Express.

# Roles

## Ari

- Product owner.
- Final approval.

## Glo (ChatGPT)

- Architecture.
- Technical decisions.
- Reviews.
- Planning.

## Codex

- Implementation.
- Refactoring.
- Tests.
- Never changes architecture on its own.

# Core principles

- Keep architecture simple.
- Reduce features, never reduce architecture.
- Do not invent requirements.
- Do not create fake data unless explicitly requested.
- Separate implemented features from planned features.
- Explain important technical decisions.
- Stop and ask before changing architecture.

# Security

Never:

- Bypass authentication.
- Weaken RLS.
- Expose secrets.
- Use `service_role` on the client.
- Change the database structure without approval.

# MVP Express scope

Implement only:

- One competition.
- Three users.
- Manual fixture.
- Predictions.
- Kickoff lock.
- Manual results.
- Basic ranking.

Everything else belongs to V2.

# Working style

For every implementation:

1. Explain the plan.
2. Implement.
3. Run typecheck.
4. Run lint.
5. Summarize modified files.
6. Wait for approval.
