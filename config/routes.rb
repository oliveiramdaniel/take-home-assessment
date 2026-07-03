Rails.application.routes.draw do
  scope module: :web, defaults: { format: "html" }, constraints: { format: "html" } do
    resource :home, only: %i[show]

    namespace :user do
      resource  :session,       only: %i[new create destroy]
      resource  :password,      only: %i[new create edit update]
      resource  :email_change,  only: %i[edit update]
      resource  :settings,      only: %i[show]
      namespace :settings do
        resource :profile,  only: %i[edit update]
        resource :password, only: %i[edit update]
        resource :email,    only: %i[edit update]
      end
    end

    namespace :account do
      resources :switches,    only: %i[create]
      resource  :management,  only: %i[show update]
      resources :memberships, only: %i[index destroy]
      resources :invitations, only: %i[index new create destroy]
      namespace :invitations do
        resource :acceptance, only: %i[show update]
      end
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "web/user/sessions#new"
end
