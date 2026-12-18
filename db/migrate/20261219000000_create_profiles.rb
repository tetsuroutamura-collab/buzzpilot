class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      # 1ユーザー1件にするため unique: true
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :genre, null: false, default: 0
      t.string :target, null: false
      t.integer :tone, null: false, default: 0

      t.timestamps
    end
  end
end
