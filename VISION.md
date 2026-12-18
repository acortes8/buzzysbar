# Buzzy's Bar: vision

*Agreed 2026-10-30. This replaces the original curator/member spec in `README.md`. All six phases of the roadmap were built by December 2026; what's next is under [Open questions](#open-questions).*

## In one line

A logbook of every version of every tiki drink we've tried, at bars, from books, or made at home, and who we tried it with. Over time it becomes the way we decide what to make or order next.

## Who it's for

Me, my family, and the friends we drink with. The group changes all the time: sometimes it's everyone, sometimes a few of us, sometimes just one person, and new people join. The app is built for our own use first. It also has to work as a portfolio piece, which shapes how privacy works (see [Private, but showable](#private-but-showable)).

## The core idea: the occasion

What we actually do is go to a tiki bar (or make drinks at home), order or make several drinks, share them, take photos, and compare them with every other version of that drink we've had. So the center of the app is the **occasion**, not the recipe.

```
Person ──< Attendance >── Occasion ── at a Place (a bar, or home)
                             │
                             ├── photos (decor, group shots)
                             └──< Tasting ── of a Drink
                                     │         (optionally using a Recipe,
                                     │          which may be a riff on another)
                                     ├── photo of the drink
                                     └──< Rating ── by a Person who was there
```

- **Person:** anyone who drinks with us. It's separate from a login: a friend can appear in the log without ever signing up. A Person can be linked to a `User` account later if they want to add their own entries.
- **Occasion:** a date, a place, and who came. Don't call this model `Session`, because the authentication generator already uses that name.
- **Place:** a bar, or home.
- **Drink:** just a name and identity: Mai Tai, Saturn, or a bar's house original. It's cheap to create.
- **Recipe:** optional. It has a source (a book and page, a bartender, or "our riff") and can point to the recipe it's based on. Riffs are a link between recipes, not a level in a tree.
- **Tasting:** one drink at one occasion. At home it can point to the recipe used. At a bar, it usually has no recipe.
- **Rating:** one person's score and notes for a tasting. A tasting can have zero or more ratings, and any signed-in user can enter ratings for anyone who was there.

**The 15-second test:** someone at a bar who knows only a drink's name must be able to log it in about 15 seconds. Ratings, photos and notes are always optional and can be added later.

**The question it must answer well:** "Show me every Saturn we've had, at bars and at home, ranked, and who liked which one best."

## Photos

- **Occasion photos:** decor, the room, group shots.
- **Drink photos:** attached to a tasting, so they show up next to every other version of that drink.
- **Practical notes:**
  - iPhones save photos as HEIC by default, so accept HEIC and convert it (or make sure uploads arrive as JPEG). The current image check only allows GIF, JPEG and PNG.
  - Phone photos are large, so use Active Storage variants for display sizes from the start.

## Private, but showable

The app is **private by default**, and it can still be shown off in three ways:

1. **Chosen items made public.** Mark individual things public, like a bar review, a drink ranking, or a photo of a drink or the decor. buzzysbar.com shows them as public pages. Photos of people and recipes copied from books never go public; this handles both privacy and copyright. Building this means visibility scopes, authorization checks, and making sure private data can't leak into public pages.
2. **A demo account.** A "Try the demo" button logs visitors into a sandbox with made-up data: fictional people, occasions, ratings and photos. A scheduled Solid Queue job resets it every night. Demo recipes are written in our own words or use well-known classics.
3. **The code and the write-up.** A clear README, good tests and CI, plus a write-up on alejandrocortes.dev about the design decisions: the occasion-centered model, a changing group of people, and private-with-public-sharing.

## The home bar

- **Bottles we own, grouped by ingredient.** A recipe calls for "aged Jamaican rum," and any open bottle of that ingredient counts. Staples like lime juice can be marked "always on hand" instead of tracked as bottles.
- **Homemade syrups with freshness.** Orgeat, falernum, cinnamon syrup and the like, with the date each was made, so we know when one needs replacing.
- **"What can we make tonight?"** It suggests recipes we have everything for, those missing one ingredient, and "which bottle should we buy next to unlock the most new drinks?"

