require "rails_helper"

RSpec.describe "Drafts", type: :request do
  let(:user) { create(:user) }
  let(:draft) { create(:draft, idea: create(:idea, user: user, status: :completed)) }

  before { sign_in user }

  it "編集画面が表示される" do
    get edit_draft_path(draft)
    expect(response).to have_http_status(:ok)
  end

  it "投稿案を更新できる" do
    patch draft_path(draft), params: { draft: { body: "書き直した本文" } }
    expect(draft.reload.body).to eq "書き直した本文"
    expect(response).to redirect_to(idea_path(draft.idea))
  end

  it "本文を空にはできない" do
    patch draft_path(draft), params: { draft: { body: "" } }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "他人の投稿案は編集できない" do
    other_draft = create(:draft)
    get edit_draft_path(other_draft)
    expect(response).to have_http_status(:not_found)
  end
end
