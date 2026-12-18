require "rails_helper"

RSpec.describe Draft, type: :model do
  it "本文があれば有効" do
    expect(build(:draft)).to be_valid
  end

  it "本文が空なら無効" do
    expect(build(:draft, body: "")).not_to be_valid
  end

  it "同じテーマに同じSNSの投稿案は2つ作れない" do
    draft = create(:draft)
    expect(build(:draft, idea: draft.idea, platform: draft.platform)).not_to be_valid
  end

  it "コピー用の文は、空の項目を飛ばしてつなげる" do
    draft = build(:draft, hook: "フック", body: "本文", caption: "", hashtags: "#タグ")
    expect(draft.to_copy_text).to eq "フック\n\n本文\n\n#タグ"
  end
end
