# frozen_string_literal: true

class MakeUserShelterOptional < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :shelter_id, true
  end
end
