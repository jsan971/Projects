# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Passwords', type: :request do
  let!(:user) do
    User.create!(
      name: 'test staff',
      email: 'teststaff@tamu.edu',
      password: 'password',
      role: 'adopter'
    )
  end

  it 'shows password reset page' do
    get new_password_path

    expect(response).to have_http_status(:success)
  end

  it 'sends password reset email' do
    expect do
      post passwords_path, params: { email: user.email }
    end.to have_enqueued_mail(PasswordsMailer, :reset).with(user, kind_of(String))
    expect(response).to redirect_to(login_path)
  end

  it 'does not send password reset email' do
    expect do
      post passwords_path, params: { email: 'unknownuser@test.com' }
    end.not_to have_enqueued_mail(PasswordsMailer, :reset)
    expect(response).to redirect_to(login_path)
  end
end
