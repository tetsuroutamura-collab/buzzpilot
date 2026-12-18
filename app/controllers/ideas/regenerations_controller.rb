# 投稿案の「作り直し」。POST /ideas/:idea_id/regeneration
module Ideas
  class RegenerationsController < ApplicationController
    before_action :authenticate_user!

    def create
      idea = current_user.ideas.find(params[:idea_id])

      if idea.in_progress?
        redirect_to idea_path(idea), alert: "いま投稿案を作っています。終わるまでお待ちください"
        return
      end

      # 投稿結果の記録（#27）ができたら、記録がある投稿案は作り直せないようにする
      idea.pending!
      GenerateDraftsJob.perform_later(idea)
      redirect_to idea_path(idea), notice: "投稿案を作り直しています。少しお待ちください"
    end
  end
end
