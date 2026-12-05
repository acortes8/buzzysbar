# Buzzy's Bar

A private logbook of tiki drinks tried by family and friends, at bars and at
home. Live at [buzzysbar.com](https://buzzysbar.com), where **Try the demo**
signs you in to a sandbox of made-up data that resets every night.

Where the app is going, and why it's built this way, is in [`VISION.md`](VISION.md).

## What it does

- **Logbook.** An occasion is a place, a date and who came. Each drink tasted
  there gets per-person ratings (1–5 in half points), notes and a photo.
  "Log a drink" needs only the drink and place names, so it takes about 15
  seconds at a bar.
- **Recipes.** Recipes belong to a drink, record where they came from (a book
  and page, a bartender, a bar, or our own), and can be riffs on each other.
  Ingredients are structured lines: amount, unit, ingredient, note, garnish.
- **Home bar.** Bottles we own, homemade syrups with freshness dates, staples
  that are always on hand, and "What can we make tonight?": recipes we have
  everything for, ones missing one ingredient, and what to buy next.
- **Comparing and planning.** Every version of a drink we've had, ranked, with
  each person's favorite; stats; a book's recipes we haven't made yet; a
  wishlist of bars and drinks; and a map and "passport" of the bars we've been to.
- **Private, but showable.** Everything is private until published, one item
  at a time: a drink's ranking, a bar's review, a photo with no people in it,
  or one of our own recipes (never one from a book). Public pages never name
  people.

## Design notes

- **Occasion-centered.** The model is `Person` ↔ `Occasion` (at a `Place`) →
  `Tasting` (of a `Drink`, optionally using a `Recipe`) → `Rating`. A `Person`
  is separate from a login `User`, so friends can be in the log without an account.
- **Logbooks.** Every record belongs to a `Logbook` (the family's, or the
  demo's), and controllers reach records only through `Current.logbook`, so
  another logbook's records are a 404. `test/controllers/logbook_isolation_test.rb` covers it.
- **Plain Ruby for the questions.** `DrinkLog` (a form object), `HomeBar`,
  `LogbookStats` and `DemoLogbook` live in `app/models` without a table.
- **Content security policy.** Browsers run scripts only from our own domain,
  and a system test fails if any main page loads something the policy blocks.
- **Background work** runs on Solid Queue, including the nightly demo reset.

## Stack

- Ruby 3.4.13, Rails 8.1, PostgreSQL 17
- Hotwire (Turbo, Stimulus), importmap, Propshaft, Tailwind CSS v4
- Active Storage (libvips for image variants) and Action Text
- Solid Queue, Solid Cache, Solid Cable
- Leaflet with OpenStreetMap tiles for the bar map (vendored, no CDN)
- Minitest: model, controller and system tests
- Deployed with Kamal 2 to a single Hetzner server

## Running locally

Install libvips (`brew install vips`) for image resizing, then:

```sh
bin/setup      # install gems, prepare the database
bin/dev        # Rails server plus the Tailwind watcher
```

`docker-compose.yml` can also run the app with a Postgres container.
`bin/rails db:seed` loads sample recipes and the demo logbook, and is safe to run again.

## Tests

```sh
bin/rails test          # model and controller tests
bin/rails test:system   # system tests (headless Chrome)
bin/ci                  # everything CI runs: RuboCop, Brakeman, audits, tests, seeds
```

GitHub Actions runs the same checks on every pull request.

## Deploying

`bin/kamal deploy` from a clean `main` that matches GitHub (a pre-build hook
checks). The image builds on the Mac with Docker Desktop and is pushed to
Docker Hub; the server only pulls and runs it. Secrets come from the macOS
Keychain through `.kamal/secrets`.
