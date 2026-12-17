# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Pet, type: :model do
  subject(:pet) { described_class.new(attributes) }

  let(:shelter) { Shelter.create!(name: 'Test Shelter') }
  let(:attributes) do
    {
      shelter: shelter,
      name: 'Test Pet',
      species: 'Dog',
      breed: 'Labrador',
      age: 2,
      sex: 'Male',
      size: 'Medium',
      description: 'A friendly test pet',
      adoption_status: 'available'
    }
  end

  it 'is valid without an image URL' do
    expect(pet).to be_valid
  end

  it 'includes only available pets in the available scope' do
    available_pet = described_class.create!(attributes.merge(name: 'Available Pet'))
    described_class.create!(attributes.merge(name: 'Pending Pet', adoption_status: 'pending'))

    expect(described_class.available).to contain_exactly(available_pet)
  end

  it 'rejects a negative age' do
    pet.age = -3

    expect(pet).not_to be_valid
    expect(pet.errors[:age]).to include('must be greater than or equal to 0')
  end

  it 'accepts an HTTPS image URL' do
    pet.image_url = 'https://example.com/image.jpg'

    expect(pet).to be_valid
  end

  it 'rejects an unsupported adoption status' do
    pet.adoption_status = 'unknown'

    expect(pet).not_to be_valid
    expect(pet.errors[:adoption_status]).to include('is not included in the list')
  end

  it 'rejects an image URL that is not HTTP or HTTPS' do
    pet.image_url = 'ftp://example.com/image.jpg'

    expect(pet).not_to be_valid
    expect(pet.errors[:image_url]).to be_present
  end

  %i[name species adoption_status].each do |attribute|
    it "is invalid without a #{attribute}" do
      pet.send("#{attribute}=", nil)

      expect(pet).not_to be_valid
      expect(pet.errors[attribute]).to include("can't be blank")
    end
  end
end
