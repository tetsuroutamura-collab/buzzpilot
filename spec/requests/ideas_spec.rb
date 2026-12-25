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
      expect(response.body).to include("個人情報や秘密にしたい情報は入力しないでください")
    end

    it "テーマを保存できる" do
      expect { post ideas_path, params: valid_params }.to change(user.ideas, :count).by(1)
      expect(user.ideas.last.platforms).to eq %w[x instagram]
    end

    it "保存すると生成ジョブを登録し、結果画面へ移動する" do
      post ideas_path, params: valid_params
      idea = user.ideas.last
      expect(GenerateDraftsJob).to have_been_enqueued.with(idea)
      expect(response).to redirect_to(idea_path(idea))
    end

    it "一覧に自分のテーマだけが表示される" do
      create(:idea, user: user, title: "自分のテーマ")
      create(:idea, title: "他人のテーマ")
      get ideas_path
      expect(response.body).to include("自分のテーマ")
      expect(response.body).not_to include("他人のテーマ")
    end

    it "生成中は読み込み中の表示になる" do
      idea = create(:idea, user: user, status: :generating)
      get idea_path(idea)
      expect(response.body).to include("AIが投稿案を作っています")
    end

    it "完了していれば投稿案が表示される" do
      idea = create(:idea, user: user, status: :completed)
      create(:draft, idea: idea, platform: :x, body: "Xの本文です")
      get idea_path(idea)
      expect(response.body).to include("Xの本文です")
    end

    it "他人のテーマは見られない" do
      other_idea = create(:idea)
      get idea_path(other_idea)
      expect(response).to have_http_status(:not_found)
    end

    it "テーマが空だと保存できない" do
      post ideas_path, params: { idea: { title: "", platforms: [ "x" ] } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "テーマを削除すると投稿案もまとめて消える" do
      idea = create(:idea, user: user, status: :completed)
      create(:draft, idea: idea)
      expect { delete idea_path(idea) }.to change(Draft, :count).by(-1)
      expect(response).to redirect_to(ideas_path)
    end

    it "他人のテーマは削除できない" do
      other_idea = create(:idea)
      delete idea_path(other_idea)
      expect(response).to have_http_status(:not_found)
    end
  end
end
