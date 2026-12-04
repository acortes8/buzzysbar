# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_05_070000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "attendances", force: :cascade do |t|
    t.bigint "occasion_id", null: false
    t.bigint "person_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["occasion_id", "person_id"], name: "index_attendances_on_occasion_id_and_person_id", unique: true
    t.index ["occasion_id"], name: "index_attendances_on_occasion_id"
    t.index ["person_id"], name: "index_attendances_on_person_id"
  end

  create_table "books", force: :cascade do |t|
    t.bigint "logbook_id", null: false
    t.string "title", null: false
    t.string "author"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "logbook_id, lower((title)::text)", name: "index_books_on_logbook_id_and_lower_title", unique: true
  end

  create_table "bottles", force: :cascade do |t|
    t.bigint "ingredient_id", null: false
    t.string "name"
    t.date "finished_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "made_on"
    t.index ["ingredient_id"], name: "index_bottles_on_ingredient_id"
  end

  create_table "drinks", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "logbook_id", null: false
    t.boolean "published", default: false, null: false
    t.boolean "want_to_try", default: false, null: false
    t.string "wishlist_note"
    t.index "logbook_id, lower((name)::text)", name: "index_drinks_on_logbook_id_and_lower_name", unique: true
  end

  create_table "ingredients", force: :cascade do |t|
    t.bigint "logbook_id", null: false
    t.string "name", null: false
    t.string "kind", default: "other", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "keeps_for_days"
    t.boolean "on_hand", default: false, null: false
    t.index "logbook_id, lower((name)::text)", name: "index_ingredients_on_logbook_id_and_lower_name", unique: true
  end

  create_table "logbooks", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "occasions", force: :cascade do |t|
    t.bigint "place_id", null: false
    t.date "occurred_on", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "logbook_id", null: false
    t.index ["logbook_id"], name: "index_occasions_on_logbook_id"
    t.index ["place_id"], name: "index_occasions_on_place_id"
  end

  create_table "people", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "logbook_id", null: false
    t.index ["logbook_id"], name: "index_people_on_logbook_id"
    t.index ["user_id"], name: "index_people_on_user_id", unique: true
  end

  create_table "photos", force: :cascade do |t|
    t.bigint "occasion_id", null: false
    t.boolean "published", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["occasion_id"], name: "index_photos_on_occasion_id"
  end

  create_table "places", force: :cascade do |t|
    t.string "name", null: false
    t.string "kind", default: "bar", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "logbook_id", null: false
    t.boolean "published", default: false, null: false
    t.text "review"
    t.boolean "want_to_try", default: false, null: false
    t.string "wishlist_note"
    t.decimal "latitude", precision: 9, scale: 6
    t.decimal "longitude", precision: 9, scale: 6
    t.index ["logbook_id"], name: "index_places_on_logbook_id"
  end

  create_table "ratings", force: :cascade do |t|
    t.bigint "tasting_id", null: false
    t.bigint "person_id", null: false
    t.decimal "score", precision: 2, scale: 1, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["person_id"], name: "index_ratings_on_person_id"
    t.index ["tasting_id", "person_id"], name: "index_ratings_on_tasting_id_and_person_id", unique: true
    t.index ["tasting_id"], name: "index_ratings_on_tasting_id"
  end

  create_table "recipe_ingredients", force: :cascade do |t|
    t.bigint "recipe_id", null: false
    t.bigint "ingredient_id", null: false
    t.integer "position", default: 0, null: false
    t.decimal "amount", precision: 6, scale: 3
    t.string "unit"
    t.string "note"
    t.boolean "garnish", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ingredient_id"], name: "index_recipe_ingredients_on_ingredient_id"
    t.index ["recipe_id"], name: "index_recipe_ingredients_on_recipe_id"
  end

  create_table "recipes", force: :cascade do |t|
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "drink_id", null: false
    t.string "source"
    t.bigint "book_id"
    t.integer "page"
    t.string "credit"
    t.boolean "published", default: false, null: false
    t.bigint "based_on_id"
    t.index ["based_on_id"], name: "index_recipes_on_based_on_id"
    t.index ["book_id"], name: "index_recipes_on_book_id"
    t.index ["drink_id"], name: "index_recipes_on_drink_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "tastings", force: :cascade do |t|
    t.bigint "occasion_id", null: false
    t.bigint "drink_id", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "photo_published", default: false, null: false
    t.bigint "recipe_id"
    t.index ["drink_id"], name: "index_tastings_on_drink_id"
    t.index ["occasion_id"], name: "index_tastings_on_occasion_id"
    t.index ["recipe_id"], name: "index_tastings_on_recipe_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "logbook_id", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["logbook_id"], name: "index_users_on_logbook_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "attendances", "occasions"
  add_foreign_key "attendances", "people"
  add_foreign_key "books", "logbooks"
  add_foreign_key "bottles", "ingredients"
  add_foreign_key "drinks", "logbooks"
  add_foreign_key "ingredients", "logbooks"
  add_foreign_key "occasions", "logbooks"
  add_foreign_key "occasions", "places"
  add_foreign_key "people", "logbooks"
  add_foreign_key "people", "users"
  add_foreign_key "photos", "occasions"
  add_foreign_key "places", "logbooks"
  add_foreign_key "ratings", "people"
  add_foreign_key "ratings", "tastings"
  add_foreign_key "recipe_ingredients", "ingredients"
  add_foreign_key "recipe_ingredients", "recipes"
  add_foreign_key "recipes", "books"
  add_foreign_key "recipes", "drinks"
  add_foreign_key "recipes", "recipes", column: "based_on_id"
  add_foreign_key "sessions", "users"
  add_foreign_key "tastings", "drinks"
  add_foreign_key "tastings", "occasions"
  add_foreign_key "tastings", "recipes"
  add_foreign_key "users", "logbooks"
end