## Roadmap

This is an ongoing hobby. Each phase should be usable on its own.

1. **Logbook.** People, Places, Occasions, Drinks, Tastings, Ratings and photos. This is enough to log real outings.
2. **Demo account** with seed data and the nightly reset. From here on the site can be shown at every stage.
3. **Public sharing.** Visibility settings plus public pages for chosen bar reviews, rankings and photos.
4. **Recipe library.** Recipes with sources (book and page, bartender), and riffs linked to the recipe they're based on.
5. **Home bar.** Bottles, syrups with freshness dates, and "what can we make." *(Built December 2026.)*
6. **Extras.** Rankings and comparisons, stats, a map and "passport" of bars, a wishlist of bars and drinks, and "drinks from this book we haven't tried yet." *(Built December 2026.)*

## What happens to the current code

- **Kept:** the Rails 8 stack, authentication, the Kamal deployment, CI, and the buzzysbar.com domain.
- **Repurposed:**
  - `Beverage` is really a recipe ("Hurricane" and "Smuggler's Cove Hurricane" are two recipes for one drink), so it becomes `Recipe` in phase 4, keeping its styled pages and seed recipes. `Drink` is a separate, lightweight model added in phase 1.
  - `Review` was removed; `Tasting` and `Rating` replace it.
  - `User` stays as the login account, linked to a `Person`.
- **Dropped:** the curator/member roles, public sign-up, collections, and comments and moderation. Accounts are invite-only.

## Decided

- **Public by default?** No. Everything is opt-in, one item at a time. *(2026-11-04)*
- **People on public pages:** never named. Public pages show average scores and how many people rated, not who. *(2026-11-04)*
- **Ratings:** 1–5 in half points. *(phase 1)*
- **The occasion model's name:** `Occasion`. Public URLs can use friendlier words without renaming it. *(2026-11-04)* The interface calls the list of them the "Logbook" and each one a "visit", since "log" already means logging one drink. *(2026-12-17)*
- **Public recipes:** opt-in like everything else, and a recipe whose source is a book can never be published. Existing recipes start unpublished. *(2026-11-13)*
- **Recipe sources:** a `Book` record (title, author) with a page number, or a credit for a bartender or bar, or "ours". *(2026-11-13)*
- **Required recipe fields:** title, drink, ingredients and instructions. The photo and description are optional. *(2026-11-13)*
- **Recipe ingredients:** structured lines (amount, unit, ingredient, note, garnish), each pointing to an `Ingredient` in the logbook, so the home bar can match recipes to bottles. *(phase 5)*
- **Ingredient categories:** flat for now. "Aged Jamaican rum" and "aged rum" are separate ingredients; a hierarchy (any aged rum counts) can come later if it's missed. *(phase 5)*
- **Home bars:** one per logbook. *(phase 5)*
- **Homes:** as many as we need. A home is any Place that isn't a bar, such as someone's place where we had drinks, so different family members' homes are separate Places. *(2026-12-04)*
- **Starting an occasion:** only by logging a drink. Nobody starts an occasion without one, so a separate "New occasion" form was just a second, confusing way in. The log form picks the occasion already logged that night, and "tonight" runs until 5 AM. *(2026-12-17)*
- **Locations on the map:** bars only. A home's location is someone's address, so homes never keep one. *(phase 6)*
- **The wishlist:** drinks and places flagged "want to try", shared by the whole logbook, and cleared automatically once we've logged the drink or visited the place. *(phase 6)*
- **Old `/beverages` links** redirect to the public `/cocktails` pages (a `/beverages/:id` link goes to `/cocktails/:id`), since those links were public. *(2026-11-13)*

## Open questions

- **Requesting an account.** Accounts are invite-only today. An idea under consideration: a sign-up form where someone requests an account, and a page only Alejandro can see to approve or decline each request, so the group stays in control of who joins. This would revisit "public sign-up" under *Dropped* above. Undecided.
- Does someone without an account ever need to see the private side, for example through a share link to one occasion? Undecided; account requests might cover it.
