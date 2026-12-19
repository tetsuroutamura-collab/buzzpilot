require "rails_helper"

RSpec.describe PostResult, type: :model do
  it "投稿日と数値があれば有効" do
    expect(build(:post_result)).to be_valid
  end

  it "投稿日がなければ無効" do
    expect(build(:post_result, posted_on: nil)).not_to be_valid
  end

  it "再生数がマイナスなら無効" do
    expect(build(:post_result, views: -1)).not_to be_valid
  end

  it "いいね数が小数なら無効" do
    expect(build(:post_result, likes: 1.5)).not_to be_valid
  end
end
