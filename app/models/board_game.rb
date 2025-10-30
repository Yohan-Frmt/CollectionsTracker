class BoardGame < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :status, presence: true, inclusion: {
    in: ["Plan to Play", "Playing", "Completed", "On Hold", "Dropped"]
  }
  validates :rating, numericality: {
    greater_than_or_equal_to: 1,
    less_than_or_equal_to: 5,
    allow_blank: true
  }
end
