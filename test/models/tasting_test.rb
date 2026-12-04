require "test_helper"

class TastingTest < ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile
  include ActiveJob::TestHelper

  setup do
    @tasting = tastings(:mai_tai_at_tiki_night)
  end

  test "requires a drink" do
    tasting = Tasting.new(occasion: occasions(:tiki_night))
    assert_not tasting.valid?
    assert_includes tasting.errors[:drink], "must exist"
  end

  test "the drink must be in the same logbook" do
    tasting = occasions(:tiki_night).tastings.new(drink: drinks(:neighbors_mai_tai))
    assert_not tasting.valid?
    assert_includes tasting.errors[:drink], "must be in the same logbook"
  end

  test "rejects a photo that isn't an image" do
    @tasting.photo.attach(fixture_file_upload("notes.txt", "text/plain"))
    assert_not @tasting.valid?
    assert_includes @tasting.errors[:photo], "must be a JPEG, PNG, GIF, WebP, or HEIC image"
  end

  test "remove_photo removes the photo" do
    @tasting.update!(photo: fixture_file_upload("mai_tai.jpg", "image/jpeg"))
    perform_enqueued_jobs { @tasting.update!(remove_photo: true) }
    assert_not @tasting.reload.photo.attached?
  end

  test "a new photo wins over remove_photo" do
    @tasting.update!(photo: fixture_file_upload("mai_tai.jpg", "image/jpeg"))
    perform_enqueued_jobs { @tasting.update!(photo: fixture_file_upload("drink.heic", "image/heic"), remove_photo: true) }
    assert_equal "drink.heic", @tasting.reload.photo.filename.to_s
  end

  test "average score is the mean of its ratings" do
    @tasting.occasion.people << people(:guest)
    @tasting.ratings.create!(person: people(:guest), score: 3.5)
    assert_equal 4, @tasting.reload.average_score
  end

  test "average score is nil without ratings" do
    assert_nil Tasting.new.average_score
  end

  test "builds a rating for each person at the occasion who hasn't rated" do
    @tasting.occasion.people << people(:guest)
    @tasting.build_missing_ratings
    assert_equal [ people(:guest), people(:one) ], @tasting.ratings.map(&:person).sort_by(&:name)
    assert_equal 1, @tasting.ratings.count(&:new_record?)
  end

  test "ratings without a score or notes are skipped" do
    tasting = occasions(:tiki_night).tastings.build(drink: drinks(:saturn),
      ratings_attributes: [ { person_id: people(:one).id, score: "" } ])
    assert tasting.save
    assert_empty tasting.ratings
  end

  test "can't publish a photo it doesn't have" do
    @tasting.photo_published = true
    assert_not @tasting.valid?
    assert_includes @tasting.errors[:photo_published], "needs a photo"
  end

  test "public_photo is only a published photo" do
    @tasting.update!(photo: fixture_file_upload("mai_tai.jpg", "image/jpeg"))
    assert_nil @tasting.public_photo

    @tasting.update!(photo_published: true)
    assert_equal @tasting.photo, @tasting.public_photo
  end

  test "a new photo is unpublished" do
    @tasting.update!(photo: fixture_file_upload("mai_tai.jpg", "image/jpeg"), photo_published: true)
    @tasting.update!(photo: fixture_file_upload("drink.heic", "image/heic"))
    assert_not @tasting.reload.photo_published?
  end

  test "a new photo can be published in the same save" do
    @tasting.update!(photo: fixture_file_upload("mai_tai.jpg", "image/jpeg"))
    @tasting.update!(photo: fixture_file_upload("drink.heic", "image/heic"), photo_published: true)
    assert @tasting.reload.photo_published?
  end

  test "removing the photo unpublishes it" do
    @tasting.update!(photo: fixture_file_upload("mai_tai.jpg", "image/jpeg"), photo_published: true)
    perform_enqueued_jobs { @tasting.update!(remove_photo: true, photo_published: true) }
    assert_not @tasting.reload.photo_published?
  end

  test "can use a recipe for its drink" do
    tasting = tastings(:mai_tai_at_tiki_night)
    assert_equal recipes(:mai_tai), tasting.recipe
    assert_includes recipes(:mai_tai).tastings, tasting

    tasting.recipe = recipes(:mai_tai_from_book)
    assert tasting.valid?
  end

  test "can't use a recipe for another drink" do
    tasting = tastings(:mai_tai_at_tiki_night)
    tasting.recipe = drinks(:saturn).recipes.create!(title: "Saturn", recipe_ingredients_attributes: [ { ingredient_name: "Gin" } ], instruction_section: "Blend")
    assert tasting.invalid?
    assert_includes tasting.errors[:recipe], "must be a recipe for this drink"
  end

  test "deleting the recipe keeps the tasting" do
    recipes(:mai_tai).destroy!
    assert_nil tastings(:mai_tai_at_tiki_night).reload.recipe
  end
end
