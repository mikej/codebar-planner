class AuthSessionsController < ApplicationController
  # People must be able to sign out without accepting the terms.
  skip_before_action :accept_terms, only: :destroy

  def create
    cookies[:member_type] = params[:member_type]
    redirect_to redirect_path
  end

  def destroy
    logout!
    redirect_to auth_app_logout_url, allow_other_host: true
  end

  private

  # The auth app has its own session. Left alone, it could sign this person
  # back in. Redirect even when nobody is signed in here: the planner session
  # may have expired first.
  def auth_app_logout_url
    auth_url = OmniAuth::Strategies::Codebar.default_options.auth_url
    "#{auth_url}/logout?#{{ redirect_url: root_url }.to_query}"
  end
end
