class Draft < ApplicationRecord
  belongs_to :idea
  has_many :post_results, dependent: :destroy

  # Idea::PLATFORMS と同じ並び
  enum :platform, { x: 0, instagram: 1, tiktok: 2 }, validate: true

  validates :body, presence: true
  validates :hook, :caption, length: { maximum: 2000 }
  validates :body, length: { maximum: 5000 }
  validates :hashtags, length: { maximum: 255 }
  validates :platform, uniqueness: { scope: :idea_id }

  # 画面の並び順（X → Instagram → TikTok）
  scope :ordered, -> { order(:platform) }

  def platform_label
    Idea.platform_label(platform)
  end

  # コピーボタンで、そのまま貼り付けられる形にまとめる
  def to_copy_text
    [ hook, body, caption, hashtags ].compact_blank.join("\n\n")
  end
end
