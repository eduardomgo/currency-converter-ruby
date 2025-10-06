Rails.application.routes.draw do
  resources :users, only: [ :create ]
  resources :authentication, only: [ :create ]
  resources :transactions, only: [ :index, :create ]
end
