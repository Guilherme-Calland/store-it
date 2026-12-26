# Store it API

Quarkus service that sits **alongside** Supabase: it verifies Supabase access tokens and calls PostgREST with the same `Authorization` header so **row-level security** still applies. Mobile continues to use `supabase_flutter` directly; this API is for clients or flows that need a dedicated HTTP backend (for example Render).

## Endpoints

| Method | Path | Auth | Description |
| --- | --- | --- | --- |
| `GET` | `/health` | No | Liveness for Render and probes |
| `POST` | `/api/v1/auth/login` | No | Sign in (`login`, `password`) → Supabase session tokens |
| `POST` | `/api/v1/auth/register` | No | Sign up (`login`, `password`) → session when Supabase returns one |
| `GET` | `/api/v1/profile` | Bearer (Supabase JWT) | Current user profile |
| `GET` | `/api/v1/households` | Bearer | Households the user belongs to |

Send the same access token the mobile app gets from Supabase Auth:

```http
Authorization: Bearer <access_token>
```

## Configuration

Copy [env.example](env.example) to `.env` and set values from the Supabase project **Settings → API**:

| Variable | Example |
| --- | --- |
| `STORE_IT_SUPABASE_URL` | `https://abcdef.supabase.co` |
| `STORE_IT_SUPABASE_ANON_KEY` | anon / publishable key |
| `STORE_IT_SUPABASE_JWT_ISSUER` | `https://abcdef.supabase.co/auth/v1` |
| `STORE_IT_SUPABASE_JWKS_URL` | `https://abcdef.supabase.co/auth/v1/.well-known/jwks.json` |

Export them in the shell or pass them to Docker / Render.

## Local development

```shell
cd api
export $(grep -v '^#' .env | xargs)   # after you create .env
./mvnw quarkus:dev
```

## Tests and format

```shell
./mvnw test
./mvnw -q spotless:apply

### Live integration (Render + real Supabase)

See [scripts/live_integration/README.md](scripts/live_integration/README.md). Python runner: register → login → profile → households against `STORE_IT_API_BASE_URL`.
```

## Deploy on Render

1. Create a **Web Service** from this repo (or use [render.yaml](../render.yaml) at the repo root).
2. Set **Root directory** to `api` if you use the Dockerfile only under `api/`.
3. Add the four `STORE_IT_SUPABASE_*` environment variables.
4. Health check path: `/health`.

Free instances may sleep when idle; the first request after sleep can be slow.

## Immediate next steps

### 0. Same Supabase project as migrations

The API only forwards to PostgREST; it does not own schema. Before deploy, ensure hosted [supabase/migrations](../supabase/migrations) history matches the repo (`supabase migration list --remote`) and that these env vars use **that** project’s URL and anon key—not a different ref.

### 1. Deploy the public API (Render, free)

1. Push this repo to GitHub (if it is not there yet).
2. In [Render](https://render.com), **New → Blueprint** or **Web Service** and point at the repo.
3. **Docker:** set **Root directory** to `api`, **Dockerfile** to `Dockerfile` (or use [render.yaml](../render.yaml) with context `api`). Health check `/health`, **Free** plan.
4. Set environment variables (from Supabase **Settings → API**):
   - `STORE_IT_SUPABASE_URL` — Project URL (`https://<ref>.supabase.co`)
   - `STORE_IT_SUPABASE_ANON_KEY` — anon / publishable key
   - `STORE_IT_SUPABASE_JWT_ISSUER` — `https://<ref>.supabase.co/auth/v1`
   - `STORE_IT_SUPABASE_JWKS_URL` — `https://<ref>.supabase.co/auth/v1/.well-known/jwks.json`
5. After deploy, open `https://<your-service>.onrender.com/health` and expect `{"status":"ok"}`.

### 2. Test in Postman

1. Import [postman/store-it-api.postman_collection.json](postman/store-it-api.postman_collection.json).
2. Collection variables:
   - `apiBaseUrl` — your Render URL (no trailing slash) or `http://localhost:8080`
   - `supabaseUrl`, `supabaseAnonKey` — same project as the API env vars
   - `testEmail`, `testPassword` — a user in Supabase Auth
3. Set `testLogin` and `testPassword` (Supabase Auth user). Run **API → Login**; the test script sets `accessToken`.
4. Run **Profile** and **Households**; expect `200` and JSON arrays/objects.

### 3. Login and register (mobile, next)

Build Flutter sign-in and sign-up UI in [mobile/](../mobile/) using existing `SignIn` / `SignUp` use cases. No new API routes required for auth until you choose to route mobile traffic through this service.