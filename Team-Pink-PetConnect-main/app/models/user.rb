# frozen_string_literal: true

# Author: Jacob Sanchez
# User model for adopters, shelter staff, shelter admins, and site admins.
# Handles password hashing (Argon2 with BCrypt fallback), email cleanup,
# role checks, and optional shelter links.
class User < ApplicationRecord
  ROLES = %w[adopter shelter_staff shelter_admin admin].freeze

  has_secure_password validations: false

  # Shelter staff and shelter admins belong to a primary shelter; adopters can be part of many shelters.
  belongs_to :shelter, optional: true
  # rubocop:disable-next Rails/HasAndBelongsToMany
  has_and_belongs_to_many :shelters

  has_many :sessions, dependent: :destroy
  has_many :adoption_applications, dependent: :destroy
  has_many :favorites, dependent: :destroy

  # Default role for any newly instantiated user is 'adopter'.
  attribute :role, :string, default: 'adopter'

  before_validation :normalize_email

  validates :name, presence: true
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true, inclusion: { in: ROLES }
  validates :password, presence: true, on: :create, if: -> { password_digest.blank? }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :password, confirmation: true, if: -> { password.present? }

  generates_token_for :password_reset, expires_in: 15.minutes do
    password_digest
  end

  # Support Argon2 password hashing with BCrypt fallback for versatile, modern encryption.
  def password=(unencrypted_password)
    @password = unencrypted_password
    return if unencrypted_password.blank?

    begin
      require 'argon2'
      self.password_digest = Argon2::Password.create(unencrypted_password)
    rescue LoadError
      require 'bcrypt'
      self.password_digest = BCrypt::Password.create(unencrypted_password)
    end
  end

  # Authenticate checks both Argon2 and BCrypt hashes to ensure existing and new accounts work.
  def authenticate(unencrypted_password)
    return false if password_digest.blank? || unencrypted_password.blank?

    if password_digest.start_with?('$argon2')
      begin
        require 'argon2'
        Argon2::Password.verify_password(unencrypted_password, password_digest) ? self : false
      rescue LoadError
        false
      end
    else
      super
    end
  end

  def role_label
    role.to_s.titleize
  end

  # Helper methods to check what kind of role a user has.
  def adopter?
    role == 'adopter'
  end

  def shelter_staff?
    role == 'shelter_staff'
  end

  def shelter_admin?
    role == 'shelter_admin'
  end

  def admin?
    role == 'admin'
  end

  # Shelter staff and admins only manage shelter data once a shelter is assigned.
  def shelter_member?
    (shelter_staff? || shelter_admin?) && shelter_id.present?
  end

  private

  # Clean input by downcasing and stripping whitespace to avoid duplicate accounts with casing differences.
  def normalize_email
    self.email = email.to_s.strip.downcase if email.present?
  end
end
