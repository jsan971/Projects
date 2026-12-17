# frozen_string_literal: true

# Author: Jacob Sanchez
# Unit tests for the User model covering core validations, callbacks, role helpers, and password encryption.
# We want to ensure data integrity at the model layer before records hit the database.

require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    let(:valid_attributes) do
      {
        name: 'Alice Example',
        email: 'alice@example.com',
        password: 'password123',
        password_confirmation: 'password123'
      }
    end

    # Ensure basic model validity and that new users default to the 'adopter' role.
    it 'is valid with required attributes and defaults role to adopter' do
      user = described_class.new(valid_attributes)
      expect(user).to be_valid
      expect(user.role).to eq('adopter')
    end

    # Explicitly test that all four supported system roles are accepted by the model.
    it 'accepts valid roles: adopter, shelter_staff, shelter_admin, and admin' do
      %w[adopter shelter_staff shelter_admin admin].each do |valid_role|
        user = described_class.new(valid_attributes.merge(role: valid_role))
        expect(user).to be_valid
      end
    end

    # Reject unsupported roles to maintain strict role-based access control.
    it 'rejects unknown or invalid roles' do
      user = described_class.new(valid_attributes.merge(role: 'super_admin'))
      expect(user).not_to be_valid
      expect(user.errors[:role]).to be_present
    end

    it 'rejects legacy roles no longer supported' do
      %w[user employee].each do |legacy_role|
        user = described_class.new(valid_attributes.merge(role: legacy_role))

        expect(user).not_to be_valid
        expect(user.errors[:role]).to be_present
      end
    end

    it 'requires a name' do
      user = described_class.new(valid_attributes.except(:name))
      expect(user).not_to be_valid
      expect(user.errors[:name]).to include("can't be blank")
    end

    it 'requires an email' do
      user = described_class.new(valid_attributes.except(:email))
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    # Emails should be case-insensitive to prevent duplicate registrations with varying capitalization.
    it 'enforces unique email case-insensitively' do
      described_class.create!(valid_attributes)
      duplicate_user = described_class.new(valid_attributes.merge(name: 'Alice Duplicate', email: 'ALICE@EXAMPLE.COM'))
      expect(duplicate_user).not_to be_valid
      expect(duplicate_user.errors[:email]).to include('has already been taken')
    end

    it 'requires a valid email format' do
      user = described_class.new(valid_attributes.merge(email: 'invalid-email-format'))
      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    # Validate password confirmation to catch typos during registration.
    it 'requires matching password confirmation' do
      user = described_class.new(valid_attributes.merge(password_confirmation: 'different123'))
      expect(user).not_to be_valid
      expect(user.errors[:password_confirmation]).to include("doesn't match Password")
    end

    it 'requires passwords to be at least 8 characters' do
      user = described_class.new(valid_attributes.merge(password: 'short', password_confirmation: 'short'))
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include('is too short (minimum is 8 characters)')
    end

    # Regular adopters won't belong to a shelter by default, so shelter_id must be optional.
    it 'allows shelter_id to be optional' do
      user = described_class.new(valid_attributes.merge(shelter_id: nil))
      expect(user).to be_valid
    end

    # Adopters can be part of multiple shelters at the same time.
    it 'allows an adopter to be associated with multiple shelters' do
      adopter = described_class.create!(valid_attributes)
      first_shelter = Shelter.create!(name: 'First Shelter')
      second_shelter = Shelter.create!(name: 'Second Shelter')
      adopter.shelters << [first_shelter, second_shelter]
      expect(adopter.shelters).to contain_exactly(first_shelter, second_shelter)
    end
  end

  describe 'password encryption' do
    # Passwords must be properly hashed and never stored in plain text.
    it 'encrypts the password into a secure password_digest' do
      user = described_class.create!(
        name: 'Crypt User',
        email: 'crypt@example.com',
        password: 'securePassword123!',
        password_confirmation: 'securePassword123!'
      )
      expect(user.password_digest).to be_present
      expect(user.password_digest).not_to eq('securePassword123!')
    end

    # Ensure authentication method verifies correct password and rejects invalid password.
    it 'authenticates valid passwords and rejects invalid passwords' do
      user = described_class.create!(
        name: 'Auth User',
        email: 'auth@example.com',
        password: 'correctPassword',
        password_confirmation: 'correctPassword'
      )
      expect(user.authenticate('correctPassword')).to be_truthy
      expect(user.authenticate('wrongPassword')).to be_falsey
    end
  end

  describe 'callbacks' do
    # Normalize email strings so trailing spaces or mixed casing from user input don't cause lookup issues.
    it 'downcases and strips email before validation' do
      user = described_class.new(
        name: 'Alice Example',
        email: '  ALICE@EXAMPLE.COM  ',
        password: 'password123',
        password_confirmation: 'password123'
      )
      user.valid?
      expect(user.email).to eq('alice@example.com')
    end
  end

  describe '#shelter_member?' do
    let(:shelter) { Shelter.create!(name: 'Member Shelter') }

    it 'is true for staff and shelter admins with a shelter' do
      expect(described_class.new(role: 'shelter_staff', shelter: shelter)).to be_shelter_member
      expect(described_class.new(role: 'shelter_admin', shelter: shelter)).to be_shelter_member
    end

    it 'is false for staff and shelter admins without a shelter' do
      expect(described_class.new(role: 'shelter_staff')).not_to be_shelter_member
      expect(described_class.new(role: 'shelter_admin')).not_to be_shelter_member
    end

    it 'is false for adopters and site admins' do
      expect(described_class.new(role: 'adopter', shelter: shelter)).not_to be_shelter_member
      expect(described_class.new(role: 'admin', shelter: shelter)).not_to be_shelter_member
    end
  end

  describe '#role_label' do
    it 'turns each role into its display name' do
      labels = User::ROLES.index_with { |role| described_class.new(role: role).role_label }

      expect(labels).to eq(
        'adopter' => 'Adopter',
        'shelter_staff' => 'Shelter Staff',
        'shelter_admin' => 'Shelter Admin',
        'admin' => 'Admin'
      )
    end
  end

  describe 'role helper methods' do
    # Role helpers provide a clean interface for authorization checks across the app.
    it 'correctly identifies adopter users' do
      adopter = described_class.new(role: 'adopter')
      expect(adopter).to be_adopter
      expect(adopter).not_to be_shelter_staff
      expect(adopter).not_to be_admin
    end

    it 'correctly identifies shelter staff users' do
      staff = described_class.new(role: 'shelter_staff')
      expect(staff).to be_shelter_staff
      expect(staff).not_to be_adopter
      expect(staff).not_to be_shelter_admin
    end

    it 'correctly identifies shelter admin users' do
      shelter_admin = described_class.new(role: 'shelter_admin')
      expect(shelter_admin).to be_shelter_admin
      expect(shelter_admin).not_to be_adopter
      expect(shelter_admin).not_to be_admin
    end

    it 'correctly identifies admin users' do
      admin = described_class.new(role: 'admin')
      expect(admin).to be_admin
      expect(admin).not_to be_adopter
      expect(admin).not_to be_shelter_staff
    end
  end
end
