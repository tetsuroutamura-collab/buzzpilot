require "rails_helper"

RSpec.describe DraftGenerator do
  let(:user) { create(:user) }
  let(:idea) { create(:idea, user: user, platforms: %w[x tiktok]) }
  let(:client) { instance_double(GeminiClient) }
  let(:ai_result) do
    {
      "x" => { "hook" => "Xのフック", "body" => "Xの本文", "caption" => "", "hashtags" => [ "#宅建", "資格" ] },
      "tiktok" => { "hook" => "冒頭のセリフ", "body" => "台本", "caption" => "キャプション", "hashtags" => [ "#勉強法" ] }
    }
  end

  before { allow(client).to receive(:generate_json).and_return(ai_result) }

  it "選んだSNSの分だけ投稿案を保存する" do
    described_class.new(idea, client: client).call
    expect(idea.drafts.ordered.map(&:platform)).to eq %w[x tiktok]
  end

  it "ハッシュタグに#をつけて空白区切りにする" do
    described_class.new(idea, client: client).call
    expect(idea.drafts.find_by(platform: :x).hashtags).to eq "#宅建 #資格"
  end

  it "作り直すと前の投稿案は消える" do
    create(:draft, idea: idea, platform: :x, body: "古い本文")
    described_class.new(idea, client: client).call
    expect(idea.drafts.pluck(:body)).not_to include("古い本文")
  end

  it "AIの返事にSNSが足りなければエラーになり、何も保存しない" do
    allow(client).to receive(:generate_json).and_return(ai_result.except("tiktok"))
    expect { described_class.new(idea, client: client).call }.to raise_error(GeminiClient::Error)
    expect(idea.drafts.count).to eq 0
  end

  describe "#prompt" do
    it "プロフィールとテーマを含み、氏名やメールアドレスは含まない" do
      create(:profile, user: user, genre: :study, target: "社会人", tone: :casual)
      prompt = described_class.new(idea.reload, client: client).prompt
      expect(prompt).to include("資格・勉強", "社会人", "フランク", idea.title)
      expect(prompt).not_to include(user.email, user.name)
    end
  end
end
