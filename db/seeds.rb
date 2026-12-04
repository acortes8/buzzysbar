# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Sample recipes in the family logbook. Safe to run again: each recipe is found
# by its drink and title, then updated.
family = Logbook.find_or_create_by!(name: "Family")

def seed_recipe(logbook, drink_name:, image:, ingredients:, **attributes)
  drink = logbook.drinks.find_or_initialize_by_name(drink_name).tap(&:save!)
  recipe = drink.recipes.find_or_initialize_by(title: attributes[:title])
  recipe.assign_attributes(attributes)
  # Lines like "2 ounces dark rum", added only once.
  if recipe.recipe_ingredients.none?
    recipe.recipe_ingredients_attributes = ingredients.map { |line| RecipeIngredient.parse(line) }
  end
  unless recipe.featured_image.attached?
    recipe.featured_image.attach(io: File.open("app/assets/images/#{image}"), filename: image, content_type: "image/png")
  end
  recipe.save!
end

seed_recipe(family, drink_name: "Saturn", image: "saturn.png",
 title: 'Saturn',
 ingredients: [
   "1 1/4 ounces gin",
   "1/2 ounce lemon juice, freshly squeezed",
   "1/2 ounce passion fruit syrup*",
   "1/4 ounce falernum",
   "1/4 ounce orgeat",
   "Garnish: edible flower",
   "Garnish: orange twist"
 ],
 instruction_section:
  '<ol>
    <li>Add the gin, lemon juice, passion fruit syrup, falernum and orgeat to a
    blender with crushed ice, and blend until smooth.</li>
    <li>Pour unstrained into a Tiki mug or highball glass.</li>
    <li>Garnish with an edible flower and an orange twist.</li>
  </ol>
  <p>*Passion fruit syrup: Mix 6 parts simple syrup to 1 part passion fruit
  puree.</p>',
 description:
  'One of the most famous gin-based Tiki cocktails. Though it uses the
  juniper-based spirit, it also includes many of the hallmarks of Tiki
  bartending: fresh juices, multiple syrups and a complicated, interesting
  history.'
)

seed_recipe(family, drink_name: "Hurricane", image: "hurricane.png",
 title: 'Hurricane',
 ingredients: [
   "2 ounces light rum",
   "2 ounces dark rum",
   "1 ounce lime juice, freshly squeezed",
   "1 ounce orange juice, freshly squeezed",
   "1/2 ounce passion fruit puree",
   "1/2 ounce simple syrup",
   "1 teaspoon grenadine",
   "Garnish: orange half-wheel",
   "Garnish: preserved cherry"
 ],
 instruction_section:
  '<ol>
    <li>Add the light and dark rums, lime and orange juices, passion fruit
    puree, simple syrup and grenadine into a shaker with ice and shake well
    until well-chilled.</li>
    <li>Strain into a large Hurricane glass over fresh ice.</li>
    <li>Garnish with an orange half-wheel and a preserved cherry.</li>
  </ol>',
 description:
  "The Hurricane is not a cocktail of subtlety. Its double serving of rum and
  suite of fruit juices and sweeteners have been packing a punch since the early
  1940s, when it was invented at Pat O'Brein's in New Orleans."
)

seed_recipe(family, drink_name: "Hurricane", image: "smugglers_cove_hurricane.png",
  source: "book", book: family.books.find_or_initialize_by_title("Smuggler's Cove").tap(&:save!),
  title: "Smuggler's Cove Hurricane",
  ingredients: [
    "4 ounces black blended or black pot-still rum",
    "2 ounces lemon juice, freshly squeezed",
    "2 ounces passion fruit syrup",
    "Garnish: lemon wheel",
    "Garnish: cocktail umbrella"
  ],
  instruction_section:
    '<ol>
      <li>Add all the ingredients into a shaker with 12 oz of crushed ice and
      4-6 small pieces of cubed ice, and shake until well-chilled.</li>
      <li>Pour into a Hurricane glass over crushed ice.</li>
      <li>Garnish with a lemon wheel and cocktail umbrella.</li>
    </ol>',
  description:
    "Black rum was touted after Prohibition as a great base for punch. It works
    especially well in the class Hurriance, where its richness is offset by
    tangy lemon and passion fruit. This version is from framed San Francisco
    Tiki bar Smuggler's Cove."
)

# The demo logbook that portfolio visitors sign in to. Safe to run again: it
# only ever replaces the demo's own records.
DemoLogbook.reset!
