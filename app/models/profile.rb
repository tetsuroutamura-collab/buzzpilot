class Profile < ApplicationRecord
  belongs_to :user

  # 数値でDBに保存し、コード上は名前で扱う
  enum :genre, {
    study: 0,       # 資格・勉強
    money: 1,       # お金・投資
    career: 2,      # 仕事術・キャリア
    beauty: 3,      # 美容・健康
    lifestyle: 4,   # 料理・暮らし
    entertainment: 5, # エンタメ
    other: 6        # その他
  }, validate: true

  enum :tone, {
    polite: 0, # 丁寧
    casual: 1  # フランク
  }, validate: true

  validates :target, presence: true, length: { maximum: 100 }
  validates :user_id, uniqueness: true

  # 画面に出す日本語名（config/locales/ja.yml の enums.profile）
  def self.enum_label(attribute, key)
    I18n.t("enums.profile.#{attribute}.#{key}")
  end

  # セレクトボックス用の [日本語名, 値] の配列
  def self.genre_options
    genres.keys.map { |key| [ enum_label(:genre, key), key ] }
  end

  def self.tone_options
    tones.keys.map { |key| [ enum_label(:tone, key), key ] }
  end

  def genre_label
    self.class.enum_label(:genre, genre)
  end

  def tone_label
    self.class.enum_label(:tone, tone)
  end
end
