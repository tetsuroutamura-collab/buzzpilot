require "rails_helper"

RSpec.describe "ユーザー登録", type: :request do
  let(:valid_params) do
    { user: { name: "テツ", email: "tetsu@example.com", password: "password123", password_confirmation: "password123" } }
  end

  it "新規登録ページが表示される" do
    get new_user_registration_path
    expect(response).to have_http_status(:ok)
  end

  it "正しい内容なら登録できる" do
    expect { post user_registration_path, params: valid_params }.to change(User, :count).by(1)
    expect(response).to redirect_to(root_path)
  end

  it "名前が空だと登録できない" do
    valid_params[:user][:name] = ""
    expect { post user_registration_path, params: valid_params }.not_to change(User, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end
end
