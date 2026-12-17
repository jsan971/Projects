# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationController, type: :controller do
  controller do
    allow_unauthenticated_access
    def index
      render plain: current_user&.id || 'guest'
    end
  end

  it 'serves modern browsers' do
    request.user_agent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 ' \
                         '(KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36'
    get :index

    expect(response).to have_http_status(:ok)
  end

  it 'turns away outdated browsers' do
    request.user_agent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:60.0) Gecko/20100101 Firefox/60.0'
    get :index

    expect(response).to have_http_status(:not_acceptable)
  end

  it 'returns guest when no user is signed in' do
    get :index

    expect(response.body).to eq('guest')
  end

  it 'returns the signed-in user from the session' do
    shelter = Shelter.create!(name: 'Test Shelter')
    user = User.create!(
      shelter_id: shelter.id,
      name: 'Test User',
      email: 'test@test.com',
      password: 'testpassword123',
      role: 'adopter'
    )

    session[:user_id] = user.id
    get :index

    expect(response.body).to eq(user.id.to_s)
  end
end
