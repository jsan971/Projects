# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard', type: :request do
  let!(:shelter_a) { Shelter.create!(name: 'Shelter A') }
  let!(:shelter_b) { Shelter.create!(name: 'Shelter B') }

  let!(:employee) do
    User.create!(
      shelter_id: shelter_a.id,
      name: 'Employee A',
      email: 'employeeA@test.com',
      password: 'password123',
      role: 'shelter_staff'
    )
  end

  let!(:shelter_admin) do
    User.create!(
      shelter_id: shelter_a.id,
      name: 'Shelter Admin A',
      email: 'ShelterAdmin@admin.com',
      password: 'password123',
      role: 'shelter_admin'
    )
  end

  let!(:regular_user) do
    User.create!(
      shelter_id: shelter_b.id,
      name: 'User B',
      email: 'userB@test.com',
      password: 'password123',
      role: 'adopter'
    )
  end

  def create_pet(shelter, name)
    Pet.create!(
      shelter: shelter,
      name: name,
      species: 'Dog',
      breed: 'Labrador',
      age: 2,
      sex: 'Male',
      size: 'Medium',
      description: 'A friendly test pet',
      adoption_status: 'available'
    )
  end

  def create_application(user, pet)
    AdoptionApplication.create!(
      user: user,
      pet: pet,
      status: 'Submitted',
      housing_type: 'House',
      household_description: 'Test household',
      previous_pet_experience: 'Previously owned dogs'
    )
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: 'password123' }
    expect(response).to redirect_to(dashboard_path)
  end

  it 'shows only applications from the employee’s shelter' do
    pet_a = create_pet(shelter_a, 'Shelter A Pet')
    pet_b = create_pet(shelter_b, 'Shelter B Pet')
    create_application(employee, pet_a)
    create_application(regular_user, pet_b)
    sign_in(employee)

    get shelter_dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Shelter A Pet')
    expect(response.body).not_to include('Shelter B Pet')
  end

  it 'shows the shelter application dashboard on the staff dashboard' do
    application = create_application(regular_user, create_pet(shelter_a, 'Shelter A Review Pet'))
    application.update!(status: 'Under Review')
    create_application(regular_user, create_pet(shelter_b, 'Shelter B Pet'))
    sign_in(employee)

    get dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(
      'Adoption Applications Dashboard',
      'Shelter A Review Pet',
      'Under Review',
      'Accept',
      'Reject'
    )
    expect(response.body).not_to include('Shelter B Pet')
  end

  it 'renders the dashboard for the shelter admins' do
    sign_in(shelter_admin)

    get shelter_dashboard_path

    expect(response).to have_http_status(:ok)
  end

  it 'shows a link to the shelter dashboard for shelter staff' do
    sign_in(employee)

    get shelter_dashboard_path

    link = response.parsed_body.at_css('nav a[href="/shelter/dashboard"]')
    expect(link.text).to eq('Shelter Dashboard')
  end

  it 'renders the dashboard with an empty state when the shelter has no applications' do
    sign_in(employee)

    get shelter_dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Adoption Applications Dashboard', 'No applications found')
  end

  it 'redirects regular users away from the dashboard' do
    sign_in(regular_user)

    get shelter_dashboard_path

    expect(response).to redirect_to(root_path)
  end

  it 'redirects visitors who are not signed in' do
    get shelter_dashboard_path

    expect(response).to redirect_to(login_path)
  end

  it 'shows the five newest applications, newest first' do
    sign_in(employee)
    6.times do |i|
      pet = create_pet(shelter_a, "Pet #{i + 1}")
      create_application(employee, pet)
    end

    get shelter_dashboard_path

    document = response.parsed_body
    recent_applications = document.css('.applications-section').find do |section|
      section.css('h2').text.strip == 'Recent Adoption Applications'
    end

    expect(recent_applications).not_to be_nil
    expect(recent_applications.text).to include('Pet 6', 'Pet 5', 'Pet 4', 'Pet 3', 'Pet 2')
    expect(recent_applications.text).not_to include('Pet 1')
  end
end
