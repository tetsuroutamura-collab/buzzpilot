require "rails_helper"

RSpec.describe "PostResults", type: :request do
  let(:user) { create(:user) }
  let(:draft) { create(:draft, idea: create(:idea, user: user, status: :completed)) }
  let(:valid_params) do
    { post_result: { posted_on: "2026-12-20", views: "3000", likes: "150", comments_count: "12", memo: "" } }
  end

  before { sign_in user }

  it "記録画面が表示される" do
    get new_draft_post_result_path(draft)
    expect(response).to have_http_status(:ok)
  end

  it "投稿結果を記録できる" do
    expect { post draft_post_results_path(draft), params: valid_params }.to change(draft.post_results, :count).by(1)
    expect(response).to redirect_to(idea_path(draft.idea))
  end

  it "記録した投稿結果が詳細画面に表示される" do
    create(:post_result, draft: draft, views: 4321)
    get idea_path(draft.idea)
    expect(response.body).to include("4,321")
  end

  it "投稿結果を削除できる" do
    result = create(:post_result, draft: draft)
    expect { delete post_result_path(result) }.to change(PostResult, :count).by(-1)
  end

  it "他人の投稿案には記録できない" do
    other_draft = create(:draft)
    post draft_post_results_path(other_draft), params: valid_params
    expect(response).to have_http_status(:not_found)
  end
end
