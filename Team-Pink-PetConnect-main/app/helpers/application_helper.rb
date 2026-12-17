# frozen_string_literal: true

module ApplicationHelper
  def shelter_reviewer?
    respond_to?(:current_user) && current_user&.shelter_member?
  end
end
