Rails.application.routes.draw do
  resources :users, only: [:create]
  resources :authentication, only: [:create]
end
