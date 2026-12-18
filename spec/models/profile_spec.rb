require "rails_helper"

RSpec.describe Profile, type: :model do
  it "ジャンル・ターゲット・口調があれば有効" do
    expect(build(:profile)).to be_valid
  end

  it "ターゲットが空なら無効" do
    profile = build(:profile, target: "")
    expect(profile).not_to be_valid
    expect(profile.errors[:target]).to be_present
  end

  it "ターゲットが101文字以上なら無効" do
    expect(build(:profile, target: "あ" * 101)).not_to be_valid
  end

  it "存在しないジャンルなら無効" do
    expect(build(:profile, genre: "unknown")).not_to be_valid
  end

  it "同じユーザーに2件目は作れない" do
    profile = create(:profile)
    expect(build(:profile, user: profile.user)).not_to be_valid
  end

  it "ジャンルと口調の日本語名を返す" do
    profile = build(:profile, genre: :money, tone: :casual)
    expect(profile.genre_label).to eq "お金・投資"
    expect(profile.tone_label).to eq "フランク"
  end
end
