class DraftsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_draft

  def edit; end

  def update
    if @draft.update(draft_params)
      redirect_to idea_path(@draft.idea), notice: "#{@draft.platform_label}の投稿案を更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  # 自分のテーマに属する投稿案だけを探す
  def set_draft
    @draft = Draft.joins(:idea).where(ideas: { user_id: current_user.id }).find(params[:id])
  end

  def draft_params
    params.require(:draft).permit(:hook, :body, :caption, :hashtags)
  end
end
