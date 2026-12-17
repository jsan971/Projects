# frozen_string_literal: true

class Shelter < ApplicationRecord
  has_many :pets, dependent: :restrict_with_error
  has_many :users, dependent: :nullify
  # rubocop:disable-next Rails/HasAndBelongsToMany
  has_and_belongs_to_many :adopters, -> { where(role: 'adopter') }, class_name: 'User', join_table: 'shelters_users'

  validates :name, presence: true
end
