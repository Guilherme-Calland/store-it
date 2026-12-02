# Store it

Write down where you put your belongings, and find them when you need to.

Each person keeps their own places and the things stored in them. A place can sit inside another place, so a drawer can live in a closet, and that closet can live in a bedroom.

## What you keep

**Location.** A named place. It may have a parent location. Together, locations form a tree. Two roots are siblings with no parent.

**Item.** A named thing in one location, plus an optional note about it.

## Rules

- Two locations may share a name when their parents differ. Two locations with the same parent may not, including two roots.
- Two items may share a name when their locations differ. Two items in the same location may not.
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

## Status

The product is specified. The apps and the database are not scaffolded yet.
