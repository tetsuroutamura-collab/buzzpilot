Rails.application.routes.draw do
  devise_for :users
  # ログイン中のユーザー自身のプロフィールだけを扱うので、IDを含まない単数形リソース
  resource :profile, only: %i[new create edit update]
  resources :ideas, only: %i[index show new create destroy] do
    resource :regeneration, only: :create, module: :ideas
  end
  resources :drafts, only: %i[edit update] do
    resources :post_results, only: %i[new create destroy], shallow: true
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "static_pages#top"
  get "terms", to: "static_pages#terms"
  get "privacy", to: "static_pages#privacy"
end
