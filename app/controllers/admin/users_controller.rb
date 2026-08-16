module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[edit update destroy]

    def index
      @users = User.order(updated_at: :desc)
    end

    def edit; end

    def update
      if @user.update(user_params)
        redirect_to admin_users_path, notice: "ユーザー情報を編集しました"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # 物理削除。投票・いいね・所属は User の dependent: :destroy で一緒に消える。
    def destroy
      if @user == current_user
        return redirect_to(admin_users_path, notice: "自分自身は削除できません")
      end

      @user.destroy!
      redirect_to admin_users_path, notice: "削除しました"
    end

    private

    def set_user
      @user = User.find_by(id: params[:id])
      redirect_to admin_users_path, notice: "ユーザが見つかりません" if @user.nil?
    end

    def user_params
      params.require(:user).permit(:name, :disabled, :admin)
    end
  end
end
