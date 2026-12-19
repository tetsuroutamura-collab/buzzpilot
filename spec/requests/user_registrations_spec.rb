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

  it "名前が空のとき、日本語の項目名でエラーを表示する" do
    valid_params[:user][:name] = ""
    post user_registration_path, params: valid_params
    expect(response.body).to include("ユーザー名を入力してください")
    expect(response.body).not_to include("Name")
  end

  it "メールアドレスが空のとき「メールアドレス」と表示する" do
    valid_params[:user][:email] = ""
    post user_registration_path, params: valid_params
    expect(response.body).to include("メールアドレスを入力してください")
    expect(response.body).not_to include("Eメール")
  end

  it "登録済みのメールアドレスでは、存在が分からない文言でエラーを表示する" do
    create(:user, email: "tetsu@example.com")
    post user_registration_path, params: valid_params
    expect(response.body).to include("メールアドレスは使用できません")
    expect(response.body).not_to include("すでに存在します")
  end
end
