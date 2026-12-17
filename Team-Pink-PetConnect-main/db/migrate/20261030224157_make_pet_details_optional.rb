# frozen_string_literal: true

class MakePetDetailsOptional < ActiveRecord::Migration[8.1]
  def change
    # change_column_null :pets, :species, true
    change_column_null :pets, :breed, true
    change_column_null :pets, :age, true
    change_column_null :pets, :sex, true
    change_column_null :pets, :size, true
    change_column_null :pets, :description, true
  end
end
