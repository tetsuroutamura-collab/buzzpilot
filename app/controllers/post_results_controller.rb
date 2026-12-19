class PostResultsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_draft, only: %i[new create]

  def new
    @post_result = @draft.post_results.build(posted_on: Date.current)
  end

  def create
    @post_result = @draft.post_results.build(post_result_params)
    if @post_result.save
      redirect_to idea_path(@draft.idea), notice: "投稿結果を記録しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    post_result = PostResult.joins(draft: :idea).where(ideas: { user_id: current_user.id }).find(params[:id])
    post_result.destroy!
    redirect_to idea_path(post_result.draft.idea), notice: "投稿結果を削除しました", status: :see_other
  end

  private

  def set_draft
    @draft = Draft.joins(:idea).where(ideas: { user_id: current_user.id }).find(params[:draft_id])
  end

  def post_result_params
    params.require(:post_result).permit(:posted_on, :views, :likes, :comments_count, :memo)
  end
end
