class CreateDrafts < ActiveRecord::Migration[8.1]
  def change
    create_table :drafts do |t|
      t.references :idea, null: false, foreign_key: true
      t.integer :platform, null: false
      t.text :hook
      t.text :body, null: false
      t.text :caption
      t.string :hashtags

      t.timestamps
    end
    # 1つのテーマにつき、SNSごとに1件まで
    add_index :drafts, %i[idea_id platform], unique: true
  end
end
