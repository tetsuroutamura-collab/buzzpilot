class CreateIdeas < ActiveRecord::Migration[8.1]
  def change
    create_table :ideas do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :memo
      # 投稿案を作るSNS（"x" / "instagram" / "tiktok"）。PostgreSQLの配列型で複数保存する
      t.string :platforms, array: true, null: false, default: []

      t.timestamps
    end
  end
end
