Rails.application.routes.draw do
  devise_for :users

  resources :events do
    resources :attendances, only: [:index, :new, :create]
  end

  root to: "events#index"
end