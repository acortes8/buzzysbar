# Builds the demo logbook that portfolio visitors sign in to: made-up people,
# bars, occasions, tastings, ratings, recipes, a home bar and a wishlist. reset! clears it and builds it again,
# so anything visitors change only lasts until the next reset. It also signs
# out visitors who started more than a day ago, so sessions don't pile up.
class DemoLogbook
  NAME = "Demo"
  USER_NAME = "Demo"
  EMAIL_ADDRESS = "demo@buzzysbar.com"

  # The demo user logs drinks as "You".
  PEOPLE = [ "You", "Maya", "Theo", "Priya", "Sam" ]

  PLACES = {
    "The Coconut Lantern" => :bar,
    "Lava Room" => :bar,
    "The Driftwood" => :bar,
    "Maya's place" => :home
  }

  # Made-up spots for the made-up bars, around Chicago, for the bar map.
  LOCATIONS = {
    "The Coconut Lantern" => [ 41.8932, -87.6352 ],
    "Lava Room" => [ 41.9105, -87.6774 ],
    "The Driftwood" => [ 41.8796, -87.6481 ],
    "The Blowfish Room" => [ 41.9318, -87.6437 ]
  }

  DRINKS = {
    "Mai Tai" => "Aged rum, lime, orange curaçao and orgeat.",
    "Zombie" => "Several rums, lime, grapefruit and cinnamon. Famously strong.",
    "Jungle Bird" => "Dark rum, Campari, pineapple and lime.",
    "Painkiller" => "Rum, pineapple, orange and cream of coconut, with nutmeg on top.",
    "Navy Grog" => "Three rums with grapefruit, lime and honey.",
    "Saturn" => "A gin tiki drink with passion fruit, falernum and orgeat.",
    "Hurricane" => "Rum and passion fruit, from New Orleans.",
    "Daiquiri" => "Rum, lime and sugar."
  }

  # A made-up book, so the demo shows recipes from books without copying one.
  BOOK = "The Demo Bar Book"

  # Classic specs in our own words, a made-up bartender and book, and a riff.
  # None are published, so the demo never reaches the public cocktail pages.
  RECIPES = [
    { drink: "Mai Tai", title: "Mai Tai", source: "ours",
      ingredients: [ "2 oz aged rum", "3/4 oz lime juice", "1/2 oz orange curaçao", "1/4 oz orgeat", "1/4 oz simple syrup", "Garnish: mint sprig", "Garnish: spent lime shell" ],
      instructions: [ "Shake everything with crushed ice.", "Pour it all, ice included, into a double old fashioned glass.", "Garnish with the mint and lime shell." ] },
    { drink: "Mai Tai", title: "Homemade Orgeat Mai Tai", source: "ours", based_on: "Mai Tai",
      ingredients: [ "2 oz aged rum", "3/4 oz lime juice", "1/2 oz orange curaçao", "1/2 oz orgeat, homemade", "Garnish: mint sprig" ],
      instructions: [ "Shake with crushed ice and pour unstrained.", "The homemade orgeat is less sweet, so it replaces the simple syrup." ],
      description: "Our Mai Tai with orgeat made from toasted almonds." },
    { drink: "Daiquiri", title: "Daiquiri", source: "ours",
      ingredients: [ "2 oz light rum", "1 oz lime juice", "3/4 oz simple syrup" ],
      instructions: [ "Shake hard with ice.", "Strain into a chilled coupe." ] },
    { drink: "Painkiller", title: "Painkiller", source: "book", page: 42,
      ingredients: [ "2 oz dark rum", "4 oz pineapple juice", "1 oz orange juice", "1 oz cream of coconut", "Garnish: fresh nutmeg" ],
      instructions: [ "Shake with ice.", "Pour into a tall glass over fresh ice.", "Grate nutmeg over the top." ] },
    { drink: "Jungle Bird", title: "Lava Room Jungle Bird", source: "bartender", credit: "Kai at Lava Room",
      ingredients: [ "1 1/2 oz blackstrap rum", "3/4 oz Campari", "1 1/2 oz pineapple juice", "1/2 oz lime juice", "1/2 oz demerara syrup" ],
      instructions: [ "Shake with ice.", "Strain over a large ice cube in a rocks glass." ] }
  ]

  # Staples the home bar always has, so they don't need bottles.
  ON_HAND = [ "lime juice", "simple syrup", "pineapple juice", "orange juice" ]

  # How many days each homemade syrup keeps.
  KEEPS_FOR_DAYS = { "orgeat" => 14, "demerara syrup" => 30, "cinnamon syrup" => 21 }

  # Made-up brands, homemade syrups (the orgeat needs using soon and the
  # cinnamon syrup is past it) and a finished bottle. There's no Campari or
  # cream of coconut, so "What can we make?" has something to suggest buying.
  BOTTLES = [
    { ingredient: "aged rum", name: "Old Harbor 12 Year" },
    { ingredient: "aged rum", name: "Old Harbor 12 Year", finished_days_ago: 20 },
    { ingredient: "light rum", name: "Palm Coast White" },
    { ingredient: "dark rum", name: "Black Reef" },
    { ingredient: "blackstrap rum", name: "Molasses Point" },
    { ingredient: "orange curaçao", name: "Isla Dry Curaçao" },
    { ingredient: "orgeat", made_days_ago: 11 },
    { ingredient: "demerara syrup", made_days_ago: 4 },
    { ingredient: "cinnamon syrup", made_days_ago: 30 }
  ]

  # A made-up bar and drinks we haven't had yet, with why we want to try them.
  WISHLIST = {
    places: { "The Blowfish Room" => "Sam says the rum list is huge." },
    drinks: { "Three Dots and a Dash" => "Maya's pick for next time.", "Port Light" => nil }
  }

  # Each tasting is [ drink, notes, { person => score } ], plus the title of
  # the recipe it was made with, if any.
  OCCASIONS = [
    { days_ago: 3, place: "The Coconut Lantern", people: %w[ You Maya Theo ], notes: "Birthday drinks for Theo.",
      tastings: [
        [ "Mai Tai", "Big hit with everyone.", { "You" => 4.5, "Maya" => 4, "Theo" => 5 } ],
        [ "Jungle Bird", nil, { "Maya" => 3.5 } ],
        [ "Painkiller", nil, { "Theo" => 4, "You" => 3.5 } ]
      ] },
    { days_ago: 12, place: "Maya's place", people: %w[ You Maya Priya ], notes: "Tried making orgeat from scratch.",
      tastings: [
        [ "Mai Tai", "Homemade orgeat makes a difference.", { "You" => 4, "Maya" => 4.5, "Priya" => 4 }, "Homemade Orgeat Mai Tai" ],
        [ "Daiquiri", nil, { "Priya" => 4.5 }, "Daiquiri" ]
      ] },
    { days_ago: 26, place: "Lava Room", people: %w[ You Sam ], notes: nil,
      tastings: [
        [ "Zombie", "Limit of two per person, and they mean it.", { "You" => 4, "Sam" => 4.5 } ],
        [ "Navy Grog", nil, { "Sam" => 3 } ]
      ] },
    { days_ago: 40, place: "The Driftwood", people: %w[ You Maya Theo Priya Sam ], notes: "The whole crew came out.",
      tastings: [
        [ "Hurricane", "Too sweet for most of us.", { "Theo" => 3, "Priya" => 3.5 } ],
        [ "Saturn", nil, { "You" => 5, "Maya" => 4.5 } ],
        [ "Painkiller", nil, { "Sam" => 4 } ]
      ] },
    { days_ago: 55, place: "The Coconut Lantern", people: %w[ You Priya ], notes: nil,
      tastings: [
        [ "Saturn", nil, { "Priya" => 4 } ],
        [ "Zombie", nil, {} ]
      ] },
    { days_ago: 70, place: "Maya's place", people: %w[ You Maya ], notes: "Rainy night in.",
      tastings: [
        [ "Painkiller", "Fresh nutmeg is worth it.", { "Maya" => 4.5 }, "Painkiller" ]
      ] },
    { days_ago: 88, place: "Lava Room", people: %w[ You Theo Sam ], notes: nil,
      tastings: [
        [ "Jungle Bird", nil, { "Theo" => 4, "Sam" => 3.5 }, "Lava Room Jungle Bird" ],
        [ "Mai Tai", "Not as good as The Coconut Lantern's.", { "Theo" => 3 } ]
      ] }
  ]

  def self.reset!
    new.reset!
  end

  def self.user
    User.find_by(email_address: EMAIL_ADDRESS)
  end

  def reset!
    ActiveRecord::Base.transaction do
      clear
      build
      user.sessions.where(created_at: ...1.day.ago).delete_all
    end
    logbook
  end

  private
    def user
      @user ||= self.class.user || Logbook.create!(name: NAME).users.create!(
        name: USER_NAME, email_address: EMAIL_ADDRESS, password: SecureRandom.base58(24))
    end

    def logbook
      user.logbook
    end

    def clear
      logbook.occasions.destroy_all
      logbook.people.destroy_all
      logbook.places.destroy_all
      Recipe.where(drink: logbook.drinks).destroy_all
      Bottle.where(ingredient: logbook.ingredients).destroy_all
      logbook.ingredients.destroy_all
      logbook.drinks.destroy_all
      logbook.books.destroy_all
      logbook.users.where.not(id: user.id).destroy_all
    end

    def build
      people = PEOPLE.index_with { |name| logbook.people.create!(name: name, user: (user if name == "You")) }
      places = PLACES.to_h { |name, kind| [ name, logbook.places.create!(name: name, kind: kind, **location(name)) ] }
      drinks = DRINKS.to_h { |name, description| [ name, logbook.drinks.create!(name: name, description: description) ] }
      recipes = build_recipes(drinks)
      build_home_bar

      OCCASIONS.each do |details|
        occasion = logbook.occasions.create!(place: places.fetch(details[:place]), occurred_on: Date.current - details[:days_ago],
          notes: details[:notes], people: details[:people].map { |name| people.fetch(name) })

        details[:tastings].each do |drink, notes, scores, recipe|
          tasting = occasion.tastings.create!(drink: drinks.fetch(drink), notes: notes, recipe: (recipes.fetch(recipe) if recipe))
          scores.each { |name, score| tasting.ratings.create!(person: people.fetch(name), score: score) }
        end
      end

      build_wishlist
    end

    # Recipes in order, so a riff's original is built before it.
    def build_recipes(drinks)
      book = logbook.books.create!(title: BOOK)
      RECIPES.each_with_object({}) do |details, recipes|
        recipes[details[:title]] = drinks.fetch(details[:drink]).recipes.create!(
          title: details[:title], source: details[:source], credit: details[:credit],
          book: (book if details[:source] == "book"), page: details[:page],
          based_on: (recipes.fetch(details[:based_on]) if details[:based_on]),
          recipe_ingredients_attributes: details[:ingredients].map { |line| RecipeIngredient.parse(line) },
          instruction_section: html_list(:ol, details[:instructions]),
          description: details[:description])
      end
    end

    # After the occasions, since logging a drink or visiting a bar takes it off.
    def build_wishlist
      WISHLIST[:places].each { |name, note| logbook.places.create!(name: name, want_to_try: true, wishlist_note: note, **location(name)) }
      WISHLIST[:drinks].each do |name, note|
        logbook.drinks.find_or_initialize_by_name(name).update!(want_to_try: true, wishlist_note: note)
      end
    end

    # After the recipes, so bottles and staples use the ingredients they created.
    def build_home_bar
      ON_HAND.each { |name| ingredient(name).update!(on_hand: true) }
      KEEPS_FOR_DAYS.each { |name, days| ingredient(name).update!(keeps_for_days: days) }

      BOTTLES.each do |details|
        ingredient(details[:ingredient]).bottles.create!(name: details[:name],
          made_on: (Date.current - details[:made_days_ago] if details[:made_days_ago]),
          finished_on: (Date.current - details[:finished_days_ago] if details[:finished_days_ago]))
      end
    end

    def ingredient(name)
      logbook.ingredients.find_or_initialize_by_name(name).tap do |ingredient|
        ingredient.update!(kind: Ingredient.guess_kind(name)) if ingredient.new_record?
      end
    end

    def location(name)
      latitude, longitude = LOCATIONS[name]
      { latitude:, longitude: }
    end

    # Rich text for a list, e.g. html_list(:ol, [ "Shake" ]) is "<ol><li>Shake</li></ol>".
    def html_list(tag, items)
      helpers = ActionController::Base.helpers
      helpers.content_tag(tag, helpers.safe_join(items.map { |item| helpers.content_tag(:li, item) }))
    end
end
