# frozen_string_literal: true

class CreateAdoptionApplications < ActiveRecord::Migration[8.1]
  def change
    create_table :adoption_applications, if_not_exists: true do |t|
      t.references :user, null: false, foreign_key: true
      t.references :pet, null: false, foreign_key: true
      t.string :status
      t.string :housing_type
      t.text :household_description
      t.text :previous_pet_experience
      t.text :additional_comments
      t.datetime :submitted_at

      t.timestamps
    end
  end
end
