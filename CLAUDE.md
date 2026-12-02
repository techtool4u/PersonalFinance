# Personal Finance Vault

Single-file finance dashboard (`www/index.html`) served as a website (GitHub Pages) and wrapped as an Android APK with Capacitor. Data lives in Supabase.

## Key design decisions
- **USD is the base currency.** All amounts stored in USD; INR is display-only via `convertAmount()` (rate from `https://open.er-api.com/v6/latest/USD`, cached 1h, fallback 83.5). Never invert this.
- **Supabase** (`SUPABASE_URL` / publishable key in the CONFIG section). Tables are prefixed `personalFinance_` and must be quoted in SQL (`"personalFinance_accounts"`). Schema + RLS: `supabase/schema.sql`.
- **Auth = Supabase Auth (email/password).** Username `anil` maps to `anil@personalfinance.app` (`USERNAME_DOMAIN`). RLS only allows emails listed in `personalFinance_users`. Never put passwords or password hashes in this repo — it is public.
- In-memory `data = { accounts, properties, history }` keeps the original camelCase shape; `acctToRow/acctFromRow`, `propToRow/propFromRow`, `histToRow/histFromRow` map to snake_case columns. History stores totals/byType/entries/propEntries in a `snapshot` jsonb column.
- Records are addressed by `id` (uuid), not array index.
- Always escape user text with `esc()` when building HTML.
- Phone layout (≤768px): tables hidden, `.cards` shown; modals become bottom sheets.
- Keep everything in one HTML file; no bundler. Chart.js 4.4.4 and supabase-js 2.45.4 from jsDelivr.
- **Themes**: header `#themeSelect` → `setTheme()` sets `data-theme` on `<html>` (dark = default `:root`; light, midnight, ocean, forest, sunset), saved in `localStorage.vault_theme`. Colors must come from CSS variables; charts read them via `cssVar()` (`--text2`, `--grid`, `--muted-series`).
- Chart instances live in `charts` and are destroyed on each `renderTab()`.

## Build / deploy
`.github/workflows/build.yml` on push to `main`: publishes `www/` to `gh-pages`, runs `cap add android` + `@capacitor/assets` + `gradlew assemble*`, uploads APK and creates release `v1.0.<run_number>`. `android/` is generated in CI and gitignored.

## Never commit
`vault-data*.json` or any backup/export — real financial data, public repo.
