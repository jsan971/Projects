# frozen_string_literal: true

class CreateShelters < ActiveRecord::Migration[8.1]
  def change
    create_table :shelters, if_not_exists: true do |t|
      t.string :name, null: false
      t.string :address
      t.string :phone
      t.string :email

      t.timestamps
    end
  end
end
