# Store it

Write down where you put your belongings, and find them when you need to.

A **household** is the space everyone in that home shares. It has a unique id on the server and a name that may repeat (`Home` and `Home` are allowed). A person signs in with email and password (Supabase Auth) and has a **name** on their profile. Several people can belong to the same household.

A place can sit inside another place, so a drawer can live in a closet, and that closet can live in a bedroom.

## What you keep

**Location.** A named place in a household. It may have a parent location. Together, locations form a tree. Two roots are siblings with no parent.

**Item.** A named thing in one location, plus an optional note about it.

**Change.** When something is relocated or soft-deleted, the database adds a history row: who did it, when, and for a move, from where and to where. Creates and renames do not appear in that log.

Every row has `created_at`, `updated_at`, and `deleted_at`. Delete means setting `deleted_at` (soft delete), not removing the row.

## Rules

- Two locations may share a name when their parents differ. Two locations with the same parent may not, including two roots. Soft-deleted locations do not hold the name.
- Two items may share a name when their locations differ. Two items in the same location may not. Soft-deleted items do not hold the name.
- A location that still has items cannot be deleted.
- Items in a child location also block deletion of every ancestor. Emptying only the parent is not enough if a descendant still holds something.

Example: `Bedroom` contains `Closet`, and `Closet` holds a coat. `Bedroom` cannot be deleted until that coat is gone.

## Apps

One repository, three folders, one backend.

| Folder | Role |
| --- | --- |
| `mobile/` | Flutter app |
| `web/` | Angular app |
| `supabase/` | PostgreSQL, the generated API, and auth |

Both apps talk to the same Supabase project (free plan). There is no separate API server.

## Not in the first build

**Deleting a location that still has items.** The app will warn, then offer three choices: delete every item and then the location, move every item somewhere else and then delete the location, or decide item by item. Descendants still count as part of the location being deleted.

**Photos.** A location and an item will each be able to have a photo the user takes.

**Offline.** Both apps will work without a network connection. Changes made offline sync when the connection returns.

**Household invitation.** A member sends a link (for example in WhatsApp). Opening the link is how another person joins, after signing in and confirming.

**Delete household.** A household can be deleted. Who may do that is still open: an admin, any member, or every member agreeing first.

## Status

The household schema lives in [supabase/migrations](supabase/migrations). [mobile/](mobile/) is a Flutter placeholder (default template). The web app is not scaffolded yet.