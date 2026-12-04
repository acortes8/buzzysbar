class Occasion < ApplicationRecord
  belongs_to :logbook
  belongs_to :place
  has_many :attendances, dependent: :destroy
  # dependent: :destroy makes unchecking someone destroy their attendance with
  # callbacks (deleting their ratings) instead of a bare SQL delete.
  has_many :people, through: :attendances, dependent: :destroy
  has_many :tastings, dependent: :destroy
  has_many :photos, dependent: :destroy

  attribute :occurred_on, default: -> { Date.current }

  validates :occurred_on, presence: true
  validates :place, same_logbook: true

  # Once we've been to a place, it's off the wishlist.
  after_create { place.update!(want_to_try: false) if place.want_to_try? }

  # The form picks the place by name; OccasionsController finds or creates it.
  def place_name
    place&.name
  end

  def title
    "#{place.name}, #{occurred_on.to_fs(:long_ordinal)}"
  end
end
