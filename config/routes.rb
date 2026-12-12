Rails.application.routes.draw do
  root "home#index"

  get "search", to: "students#search"
  get "students/:registration_number", to: "students#show", as: :student

  get "reports/statistics", to: "reports#statistics"
  get "reports/top_students", to: "reports#top_students"

  namespace :api do
    namespace :v1 do
      get "students/:registration_number", to: "students#show", as: :student
      get "reports/statistics", to: "reports#statistics"
      get "reports/top_students", to: "reports#top_students"
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
