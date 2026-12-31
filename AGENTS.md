# Mihrab — Agent Instructions

## Purpose and authority
Mihrab is a public portfolio side project for learning Flutter, Dart, Python, FastAPI and native mobile development. Amal has authorized Codex to implement the remaining V1 requirements autonomously. Preserve beginner-friendly code comments and the engineering standards below. Commits, pushes, deployment, publication, paid infrastructure and destructive operations require separate owner approval.

## Architecture
- Monorepo: `mobile/` (Flutter), `backend/` (Python), shared documentation and infrastructure at root.
- Mobile: feature-first MVVM, Riverpod, GoRouter, Dio, Adaptive Platform UI, Talker, SharedPreferencesAsync for noncritical preferences, Drift/SQLite for offline structured data. Use feature-specific dependencies only when needed.
- Backend: FastAPI modular monolith, Pydantic, HTTPX, uv-managed Python 3.13, PostgreSQL, SQLAlchemy 2, asyncpg and Alembic. Support native macOS and Docker execution. Redis and PostGIS only when justified.
- Widgets must not call HTTP clients or databases directly. ViewModels manage UI state; repositories coordinate data; domain rules remain independently testable. Routers delegate to services; providers normalize external responses. Avoid circular dependencies and unnecessary abstractions.
- Keep API contracts versioned under `/api/v1`, with snake_case JSON, validated inputs, stable error codes and explicit timezone metadata.

## Product requirements
- Malaysia first, international expansion; JAKIM official timetables take precedence. Benchmark AlAdhan and IslamicAPI against official local schedules before international adoption. Never silently substitute or modify official prayer times or fabricate missing values. Resolve zones conservatively and allow manual selection.
- Cache available annual schedules per selected zone; preserve valid cached data on failure. Distinguish official and calculated data. Additional Islamic times are collapsed by default.
- Two primary tabs: Prayer and Nearby. Waktu-inspired native minimalist design; English default, Malay optional, device time format, system-adaptive appearance, system and Arabic typography, optional haptics. Onboarding lets users configure reminders.
- Worship journal (daily prayers, separate Qada ledger, Ramadan fasting) stays local. No mandatory account, cloud synchronization or payment infrastructure for MVP. Export/import and biometric protection remain undecided.
- Qibla uses validated local calculations and sensor accuracy handling. Local notifications must respect permissions and scheduling constraints. Live Activities are eligible only in the final hour before prayer; do not promise background initiation without verified native support.
- Nearby discovery uses bounded search expansion, clearly distinguished straight-line and optional route distances, external navigation and provider attribution. No fabricated place information.

## Security and privacy
Never commit secrets, local environment files, signing credentials, private journal records or personal location history. Do not expose precise coordinates in routine logs. Validate all external inputs; bound timeouts, retries, search radius and cache sizes. Use HTTPS in production and sanitized error responses. Never treat an embedded mobile API key as a secret. No destructive database or filesystem operations without explicit approval.

## Conventions
- Dart: snake_case files/directories, PascalCase types, camelCase members, typed models and null safety.
- Python: snake_case modules/functions, PascalCase classes, UPPER_SNAKE_CASE constants, type hints, Ruff and PEP 8 conventions.
- Prefer small focused functions, explicit dependencies, accessible controls, localization and platform-native interactions. Respect reduced motion and scalable text.
- Commit dependency lockfiles, not virtual environments or build outputs. Conventional Commits after a completed and verified feature; developer owns commits and pushes.

## Testing and review
Tests are written alongside each feature. Review relevant unit, widget, integration, provider contract and database tests. Check offline behavior, malformed data, timezone/date transitions, permission denial, duplicate records, accessibility, localization, resource management and native device limitations. CI is configured during foundation; deterministic tests must not depend entirely on live APIs.

For each major module review, report scope, architecture assessment, findings ordered by severity with file/line references, root causes, recommended corrections, security/privacy, performance, test results and remaining risks. Severity: Critical (data loss/security/essential correctness), High (major functional/architectural defect), Medium (reliability/maintainability/performance), Low (minor improvement). Verdict: PASS, PASS WITH RECOMMENDATIONS, or CHANGES REQUIRED. State untested areas explicitly.

## Code Review Rules
These rules apply to Codex pull request reviews. For every actionable finding, post one inline comment on the affected lines. Do not combine findings or repeat one. Start with the severity (Critical, High, Medium or Low, as defined above) and a short title, then use these three sections:

1. **Cause and summary** — what breaks, why, and when it happens.
2. **Problematic code** — the smallest relevant snippet, with its file and line references. Replace secrets and personal data, such as tokens, email addresses and precise coordinates, with `[REDACTED]`.
3. **Suggested code** — the smallest safe replacement. Use a GitHub `suggestion` block when it fits the selected lines; otherwise use a normal code block. If there is not enough context for a safe patch, do not guess: state what needs checking.

## Completion gate
Codex implements one major functional module end-to-end at a time and adds backend work only where required. Run automated verification and internal code review after every module. Resolve critical and high findings, pass applicable tests, update the handoff, and validate native behavior where required. Continue automatically when these gates pass. Ordinary implementation does not require intermediate owner approval. Amal performs final manual UAT after the remaining V1 implementation is complete and retains release approval.
