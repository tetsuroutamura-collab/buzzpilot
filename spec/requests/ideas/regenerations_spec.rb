require "rails_helper"

RSpec.describe "Ideas::Regenerations", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  it "完了したテーマを作り直せる" do
    idea = create(:idea, user: user, status: :completed)
    post idea_regeneration_path(idea)
    expect(idea.reload).to be_pending
    expect(GenerateDraftsJob).to have_been_enqueued.with(idea)
  end

  it "生成中は作り直せない" do
    idea = create(:idea, user: user, status: :generating)
    post idea_regeneration_path(idea)
    expect(GenerateDraftsJob).not_to have_been_enqueued
  end

  it "他人のテーマは作り直せない" do
    other_idea = create(:idea, status: :completed)
    post idea_regeneration_path(other_idea)
    expect(response).to have_http_status(:not_found)
  end

  it "投稿結果を記録済みなら作り直せない" do
    idea = create(:idea, user: user, status: :completed)
    create(:post_result, draft: create(:draft, idea: idea))
    post idea_regeneration_path(idea)
    expect(GenerateDraftsJob).not_to have_been_enqueued
  end

  it "生成中のまま止まったテーマを作り直せる" do
    idea = create(:idea, user: user, status: :generating)
    idea.update_column(:updated_at, 10.minutes.ago)
    post idea_regeneration_path(idea)
    expect(idea.reload).to be_pending
    expect(GenerateDraftsJob).to have_been_enqueued.with(idea)
  end
end
