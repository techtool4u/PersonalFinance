# 💰 Finance Vault

Personal finance tracker (accounts, properties, history, projections) — a mobile-friendly website **and** an Android APK, with data stored in **Supabase**.

- `www/index.html` — the whole app (HTML + CSS + JS in one file). Phone layout uses cards instead of tables.
- `supabase/schema.sql` — tables `personalFinance_users`, `personalFinance_accounts`, `personalFinance_properties`, `personalFinance_history` + Row Level Security.
- `.github/workflows/build.yml` — on every push to `main`: deploys the website to GitHub Pages and builds the APK (attached to a GitHub Release).
- `capacitor.config.json`, `assets/` — Capacitor wrapper + app icon/splash for Android.

## One-time setup

### 1. Create the tables (Supabase)
Supabase Dashboard → **SQL Editor** → paste `supabase/schema.sql` → **Run**.

### 2. Create the login users (Supabase)
Dashboard → **Authentication → Users → Add user → Create new user**, tick **Auto Confirm User**:

| Sign in as | Email to create |
|---|---|
| `anil` | `anil@personalfinance.app` |
| `sujatha` | `sujatha@personalfinance.app` |

Choose new, strong passwords. Only emails listed in `personalFinance_users` can see data — to add someone, create the auth user and insert their email there.
Recommended: Authentication → Providers → Email → turn **off** "Allow new users to sign up".

### 3. Turn on GitHub Pages
After the first workflow run: repo **Settings → Pages → Source: Deploy from a branch → `gh-pages` / root**.
Website: `https://techtool4u.github.io/PersonalFinance/`

### 4. Import existing data
Sign in → Overview → **📂 Restore** → pick your `vault-data.json`. This uploads everything into Supabase.
(Keep `vault-data.json` out of the repo — it is public.)

## Android APK
Every push to `main` produces `FinanceVault-1.0.<n>.apk` under **Releases** (and as a workflow artifact). Download it on the phone and install (allow "install unknown apps").

Builds are debug-signed by default; since the debug key changes each run you may need to uninstall before updating. For in-place updates add these repo secrets and the workflow builds a signed release APK instead:
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`

```bash
keytool -genkey -v -keystore release.jks -alias financevault -keyalg RSA -keysize 2048 -validity 10000
```

```bash
base64 -w0 release.jks
```

## Local preview
```bash
npm run serve
```
