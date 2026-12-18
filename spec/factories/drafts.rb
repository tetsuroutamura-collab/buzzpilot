FactoryBot.define do
  factory :draft do
    idea
    platform { :x }
    hook { "3ヶ月で宅建に受かった方法、全部話します" }
    body { "過去問を3周しただけです。" }
    caption { "" }
    hashtags { "#宅建 #資格勉強" }
  end
end
