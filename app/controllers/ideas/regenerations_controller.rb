# 投稿案の「作り直し」。POST /ideas/:idea_id/regeneration
module Ideas
  class RegenerationsController < ApplicationController
    before_action :authenticate_user!

    def create
      idea = current_user.ideas.find(params[:idea_id])

      unless idea.regeneratable?
        redirect_to idea_path(idea), alert: "生成中、または投稿結果を記録済みのため、作り直せません"
        return
      end

      idea.pending!
      GenerateDraftsJob.perform_later(idea)
      redirect_to idea_path(idea), notice: "投稿案を作り直しています。少しお待ちください"
    end
  end
end
