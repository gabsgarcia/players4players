# One-click demo access, so visitors (and recruiters) can explore without signing up.
class GuestSessionsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  def create
    # If they were sent to log in from a specific page (e.g. a shared session link), go back there
    destination = stored_location_for(:user) || dashboards_path
    sign_in User.guest
    redirect_to destination, notice: "Welcome! You're exploring as a guest player."
  end
end
