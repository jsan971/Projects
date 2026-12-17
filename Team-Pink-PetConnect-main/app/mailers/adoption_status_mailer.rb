# frozen_string_literal: true

class AdoptionStatusMailer < ApplicationMailer
  def adoption_status_changed
    @user = params[:user]
    @pet = params[:pet]
    @previous_status = params[:previous_status]
    @new_status = params[:new_status]

    mail(
      to: @user.email,
      subject: "Adoption status has changed for #{@pet.name}"
    )
  end
end
