# frozen_string_literal: true

class AddContactDetailsToShelters < ActiveRecord::Migration[8.1]
  def change
    add_column :shelters, :address, :string unless column_exists?(:shelters, :address)
    add_column :shelters, :phone, :string unless column_exists?(:shelters, :phone)
    add_column :shelters, :email, :string unless column_exists?(:shelters, :email)
  end
end
