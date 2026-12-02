# One-click demo access, so visitors (and recruiters) can explore without signing up.
class GuestSessionsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  def create
    sign_in User.guest
    redirect_to dashboards_path, notice: "Welcome! You're exploring as a guest player."
  end
end
