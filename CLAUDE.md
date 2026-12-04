# Buzzy's Bar: project brief

Cocktail recipe web app by Alejandro Cortes, live at `buzzysbar.com`. A ground-up rewrite of an earlier version, started January 2025 to use Rails 8 and current practices (influenced by *Agile Web Development with Rails* and Sandi Metz's *Practical Object-Oriented Design*). Still in progress. It is also a featured project on Alejandro's portfolio (`alejandrocortes.dev`), so finished work should be easy to describe in a write-up.

## How we work

Alejandro is a recent CS graduate whose strongest stack is Ruby on Rails. Keep code idiomatic Rails ("the Rails way" first) and explain non-obvious choices briefly. Work in small steps and check in between them. Do not add gems, npm packages, or a front-end framework without asking. Never deploy (`bin/kamal ...`) or touch the production server without asking first.

## Stack

- Ruby 3.4.13 (`.ruby-version`), Rails 8.1 (`config.load_defaults 8.1`)
- PostgreSQL 17
- Hotwire (Turbo, Stimulus), importmap (no JS bundler), Propshaft
- Tailwind CSS v4 via `tailwindcss-rails`; the theme lives in `app/assets/tailwind/application.css`: a dark "tiki bar" palette (`lagoon-*` backgrounds, `cream` text, `muted`, `accent` orange with `ink` text on it, `gold` scores) and shared component classes (`card`, `tag`, `page-title`, `section-title`, `eyebrow`, `score`, `button-primary`/`-secondary`/`-tertiary`, `actions` for a row of buttons, `input`, `field-label`, `hint`, `chip` for checkboxes shown as pills, `flash-notice`/`flash-alert`, `nav-link`, `tab-link`). Use `input_class(record, :attribute)` for form fields and `nav_link_to` for nav links (`ApplicationHelper`). Pacifico is only for the logo. Signed-in phones get a bottom tab bar instead of the header nav.
- Active Storage (images, `image_processing`), Action Text (rich text)
- Solid Queue, Solid Cache, Solid Cable (no Redis)
- Authentication from the Rails 8 generator (`Session`, `Current`, `has_secure_password`)
- Minitest: model, controller, and system tests

## Commands

- `bin/dev`: run the app locally (Rails server plus Tailwind watcher, from `Procfile.dev`). `docker-compose.yml` can also run the app with a Postgres container.
- `bin/rails test` and `bin/rails test:system`: run tests
- `bin/ci`: runs every check locally (setup, RuboCop, Brakeman, importmap audit, tests, seeds, system tests), as listed in `config/ci.rb`. GitHub CI (`.github/workflows/ci.yml`) runs the same checks.
- `bin/rails db:seed`: sample recipes in the Family logbook (found by drink and title, so it's safe to rerun) and the demo logbook.

Run `bin/ci` before calling a change done.

In system tests, use the helpers in `test/application_system_test_case.rb` (`sign_in_as`, `enter`, `press`, `accept_confirm_dialog`) instead of `fill_in`, `click_on` and `accept_confirm`. Headless Chrome intermittently drops or delays native input, locally and in CI, so those helpers act through the DOM. CI runs on `ubuntu-24.04`, since `ubuntu-latest` had no prebuilt Ruby 3.4.2 when CI was set up.

## Deployment

- Kamal 2 to a single Hetzner server (`config/deploy.yml`). Images build on the Mac with Docker Desktop (which must be running to deploy; `amd64` is emulated on Apple silicon) and are cached in Docker Hub. Don't build on the server: it has ~2 GB of RAM (plus 2 GB swap), and compiling gems there took the site down in November 2026.
- Containers: web, a job runner (`solid_queue:start`), and Postgres as a Kamal accessory. kamal-proxy handles HTTPS for `buzzysbar.com` and `www.buzzysbar.com`.
- The app reaches Postgres by its container name, `buzzysbar-postgres` (`POSTGRES_HOST`), on the `kamal` Docker network. Don't use a container IP: it changes when the container restarts, which took the site down in October 2026.
- Deploy secrets (`KAMAL_REGISTRY_PASSWORD`, `POSTGRES_PASSWORD`) are read from the macOS Keychain under the account `buzzysbar`; see `.kamal/secrets`.
- Uploads persist on the `buzzysbar_storage` volume.
- Deploy from `main` after merging: Kamal builds whatever is checked out, so `.kamal/hooks/pre-build` stops a deploy unless the checkout is a clean `main` matching `main` on GitHub (`ALLOW_UNMERGED_DEPLOY=1` overrides it in an emergency). For one-off commands, `bin/kamal app exec --primary '...'` runs once instead of once per role.
- Secrets come from `.kamal/secrets`. Never commit secret values or `config/master.key`.

## The product

**`VISION.md` is the source of truth for where the app is going.** It replaces the original curator/member spec in `README.md`. In short: a private logbook of tiki drinks tried by a changing group of family and friends, at bars and at home. It's built around occasions (place, date, who came), tastings of drinks (optionally using a recipe), per-person ratings, and photos. It's private by default, with chosen items made public and a demo account for portfolio visitors. Follow the roadmap in `VISION.md`; don't build the dropped features (roles, collections, comments, public sign-up).

- Keep logging fast: someone at a bar who knows only a drink's name must be able to log it in about 15 seconds. Ratings, photos and notes stay optional.
- Don't name a model `Session` (the authentication generator uses it). A `Person` is separate from a login `User`.
- Never make photos of people, or recipes copied from books, public.

### Built so far

- `Recipe` (phase 4, formerly `Beverage`): belongs to a `Drink`, and through it to a logbook (`Current.logbook.recipes`). Title (unique per drink), at least one ingredient line and rich-text `instruction_section` are required; the `featured_image` and rich-text `description` are optional. The form picks the drink by name (`Drink.find_or_initialize_by_name`, shared with `DrinkLog`). A recipe's `source` is `ours`, `book` (a `Book` per logbook, picked by title, plus `page`), `bartender` or `bar` (`credit`), or nil if not recorded. Only recipes with a known source that isn't a book can be `published`; they get public pages at `/cocktails/:id` (`CocktailsController`, sharing `recipes/_sections` with the private page), and old `/beverages` links redirect there. A riff is a recipe `based_on` another in the same logbook (no cycles); deleting the original keeps its riffs. Public pages name an original or riffs only if they're published too. A `Tasting` can use a recipe for its own drink (chosen under "Rate or edit", not when logging); the recipe page lists those tastings, deleting the recipe keeps them, and a recipe a tasting used can't move to another drink. The index refreshes live per logbook (`broadcast_refresh_later_to drink.logbook, :recipes`). Drinks with recipes can't be deleted.
- `User`: name and email (both unique), password, sessions. Login, logout, and password reset. No public sign-up; accounts are invite-only.
- Phase 1 so far (branch `phase-1-logbook`): `Person` (optionally linked to a `User`), `Place` (bar or home), `Occasion` with `Attendance`, `Drink` (a unique name plus an optional description), and `Tasting` (a drink at an occasion) with per-person `Rating`s (1–5 in half points, only by people who came). Records with history (people, places, drinks) can't be deleted. The old `Review` model was removed.
- Photos: occasions have many `Photo` records (each with one `image`, so it can be published on its own); tastings have one `photo`, and recipes have a `featured_image`. Rules live in `PhotoAttachments` (JPEG, PNG, GIF, WebP, HEIC; 25 MB max), and `:thumb`/`:large` variants convert to JPEG. Resizing needs libvips: it's in the Dockerfile and in GitHub CI's packages, and locally it's `brew install vips`. System tests do process variants, since the browser loads the images.
- Logging: `DrinkLog` (`app/models/drink_log.rb`, a form object) powers "Log a drink" at `/log/new`. Only drink and place names are required. It finds or creates the place, drink, people and the occasion at that place on that date, then adds the tasting. Ratings are added afterwards via "Rate or edit".
- Logbooks: every `User`, `Person`, `Place`, `Drink` and `Occasion` belongs to a `Logbook` (the family's, and later the demo's). Controllers and forms reach records through `Current.logbook` (e.g. `Current.logbook.occasions.find`), so another logbook's records are a 404. `SameLogbookValidator` rejects ids that link across logbooks. Drink names are unique per logbook. `test/controllers/logbook_isolation_test.rb` covers it.
- Demo: `DemoLogbook` (`app/models/demo_logbook.rb`) builds made-up people, bars, occasions, tastings and ratings, plus recipes (classics in our own words, a made-up bartender and book, a riff, some used by tastings; none published) and a home bar (made-up brands, always-on-hand staples, syrups at each freshness, and missing a couple of ingredients so "What can we make?" suggests buying them), and a wishlist for the demo user (`demo@buzzysbar.com`, random password). `DemoLogbook.reset!` clears the demo logbook and rebuilds it, keeping the same user; dates count back from today. `db/seeds.rb` runs it, and `ResetDemoJob` runs it every night at 4 AM Central (`config/recurring.yml`, production only), also signing out demo sessions older than a day. "Try the demo" on the sign-in page (`DemosController`, `POST /demo`) signs visitors in as the demo user, building the demo if it's missing. Demo visitors are anonymous, so `prevent_in_demo` (`ApplicationController`) blocks them from changing users, and photo uploads are off; `demo?` is a helper for views.
- Public sharing (phase 3) so far: everything is private until published, one item at a time. A drink with `published` checked gets a public ranking at `/rankings/:id` (`RankingsController`, no login), and a published bar (`Place`, never a home) gets a public review at `/bars/:id` (`BarsController`): its `review` text, visits, and each drink's average score. Photos can be published too, which means "no people in it": a tasting's photo (`photo_published`; a new upload or a removed photo unpublishes it) shows on those pages, and an occasion's `Photo` (`published`, bars only, never homes) shows on the bar's review. Public views are separate from the private ones and show only the bar (or "At home"), the month, average scores and published photos: never people's names, notes or unpublished photos. Demo visitors can't publish.
- Home bar (phase 5): an `Ingredient` per logbook (unique name, a `kind`: spirit, liqueur, syrup, juice, bitters, other) and `Bottle`s of it (optional brand, `finished_on`; finished bottles are kept). Something homemade has a bottle `made_on` date; with the ingredient's `keeps_for_days`, `Bottle#freshness` is `:fresh`, `:use_soon` (last quarter of its life) or `:past_it`. `/home_bar` (`HomeBarsController`) groups ingredients with bottles by kind and lists the ones only recipes use. A recipe's ingredients are `RecipeIngredient` lines (amount stored as a decimal and shown as a fraction, a unit from `RecipeIngredient::UNITS`, the ingredient, a note, and `garnish`), entered as nested rows on the recipe form (`ingredient_lines_controller.js`) and found or created by name in the recipe's logbook with a guessed kind (`Ingredient.guess_kind`). `RecipeIngredient.parse` reads lines like "1 1/4 ounces gin, chilled"; the demo and seeds use it. Recipes from before lines had rich-text `ingredient_section`; a migration (`ConvertOldRecipeIngredients`) read it into lines, and a later one deleted the old text. Ingredients used by a bottle or recipe can't be deleted. `HomeBar` (`app/models/home_bar.rb`) works out what a logbook can make: an ingredient is in stock if it's `on_hand` ("always on hand", for staples like lime juice) or has an open bottle that isn't past it; garnishes never count. `/home_bar/tonight` shows recipes ready to make, those missing one ingredient, and what to buy next.
- Extras (phase 6) so far: the private drink page ranks every tasting of the drink best first (`Drink#ranked_tastings`, shared with the public ranking), or newest first with `?sort=date`, and lists "Favorites": each person's best rating of it (`Drink#favorite_ratings`). A book's page lists the recipes we haven't made yet (no tasting used them; `Recipe#tried?`) before the ones we have. `/stats` (`StatsController`, `LogbookStats`) shows totals, the most logged and best rated drinks (at least `LogbookStats::MIN_RATINGS` ratings), the bars we go to most, and each person's rating count, average and favorite drink, plus a bar chart of drinks logged per month for the last year (plain HTML and CSS, with a screen-reader table). The wishlist (`/wishlist`, `WishlistsController`) is drinks and places marked `want_to_try` (with an optional `wishlist_note`), added from their forms or by name on the page (`Wishlist::DrinksController`, `Wishlist::PlacesController`; removing keeps the record). A new tasting of a drink or occasion at a place takes it off (callbacks in `Tasting` and `Occasion`), and "Log it" opens the log form with the name filled in.
- The home page is the occasions list. Rankings and bar reviews are public; everything else requires login.
- The time zone is Central (`config.time_zone`), so late-night logs get the right date.

### Known issues

None right now.
