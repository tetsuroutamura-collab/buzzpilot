FactoryBot.define do
  factory :post_result do
    draft
    posted_on { Date.current }
    views { 1200 }
    likes { 80 }
    comments_count { 5 }
    memo { "冒頭のフックが効いた" }
  end
end
