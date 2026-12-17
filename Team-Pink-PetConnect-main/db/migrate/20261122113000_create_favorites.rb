# frozen_string_literal: true

class CreateFavorites < ActiveRecord::Migration[8.1]
  def change
    create_table :favorites, if_not_exists: true do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :pet, null: false, foreign_key: true, index: false
      t.timestamps
    end

    add_index :favorites, %i[user_id pet_id], unique: true, if_not_exists: true
  end
end
