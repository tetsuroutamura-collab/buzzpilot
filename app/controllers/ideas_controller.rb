class IdeasController < ApplicationController
  before_action :authenticate_user!
  before_action :set_idea, only: %i[show destroy]

  def index
    # 一覧ではideasのカラムだけを使うので、draftsは読み込まない
    @ideas = current_user.ideas.recent
  end

  def show
    # 投稿案ごとに投稿結果を表示するので、まとめて読み込む（N+1対策）
    @drafts = @idea.drafts.ordered.includes(:post_results)
  end

  def new
    # 最初は3つのSNSすべてにチェックを入れておく
    @idea = current_user.ideas.build(platforms: Idea::PLATFORMS)
  end

  def create
    @idea = current_user.ideas.build(idea_params)
    if @idea.save
      GenerateDraftsJob.perform_later(@idea)
      redirect_to idea_path(@idea), notice: "投稿案を作っています。少しお待ちください"
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    @idea.destroy!
    redirect_to ideas_path, notice: "投稿案を削除しました", status: :see_other
  end

  private

  # 自分のテーマだけを探す（他人のIDを指定されても見つからない＝404）
  def set_idea
    @idea = current_user.ideas.find(params[:id])
  end

  def idea_params
    params.require(:idea).permit(:title, :memo, platforms: [])
  end
end
