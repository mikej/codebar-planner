require 'rails_helper'

RSpec.describe 'Signing out' do
  let(:auth_app_logout) do
    "http://localhost:3001/logout?#{{ redirect_url: 'http://www.example.com/' }.to_query}"
  end

  def sign_in(**attributes)
    member = Fabricate(:member, **attributes)
    Fabricate(:auth_service, member:, provider: 'codebar', uid: member.email)
    mock_auth_hash(provider: 'codebar', uid: member.email, email: member.email)
    post '/auth/codebar/callback'
  end

  it 'ends the auth app session too, then returns to the planner homepage' do
    sign_in
    get '/logout'

    expect(response).to redirect_to(auth_app_logout)
  end

  it 'clears the planner session' do
    sign_in
    get '/logout'

    expect(session[:member_id]).to be_nil
  end

  it 'works for a member who has not accepted the terms' do
    sign_in(accepted_toc_at: nil)
    get '/logout'

    expect(response).to redirect_to(auth_app_logout)
    expect(session[:member_id]).to be_nil
  end

  it 'ends the auth app session when the planner session has already expired' do
    get '/logout'

    expect(response).to redirect_to(auth_app_logout)
  end

  it 'ignores a redirect_url passed in by the browser' do
    get '/logout', params: { redirect_url: 'https://evil.example/' }

    expect(response).to redirect_to(auth_app_logout)
  end
end
