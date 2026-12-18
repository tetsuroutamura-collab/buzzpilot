class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :redirect_to_edit_if_exists, only: %i[new create]
  before_action :set_profile, only: %i[edit update]

  def new
    @profile = current_user.build_profile
  end

  def create
    @profile = current_user.build_profile(profile_params)
    if @profile.save
      redirect_to root_path, notice: "発信プロフィールを登録しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit; end

  def update
    if @profile.update(profile_params)
      redirect_to root_path, notice: "発信プロフィールを更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  # プロフィールは1人1件。登録済みなら新規作成ではなく編集画面へ
  def redirect_to_edit_if_exists
    redirect_to edit_profile_path if current_user.profile.present?
  end

  # まだ登録していない人が編集画面を開いたら新規登録画面へ
  def set_profile
    @profile = current_user.profile
    redirect_to new_profile_path if @profile.nil?
  end

  def profile_params
    params.require(:profile).permit(:genre, :target, :tone)
  end
end
