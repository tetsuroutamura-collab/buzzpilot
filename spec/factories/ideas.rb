FactoryBot.define do
  factory :idea do
    user
    title { "宅建に3ヶ月で合格した勉強法" }
    memo { "過去問を3周した話" }
    platforms { %w[x instagram tiktok] }
  end
end
