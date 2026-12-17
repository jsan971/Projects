# frozen_string_literal: true

# Author: Jacob Sanchez
# Database seed file to establish designated administrator accounts and initial shelter
# for development, testing, and production setup.

require 'securerandom'

# 1. Designated Administrator Accounts
# Development and test environments use consistent, readable credentials.
# All default passwords satisfy the strict eight-character minimum validation requirement.
admins_data = [
  { name: 'Fabiola Nino', email: 'fl0werfabi@tamu.edu', default_password: 'fl0werfabi' },
  { name: 'Mario Bolivar Pando', email: 'mbolivar@tamu.edu', default_password: 'mbolivar' },
  { name: 'Jacob Sanchez', email: 'jsan97@tamu.edu', default_password: 'jsan97password' }
]

admins_data.each do |admin_info|
  admin = User.find_or_initialize_by(email: admin_info[:email])
  admin.name = admin_info[:name]
  admin.role = 'admin'

  # In development and test environments, always ensure the password is synchronized to the designated default
  # so local developers can immediately authenticate after running db:seed.
  # In production environments, only initialize credentials when creating a brand-new administrator account.
  if !admin.persisted? || !Rails.env.production?
    initial_password = if Rails.env.production?
                         ENV['ADMIN_SEED_PASSWORD'].presence || SecureRandom.hex(16)
                       else
                         admin_info[:default_password]
                       end

    admin.password = initial_password
    admin.password_confirmation = initial_password
  end

  admin.save!

  if Rails.env.production?
    Rails.logger.debug { "Production administrator account configured: #{admin.name} <#{admin.email}>" }
  else
    Rails.logger.debug { "Development administrator account seeded: #{admin.name} <#{admin.email}>" }
  end
end

# 2. Initial Sample Shelter for Staff Assignment Testing
shelter = Shelter.find_or_initialize_by(name: 'Austin Animal Center')
shelter.address = '7201 Levander Loop, Austin, TX 78702'
shelter.phone = '512-978-0500'
shelter.email = 'aac@austintexas.gov'
shelter.save!
Rails.logger.debug { "Initial Shelter seeded: #{shelter.name}" }

# Idempotent sample data for local development
unless Rails.env.production?
  aggieland = Shelter.find_or_initialize_by(name: 'Aggieland Pet Shelter')
  aggieland.assign_attributes(
    address: '4100 Texas Ave, College Station, TX 77840',
    phone: '979-555-0142',
    email: 'hello@aggielandpets.example'
  )
  aggieland.save!

  sample_password = 'password123'

  seed_user = lambda do |attrs|
    user = User.find_or_initialize_by(email: attrs[:email])
    user.name = attrs[:name]
    user.role = attrs[:role]
    user.shelter = attrs[:shelter]
    user.password = sample_password
    user.password_confirmation = sample_password
    user.save!
    user
  end

  seed_user.call(
    name: 'Taylor Staff',
    email: 'taylor.austin@example.com',
    role: 'shelter_staff',
    shelter: shelter
  )
  seed_user.call(
    name: 'Riley Staff',
    email: 'riley.aggieland@example.com',
    role: 'shelter_staff',
    shelter: aggieland
  )

  casey = seed_user.call(name: 'Casey Adopter', email: 'casey@example.com', role: 'adopter')
  morgan = seed_user.call(name: 'Morgan Adopter', email: 'morgan@example.com', role: 'adopter')
  quinn = seed_user.call(name: 'Quinn Adopter', email: 'quinn@example.com', role: 'adopter')

  [[casey, shelter], [morgan, aggieland], [quinn, shelter], [quinn, aggieland]].each do |adopter, home|
    adopter.shelters << home unless adopter.shelters.include?(home)
  end

  seed_pet = lambda do |attrs|
    pet = Pet.find_or_initialize_by(name: attrs[:name], shelter: attrs[:shelter])
    pet.species = attrs[:species]
    pet.breed = attrs[:breed]
    pet.age = attrs[:age]
    pet.sex = attrs[:sex]
    pet.size = attrs[:size]
    pet.description = attrs[:description]
    pet.image_url = attrs[:image_url]
    pet.adoption_status = 'available'
    pet.save!
    pet
  end

  buddy = seed_pet.call(
    name: 'Buddy', shelter: shelter, species: 'Dog', breed: 'Labrador',
    age: 3, sex: 'Male', size: 'Large', description: 'Friendly dog who loves walks.',
    image_url: 'https://upload.wikimedia.org/wikipedia/commons/f/f8/Labrador-retriever.jpg'
  )
  luna = seed_pet.call(
    name: 'Luna', shelter: shelter, species: 'Cat', breed: 'Domestic Shorthair',
    age: 2, sex: 'Female', size: 'Small', description: 'Quiet cat who likes sunny windows.',
    image_url: 'https://upload.wikimedia.org/wikipedia/commons/3/36/A_domestic_shorthair_tortie-tabby_cat.jpg'
  )
  milo = seed_pet.call(
    name: 'Milo', shelter: aggieland, species: 'Dog', breed: 'Beagle',
    age: 4, sex: 'Male', size: 'Medium', description: 'Curious beagle who enjoys the yard.',
    image_url: 'https://upload.wikimedia.org/wikipedia/commons/d/de/Fat_Beagle.jpg'
  )
  cleo = seed_pet.call(
    name: 'Cleo', shelter: aggieland, species: 'Cat', breed: 'Siamese',
    age: 1, sex: 'Female', size: 'Small', description: 'Playful kitten who greets visitors.',
    image_url: 'https://upload.wikimedia.org/wikipedia/commons/8/87/Siam_chocolate_point.jpg'
  )

  [
    {
      user: casey, pet: buddy, status: 'Submitted', housing_type: 'House',
      household_description: 'Two adults and a fenced yard.',
      previous_pet_experience: 'Raised a labrador.'
    },
    {
      user: casey, pet: luna, status: 'Under Review', housing_type: 'House',
      household_description: 'Two adults and a fenced yard.',
      previous_pet_experience: 'Also lived with a cat.'
    },
    {
      user: morgan, pet: milo, status: 'Submitted', housing_type: 'Apartment',
      household_description: 'One adult in a pet-friendly apartment.',
      previous_pet_experience: 'Fostered dogs in college.'
    },
    {
      user: quinn, pet: luna, status: 'Approved', housing_type: 'House',
      household_description: 'Family with one child.',
      previous_pet_experience: 'Had cats growing up.'
    },
    {
      user: quinn, pet: cleo, status: 'Under Review', housing_type: 'House',
      household_description: 'Family with one child.',
      previous_pet_experience: 'Had cats growing up.'
    }
  ].each do |attrs|
    application = AdoptionApplication.find_or_initialize_by(user: attrs[:user], pet: attrs[:pet])
    application.status = attrs[:status]
    application.housing_type = attrs[:housing_type]
    application.household_description = attrs[:household_description]
    application.previous_pet_experience = attrs[:previous_pet_experience]
    application.submitted_at ||= Time.current
    application.save!
  end
end
