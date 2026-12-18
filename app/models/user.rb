class User < ApplicationRecord
  # パスワード再設定（:recoverable）はMVP後に対応するため、今は有効にしない（#12）
  devise :database_authenticatable, :registerable, :rememberable, :validatable

  validates :name, presence: true, length: { maximum: 30 }
end
