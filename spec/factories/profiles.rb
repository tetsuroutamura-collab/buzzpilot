FactoryBot.define do
  factory :profile do
    user
    genre { :study }
    target { "資格を取りたい20〜30代の会社員" }
    tone { :polite }
  end
end
