require "rails_helper"

RSpec.describe Idea, type: :model do
  it "テーマとSNSがあれば有効" do
    expect(build(:idea)).to be_valid
  end

  it "補足メモは空でもよい" do
    expect(build(:idea, memo: nil)).to be_valid
  end

  it "テーマが空なら無効" do
    expect(build(:idea, title: "")).not_to be_valid
  end

  it "テーマが101文字以上なら無効" do
    expect(build(:idea, title: "あ" * 101)).not_to be_valid
  end

  it "補足メモが1001文字以上なら無効" do
    expect(build(:idea, memo: "あ" * 1001)).not_to be_valid
  end

  it "SNSが1つも選ばれていなければ無効" do
    expect(build(:idea, platforms: [])).not_to be_valid
  end

  it "対応していないSNSが含まれていれば無効" do
    expect(build(:idea, platforms: %w[x facebook])).not_to be_valid
  end

  it "フォームから来る空文字と重複を取り除いて保存する" do
    idea = build(:idea, platforms: [ "", "x", "x", "tiktok" ])
    expect(idea.platforms).to eq %w[x tiktok]
  end
end
