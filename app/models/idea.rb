class Idea < ApplicationRecord
  # 対応しているSNS。drafts.platform のenumと同じ並びにする予定
  PLATFORMS = %w[x instagram tiktok].freeze

  belongs_to :user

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

  private

  def platforms_must_be_valid
    if platforms.empty?
      errors.add(:platforms, "を1つ以上選んでください")
    elsif (platforms - PLATFORMS).any?
      errors.add(:platforms, "に選べないSNSが含まれています")
    end
  end
end
