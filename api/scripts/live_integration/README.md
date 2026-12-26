# Live API integration (Render + Supabase)

Sequential HTTP checks against a **deployed** API. **Register and login create real users** in your Supabase project.

Not part of `./mvnw test` (that suite mocks Supabase).

## Setup

```bash
cd api/scripts/live_integration
python3 -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

Add to [api/.env](../../.env) (see [env.example](env.example)):

```env
STORE_IT_API_BASE_URL=https://your-service.onrender.com
STORE_IT_INTTEST_PASSWORD=your-strong-password
```

- **`STORE_IT_API_BASE_URL`** — public URL of your Render Web Service (e.g. `https://store-it-0voh.onrender.com`), no trailing slash.
- **`STORE_IT_INTTEST_PASSWORD`** — a password **you invent** for the script. Each run registers a new email and uses this as that user’s auth password. It is **not** the Supabase project password, **not** the database password, and **not** `STORE_IT_SUPABASE_ANON_KEY`.

## Run

```bash
source .venv/bin/activate
python auth.py
```

Or export vars without `.env`:

```bash
export STORE_IT_API_BASE_URL=https://your-service.onrender.com
export STORE_IT_INTTEST_PASSWORD='your-strong-password'
python auth.py
```

## What it does (in order)

1. `GET /health` (retries for Render cold start)
2. `POST /api/v1/auth/register` — new `store-it-inttest-<uuid>@example.com` each run
3. `POST /api/v1/auth/login` — same user
4. `GET /api/v1/profile` — Bearer token
5. `GET /api/v1/households` — Bearer token

Exit code `0` if all pass; `1` on failure.

## Supabase email confirmation

If register requires confirmed email, step 2 may return 401/400 without `accessToken`. Step 3 (login) still runs; it will fail until the user is confirmed. Turn off confirm for dev or confirm the test inbox if you use a real domain.