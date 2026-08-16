module Admin
  # 管理画面の共通土台。ここを継承したコントローラは管理者専用になる。
  class BaseController < ApplicationController
    before_action :require_login
    before_action :require_admin

    private

    def require_admin
      return if performed? || current_user&.admin?

      redirect_to root_path, notice: "権限がありません"
    end
  end
end
