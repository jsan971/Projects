# frozen_string_literal: true

# Author: Jacob Sanchez
# Base controller for admin namespace enforcing admin authorization across all sub-actions.
module Admin
  class BaseController < ApplicationController
    before_action :require_admin
  end
end
