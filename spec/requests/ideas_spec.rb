require "rails_helper"

RSpec.describe "Ideas", type: :request do
  let(:user) { create(:user) }
  let(:valid_params) do
    { idea: { title: "副業で月5万円を稼ぐまで", memo: "", platforms: [ "", "x", "instagram" ] } }
  end

  context "ログインしていない場合" do
    it "入力画面を開くとログイン画面へ移動する" do
      get new_idea_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "保存できない" do
      expect { post ideas_path, params: valid_params }.not_to change(Idea, :count)
    end
  end

  context "ログインしている場合" do
    before { sign_in user }

    it "入力画面と注意書きが表示される" do
      get new_idea_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("AIの学習には使われません")
    end

    it "テーマを保存できる" do
      expect { post ideas_path, params: valid_params }.to change(user.ideas, :count).by(1)
      expect(user.ideas.last.platforms).to eq %w[x instagram]
    end

    it "テーマが空だと保存できない" do
      post ideas_path, params: { idea: { title: "", platforms: [ "x" ] } }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
