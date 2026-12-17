# frozen_string_literal: true

# Author: Jacob Sanchez
# Join table allowing adopters to be associated with multiple animal shelters.
class CreateSheltersUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :shelters_users, id: false, if_not_exists: true do |t|
      t.bigint :shelter_id, null: false
      t.bigint :user_id, null: false
      t.index %i[shelter_id user_id], unique: true
      t.index %i[user_id shelter_id]
    end
  end
end
