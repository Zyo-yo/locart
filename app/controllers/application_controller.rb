class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :permit_customer_username, if: :devise_controller?

  private

  def permit_customer_username
    return unless resource_name == :customer

    devise_parameter_sanitizer.permit(:sign_up, keys: [:username, :email])
  end
end
