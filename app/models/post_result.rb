class PostResult < ApplicationRecord
  belongs_to :draft

  validates :posted_on, presence: true
  validates :views, :likes, :comments_count,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :memo, length: { maximum: 500 }

  scope :recent, -> { order(posted_on: :desc, created_at: :desc) }
end
