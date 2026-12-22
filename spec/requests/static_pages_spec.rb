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
end
