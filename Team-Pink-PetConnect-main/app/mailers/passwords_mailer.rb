# frozen_string_literal: true

class PasswordsMailer < ApplicationMailer
  def reset(user, token)
    @user = user
    @token = token
    mail subject: I18n.t('pet_connect.mailer.reset_password_subject'), to: user.email
  end
end
