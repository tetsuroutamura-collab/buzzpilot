class CreatePostResults < ActiveRecord::Migration[8.1]
  def change
    create_table :post_results do |t|
      t.references :draft, null: false, foreign_key: true
      t.date :posted_on, null: false
      t.integer :views, null: false, default: 0
      t.integer :likes, null: false, default: 0
      t.integer :comments_count, null: false, default: 0
      t.text :memo

      t.timestamps
    end
  end
end
