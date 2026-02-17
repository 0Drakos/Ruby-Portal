Rails.application.routes.draw do
  resources :messages do
    collection do
      get "new_group", to: "messages#new_group"
      post "create_group", to: "messages#create_group"
    end
    member do
      get "popup"
      get "form"
      post "create_chat"
    end
  end
  resources :conversations do
    post "add_user", on: :member
    post "leave_group", on: :member
  end
  get "dashboard/index"
  get "home/index"
  devise_for :users
  resources :posts
  get "posts/:id/delete", to: "posts#delete", as: :delete_post
  # Add GET logout route for non-JS logout
  devise_scope :user do
    get "logout", to: "devise/sessions#destroy", as: :logout
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  devise_scope :user do
    root to: "devise/sessions#new"
  end

  authenticated :user do
    root to: "dashboard#index", as: :authenticated_root
  end
end
