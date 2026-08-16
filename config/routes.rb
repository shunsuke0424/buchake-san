Rails.application.routes.draw do
  root "home#about"

  # --- 認証 ---------------------------------------------------------------
  get  "signup", to: "users#new",        as: :signup
  post "signup", to: "users#create"
  get  "login",  to: "sessions#new",     as: :login
  post "login",  to: "sessions#create"
  post "logout", to: "sessions#destroy", as: :logout

  # --- 自分のアカウント ----------------------------------------------------
  # 旧 /detail。単数形リソースなので URL に id を含まない。
  resource :account, only: %i[show edit update destroy]

  # --- 他人のページ --------------------------------------------------------
  resources :users, only: %i[show] do
    # 結果ページ /users/:user_id/report (旧 /users/ranking/:id)
    resource :report, only: %i[show]
    # ぶっちゃけ好き。1人につき1件なので単数形リソース。
    resource :like, only: %i[create destroy]
    # 投票。create は POST /users/:user_id/votes?keyword_id=...
    #       destroy は DELETE /users/:user_id/votes/:keyword_id
    resources :votes, only: %i[create destroy], param: :keyword_id
  end

  # --- グループ ------------------------------------------------------------
  # :id には Group#to_param が返す id_token（32桁の16進文字列）が入る。
  resources :groups, only: %i[index new create show] do
    collection do
      # GET  /groups/join?token=xxx … トークン確認・入力フォーム (旧 /join_group)
      # POST /groups/join           … 参加実行
      get  :join, to: "group_memberships#new"
      post :join, to: "group_memberships#create"
    end
  end

  # --- 招待リンク ----------------------------------------------------------
  # 外部に共有済みの URL なので /invite/:token の形は変えない。
  get  "invite/:token",        to: "invitations#show",       as: :invitation
  get  "invite/:token/signup", to: "invitations#new_signup", as: :invitation_signup
  post "invite/:token/signup", to: "invitations#create_signup"
  get  "invite/:token/login",  to: "invitations#new_login",  as: :invitation_login
  post "invite/:token/login",  to: "invitations#create_login"

  # --- 管理画面 ------------------------------------------------------------
  namespace :admin do
    resources :users, only: %i[index edit update destroy]
    root to: "users#index"
  end
end
