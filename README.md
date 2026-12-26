# Store it

Write down where you put your belongings, and find them when you need to.

A **household** is the space everyone in that home shares. It has a unique id on the server and a name that may repeat (`Home` and `Home` are allowed). A person signs in with email and password (Supabase Auth) and has a **name** on their profile. Several people can belong to the same household.

A place can sit inside another place, so a drawer can live in a closet, and that closet can live in a bedroom.

## What you keep

**Location.** A named place in a household. It may have a parent location. Together, locations form a tree. Two roots are siblings with no parent.

**Item.** A named thing, plus an optional note about it. It usually sits in one location; `location_id` may be null when it is **out of storage** (taken out, but not deleted from the catalog).

**Change.** When something is relocated or soft-deleted, the database adds a history row: who did it, when, and for a move, from where and to where. Creates and renames do not appear in that log.

Every row has `created_at`, `updated_at`, and `deleted_at`. Delete means setting `deleted_at` (soft delete), not removing the row.

## Rules

- Two locations may share a name when their parents differ. Two locations with the same parent may not, including two roots. Soft-deleted locations do not hold the name.
- Two items may share a name when their locations differ. Two items in the same location may not. Soft-deleted items do not hold the name. Only one live item with the same name may be out of storage per household.
- A location that still has items cannot be deleted.
- Items in a child location also block deletion of every ancestor. Emptying only the parent is not enough if a descendant still holds something.

Example: `Bedroom` contains `Closet`, and `Closet` holds a coat. `Bedroom` cannot be deleted until that coat is gone.

## Apps

One repository, four folders, one Supabase backend.

| Folder | Role |
| --- | --- |
| `mobile/` | Flutter app |
| `web/` | Angular app |
| `api/` | Optional Quarkus API (validates Supabase JWT, forwards to PostgREST) |
| `supabase/` | PostgreSQL, the generated API, and auth |

Both apps talk to the same Supabase project (free plan). [api/](api/) is an optional hosted HTTP layer (for example on Render); mobile can keep using Supabase directly.

## Not in the first build

**Deleting a location that still has items.** The app will warn, then offer three choices: delete every item and then the location, move every item somewhere else and then delete the location, or decide item by item. Descendants still count as part of the location being deleted.

**Photos.** A location and an item will each be able to have a photo the user takes.

**Offline.** Both apps will work without a network connection. Changes made offline sync when the connection returns.

**Household invitation.** A member sends a link (for example in WhatsApp). Opening the link is how another person joins, after signing in and confirming.

**Delete household.** A household can be deleted. Who may do that is still open: an admin, any member, or every member agreeing first.

**Item lookup reminder.** After someone checks where an item is, they may have taken it out. The next day, remind them to update the catalog only if they have not already removed, relocated, or updated that item.

**Out of storage (apps).** UI to mark an item out of storage and put it back is not built yet; the schema allows `location_id` null.

**Permanently delete items (apps).** Users can remove an item from the catalog for good; the server keeps a soft-deleted row (`deleted_at`), not a hard delete.

## Status

The household schema is in [supabase/migrations](supabase/migrations) and linked to the hosted Supabase project. [mobile/](mobile/) has authentication domain and data layers (Supabase); presentation (screens) is not built yet. [api/](api/) is a Quarkus service with health, login/register, profile, and household list endpoints—not deployed publicly yet. The web app is not scaffolded yet.

## Immediate next steps

1. **Align database migration history with the repo** — Hosted Supabase must track the same versions as [supabase/migrations](supabase/migrations). Link the project (`supabase link`), then confirm `supabase migration list --remote` matches local files. If schema was applied in the SQL editor, baseline with `supabase migration repair <version> --status applied --remote` per file (do not re-paste SQL). New schema changes: add a timestamped migration in the repo and run `supabase db push --remote`. The API’s `STORE_IT_SUPABASE_*` env vars (Render and [api/.env](api/.env)) must point at **that same** Supabase project.
2. **Run the public free API** — Deploy [api/](api/) to Render (free tier) using [render.yaml](render.yaml) and the four `STORE_IT_SUPABASE_*` variables from [api/env.example](api/env.example). **Docker:** root directory `api`, Dockerfile `Dockerfile` (or Blueprint from `render.yaml`). Confirm `GET /health` on the Render URL.
3. **Test in Postman** — Import [api/postman/store-it-api.postman_collection.json](api/postman/store-it-api.postman_collection.json). Set `apiBaseUrl`, `testLogin`, and `testPassword`. Run **Login**, then **Profile** and **Households**. Details in [api/README.md](api/README.md).
4. **Login and register (mobile)** — Add sign-in and sign-up screens in [mobile/](mobile/) and wire them to the existing use cases (`SignIn`, `SignUp`, `GetCurrentUser`) and Supabase bootstrap. The API already exposes `POST /api/v1/auth/login` and `/register` for Postman and other clients; mobile can keep Supabase direct or switch to the API later.