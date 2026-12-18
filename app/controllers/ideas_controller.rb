class IdeasController < ApplicationController
  before_action :authenticate_user!

  def new
    # 最初は3つのSNSすべてにチェックを入れておく
    @idea = current_user.ideas.build(platforms: Idea::PLATFORMS)
  end

  def create
    @idea = current_user.ideas.build(idea_params)
    if @idea.save
      # 生成機能（#18）と結果画面（#20）ができたら、ここから生成へ進む
      redirect_to root_path, notice: "テーマを保存しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def idea_params
    params.require(:idea).permit(:title, :memo, platforms: [])
  end
end
