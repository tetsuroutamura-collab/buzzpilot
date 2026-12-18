require "rails_helper"

RSpec.describe "ログイン・ログアウト", type: :request do
  let(:user) { create(:user) }

  it "正しいメールアドレスとパスワードでログインできる" do
    post user_session_path, params: { user: { email: user.email, password: "password123" } }
    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response.body).to include("ログアウト")
  end

  it "パスワードが違うとログインできない" do
    post user_session_path, params: { user: { email: user.email, password: "wrong" } }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "ログアウトできる" do
    sign_in user
    delete destroy_user_session_path
    expect(response).to redirect_to(root_path)
  end
end
