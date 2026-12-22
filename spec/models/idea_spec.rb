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

  describe "#regeneratable?" do
    it "完了していて投稿結果がなければ作り直せる" do
      expect(build(:idea, status: :completed)).to be_regeneratable
    end

    it "生成中は作り直せない" do
      expect(build(:idea, status: :generating)).not_to be_regeneratable
    end

    it "投稿結果を記録済みなら作り直せない" do
      idea = create(:idea, status: :completed)
      create(:post_result, draft: create(:draft, idea: idea))
      expect(idea).not_to be_regeneratable
    end
  end

  describe "#stalled?" do
    it "生成中になってから3分以内なら止まっていない" do
      idea = build(:idea, status: :generating, updated_at: 1.minute.ago)
      expect(idea).not_to be_stalled
      expect(idea).to be_in_progress
    end

    it "3分以上「生成中」のままなら止まったとみなし、失敗として扱う" do
      idea = build(:idea, status: :generating, updated_at: 4.minutes.ago)
      expect(idea).to be_stalled
      expect(idea).to be_generation_failed
    end

    it "止まったテーマは作り直せる" do
      expect(build(:idea, status: :generating, updated_at: 4.minutes.ago)).to be_regeneratable
    end
  end
end
