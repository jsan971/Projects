# frozen_string_literal: true

class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[edit update]
  rate_limit(
    to: 10,
    within: 3.minutes,
    only: :create,
    with: -> { redirect_to new_password_path, alert: I18n.t('pet_connect.try_again_later') }
  )

  def new; end

  def edit; end

  def create
    if (user = User.find_by(email: params[:email]))
      token = user.generate_token_for(:password_reset)
      PasswordsMailer.reset(user, token).deliver_later
    end

    redirect_to login_path, notice: I18n.t('pet_connect.password_reset.instructions_sent')
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      @user.sessions.destroy_all
      redirect_to login_path, notice: I18n.t('pet_connect.password_reset.completed')
    else
      redirect_to edit_password_path(params[:token]), alert: I18n.t('pet_connect.password_reset.mismatch')
    end
  end

  private

  def set_user_by_token
    @user = User.find_by_token_for(password_reset: params.expect(:token))
    return if @user

    # rescue ActiveSupport::MessageVerifier::InvalidSignature
    redirect_to new_password_path, alert: I18n.t('pet_connect.password_reset.invalid_link')
  end
end
