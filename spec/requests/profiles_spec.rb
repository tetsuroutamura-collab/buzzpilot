require "rails_helper"

RSpec.describe "Profiles", type: :request do
  let(:user) { create(:user) }
  let(:valid_params) { { profile: { genre: "career", target: "転職を考える会社員", tone: "casual" } } }

  context "ログインしていない場合" do
    it "登録画面を開くとログイン画面へ移動する" do
      get new_profile_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "ログインしていてプロフィール未登録の場合" do
    before { sign_in user }

    it "登録画面が表示される" do
      get new_profile_path
      expect(response).to have_http_status(:ok)
    end

    it "登録できる" do
      expect { post profile_path, params: valid_params }.to change(Profile, :count).by(1)
      expect(user.reload.profile.genre).to eq "career"
    end

    it "ターゲットが空だと登録できない" do
      post profile_path, params: { profile: { genre: "study", target: "", tone: "polite" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "編集画面を開くと登録画面へ移動する" do
      get edit_profile_path
      expect(response).to redirect_to(new_profile_path)
    end
  end

  context "ログインしていてプロフィール登録済みの場合" do
    before do
      create(:profile, user: user)
      sign_in user
    end

    it "登録画面を開くと編集画面へ移動する（1人1件）" do
      get new_profile_path
      expect(response).to redirect_to(edit_profile_path)
    end

    it "2件目は作られない" do
      expect { post profile_path, params: valid_params }.not_to change(Profile, :count)
    end

    it "更新できる" do
      patch profile_path, params: valid_params
      expect(user.reload.profile.target).to eq "転職を考える会社員"
    end
  end
end
