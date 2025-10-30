class Manga < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :status, presence: true, inclusion: {
    in: ["Plan to Read", "Reading", "Completed", "On Hold", "Dropped", "Wishlist"]
  }
  validates :rating, numericality: {
    greater_than_or_equal_to: 1,
    less_than_or_equal_to: 5,
    allow_blank: true
  }
  validates :price_paid, numericality: {greater_than_or_equal_to: 0, allow_blank: true}
  validates :volumes_owned, numericality: {greater_than_or_equal_to: 0, allow_blank: true}
  validates :total_volumes, numericality: {greater_than: 0, allow_blank: true}
  validates :current_chapter, numericality: {greater_than_or_equal_to: 0, allow_blank: true}
  validates :publication_year, numericality: {
    greater_than_or_equal_to: 1900,
    less_than_or_equal_to: -> { Time.current.year + 1 },
    allow_blank: true
  }
  validate :volumes_owned_not_greater_than_total
  attribute :mal_id, :string

  enum :condition, {
    as_new: 0,
    fine: 1,
    very_good: 2,
    good: 3,
    fair: 4,
    poor: 5
  }

  enum :format, {
    tankobon: 0,
    bunkoban: 1,
    kanzenban: 2,
    aizoban: 3,
    digital: 4,
    omnibus: 5
  }

  enum :genre, {
    shonen: 0,
    shojo: 1,
    seinen: 2,
    josei: 3,
    kodomomuke: 4,
    action: 5,
    adventure: 6,
    romance: 7,
    comedy: 8,
    drama: 9,
    fantasy: 10,
    horror: 11,
    mystery: 12,
    sci_fi: 13,
    slice_of_life: 14,
    sports: 15,
    supernatural: 16,
    psychological: 17,
    mecha: 18,
    isekai: 19
  }

  scope :by_author, ->(author) { where("author ILIKE ?", "%#{author}%") }
  scope :by_genre, ->(genre) { where(genre: genre) }
  scope :by_publisher, ->(publisher) { where("publisher ILIKE ?", "%#{publisher}%") }
  scope :by_status, ->(status) { where(status: status) }
  scope :by_year, ->(year) { where(publication_year: year) }
  scope :reading, -> { where(status: "Reading") }
  scope :completed, -> { where(status: "Completed") }
  scope :plan_to_read, -> { where(status: "Plan to Read") }
  scope :wishlist, -> { where(status: "Wishlist") }
  scope :highly_rated, -> { where("rating >= ?", 4) }
  scope :ongoing, -> { where(ongoing: true) }
  scope :finished_series, -> { where(ongoing: false) }
  scope :complete_collection, -> { where("volumes_owned = total_volumes AND total_volumes > 0") }
  scope :recent, -> { order(created_at: :desc) }

  def self.total_value
    where.not(status: "Wishlist").sum(:price_paid)
  end

  def self.average_rating
    where.not(rating: nil).average(:rating)
  end

  def self.total_volumes
    sum(:volumes_owned)
  end

  def collection_progress_percentage
    return 0 if total_volumes.to_i.zero?
    ((volumes_owned.to_f / total_volumes.to_f) * 100).round(2)
  end

  def collection_complete?
    volumes_owned.present? && total_volumes.present? && volumes_owned >= total_volumes
  end

  def average_cost_per_volume
    return 0 if volumes_owned.to_i.zero? || price_paid.to_f.zero?
    (price_paid.to_f / volumes_owned.to_f).round(2)
  end

  private

  def volumes_owned_not_greater_than_total
    if volumes_owned.present? && total_volumes.present? && volumes_owned > total_volumes
      errors.add(:volumes_owned, "cannot be greater than total volumes")
    end
  end
end
