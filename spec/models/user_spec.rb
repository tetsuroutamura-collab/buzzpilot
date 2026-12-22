require "rails_helper"

RSpec.describe User, type: :model do
  describe "バリデーション" do
    it "名前・メールアドレス・パスワードがあれば有効" do
      expect(build(:user)).to be_valid
    end

    it "名前が空なら無効" do
      expect(build(:user, name: "")).not_to be_valid
    end

    it "名前が31文字以上なら無効" do
      expect(build(:user, name: "あ" * 31)).not_to be_valid
    end

    it "メールアドレスが空なら無効" do
      expect(build(:user, email: "")).not_to be_valid
    end

    it "同じメールアドレスは登録できない（大文字・小文字の違いも同じとみなす）" do
      create(:user, email: "tetsu@example.com")
      expect(build(:user, email: "TETSU@example.com")).not_to be_valid
    end

    it "パスワードが5文字以下なら無効" do
      expect(build(:user, password: "12345", password_confirmation: "12345")).not_to be_valid
    end

    it "パスワードと確認用が一致しなければ無効" do
      expect(build(:user, password: "password123", password_confirmation: "different")).not_to be_valid
    end
  end

  describe "関連" do
    it "ユーザーを削除すると、プロフィール・テーマ・投稿案もまとめて削除される" do
      user = create(:user)
      create(:profile, user: user)
      create(:draft, idea: create(:idea, user: user))
      expect { user.destroy }.to change(Profile, :count).by(-1)
                                                       .and change(Idea, :count).by(-1)
                                                       .and change(Draft, :count).by(-1)
    end
  end
end
