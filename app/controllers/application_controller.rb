class ApplicationController < ActionController::Base
  allow_browser versions: :modern


  stale_when_importmap_changes

  before_action :configure_permitted_parameters, if: :devise_controller?

  protected
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :username ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :username ])
  end

  def after_sign_up_path_for(resource)
    dashboard_index_path
  end

  def after_sign_in_path_for(resource)
    dashboard_index_path
  end
end
