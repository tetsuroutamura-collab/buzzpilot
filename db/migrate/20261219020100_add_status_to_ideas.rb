class AddStatusToIdeas < ActiveRecord::Migration[8.1]
  def change
    # 生成の進み具合（0: 待ち / 1: 生成中 / 2: 完了 / 3: 失敗）
    add_column :ideas, :status, :integer, null: false, default: 0
  end
end
