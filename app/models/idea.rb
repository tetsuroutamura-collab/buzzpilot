class Idea < ApplicationRecord
  # 対応しているSNS。drafts.platform のenumと同じ並びにする予定
  PLATFORMS = %w[x instagram tiktok].freeze

  belongs_to :user
  has_many :drafts, dependent: :destroy

  # 生成の進み具合
  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }

  scope :recent, -> { order(created_at: :desc) }

  validates :title, presence: true, length: { maximum: 100 }
  validates :memo, length: { maximum: 1000 }
  validate :platforms_must_be_valid

  # フォームのチェックボックスから来る空文字（hidden field）を取り除いて保存する
  def platforms=(values)
    super(Array(values).compact_blank.uniq)
  end

  def self.platform_label(platform)
    I18n.t("enums.idea.platform.#{platform}")
  end

  # 投稿結果を記録した投稿案は、作り直すと記録が消えてしまうので作り直せない
  def regeneratable?
    !in_progress? && !PostResult.joins(:draft).exists?(drafts: { idea_id: id })
  end

  # 生成が終わるまで画面を自動で更新したいとき true
  def in_progress?
    pending? || generating?
  end

  private

  def platforms_must_be_valid
    if platforms.empty?
      errors.add(:platforms, "を1つ以上選んでください")
    elsif (platforms - PLATFORMS).any?
      errors.add(:platforms, "に選べないSNSが含まれています")
    end
  end
end
