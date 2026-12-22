require "rails_helper"

# テスト環境では Bullet.raise = true なので、N+1が起きるとこのテストは失敗する
RSpec.describe "N+1問題が起きないこと", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  it "投稿案一覧（テーマが複数）" do
    create_list(:idea, 3, user: user, status: :completed)
    get ideas_path
    expect(response).to have_http_status(:ok)
  end

  it "詳細画面（投稿案が複数で、それぞれに投稿結果がある）" do
    idea = create(:idea, user: user, status: :completed)
    %i[x instagram tiktok].each do |platform|
      draft = create(:draft, idea: idea, platform: platform)
      create_list(:post_result, 2, draft: draft)
    end
    get idea_path(idea)
    expect(response).to have_http_status(:ok)
  end
end
