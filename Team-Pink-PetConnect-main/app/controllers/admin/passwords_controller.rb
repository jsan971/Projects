# frozen_string_literal: true

# Author: Jacob Sanchez
# Admin::PasswordsController allows logged-in administrators to change their own password.
module Admin
  class PasswordsController < BaseController
    def edit
      @user = current_user
    end

    def update
      @user = current_user
      update_target_user_password(@user, admin_dashboard_path, template: :edit)
    end
  end
end
