require "rails_helper"

RSpec.describe "StaticPages", type: :request do
  describe "GET /" do
    it "トップページが表示される" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("1つのネタから")
    end

    it "SNSでシェアされたときのOGPタグが出力される" do
      get root_path
      expect(response.body).to include('property="og:title" content="BuzzPilot｜1つのネタから3つのSNS向け投稿案を"')
      expect(response.body).to include('property="og:image" content="http://www.example.com/ogp.png"')
      expect(response.body).to include('name="twitter:card" content="summary_large_image"')
    end
  end

  describe "利用規約・プライバシーポリシー" do
    it "ログインしていなくても利用規約が表示される" do
      get terms_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("利用規約", "18歳以上")
    end

    it "ログインしていなくてもプライバシーポリシーが表示され、AIに送る情報が書かれている" do
      get privacy_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Google Gemini API", "メールアドレス、パスワードは送信しません", "お問い合わせフォーム")
      expect(response.body).not_to include("確認中")
    end

    it "フッターから2つのページへリンクしている" do
      get root_path
      expect(response.body).to include(%(href="#{terms_path}"), %(href="#{privacy_path}"))
    end

    it "新規登録画面に同意の文言がある" do
      get new_user_registration_path
      expect(response.body).to include("に同意したものとみなします")
    end
  end
end
