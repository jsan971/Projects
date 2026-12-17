# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Adoption Applications', type: :request do
  def create_other_adopter
    User.create!(
      name: 'Other Adopter',
      email: 'other-adopter@example.com',
      password: 'TestPassword123!',
      role: 'adopter'
    )
  end

  def log_in_as(user)
    post login_path, params: {
      email: user.email,
      password: 'TestPassword123!'
    }
  end

  describe 'authentication' do
    it 'redirects visitors to login' do
      get adoption_applications_path

      expect(response).to redirect_to(login_path)
    end
  end

  describe 'POST /adoption_applications' do
    let!(:shelter) { Shelter.create!(name: 'Adoption Test Shelter') }
    let!(:adopter) do
      User.create!(
        name: 'Test Adopter',
        email: 'adopter-integration@example.com',
        password: 'TestPassword123!',
        password_confirmation: 'TestPassword123!',
        role: 'adopter'
      )
    end
    let!(:pet) do
      Pet.create!(
        shelter: shelter,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly dog.',
        adoption_status: 'available'
      )
    end
    let(:application_params) do
      {
        pet_id: pet.id,
        housing_type: 'House',
        household_description: 'A family household.',
        previous_pet_experience: 'Previously owned dogs.',
        additional_comments: 'Excited to adopt!'
      }
    end

    before { log_in_as(adopter) }

    it 'creates an application for the logged-in adopter' do
      expect do
        post adoption_applications_path,
             params: { adoption_application: application_params }
      end.to change(AdoptionApplication, :count).by(1)

      expect(AdoptionApplication.last.user).to eq(adopter)
    end

    it 'does not trust a submitted user ID' do
      other_adopter = create_other_adopter
      post adoption_applications_path, params: {
        adoption_application: application_params.merge(
          user_id: other_adopter.id
        )
      }

      expect(AdoptionApplication.last.user).to eq(adopter)
    end

    it 'rejects applications for adopted pets' do
      pet.update!(adoption_status: 'adopted')

      expect do
        post adoption_applications_path,
             params: { adoption_application: application_params }
      end.not_to change(AdoptionApplication, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe 'application privacy' do
    let!(:shelter) { Shelter.create!(name: 'Adoption Test Shelter') }
    let!(:adopter) do
      User.create!(
        name: 'Test Adopter',
        email: 'adopter-integration@example.com',
        password: 'TestPassword123!',
        password_confirmation: 'TestPassword123!',
        role: 'adopter'
      )
    end
    let!(:pet) do
      Pet.create!(
        shelter: shelter,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly dog.',
        adoption_status: 'available'
      )
    end

    let!(:application) do
      AdoptionApplication.create!(
        user: adopter,
        pet: pet,
        housing_type: 'House',
        household_description: 'A family household.',
        previous_pet_experience: 'Previously owned dogs.'
      )
    end

    it 'does not let another adopter view the application' do
      log_in_as(create_other_adopter)

      get adoption_application_path(application)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'role restrictions' do
    let!(:shelter) { Shelter.create!(name: 'Adoption Test Shelter') }
    let!(:pet) do
      Pet.create!(
        shelter: shelter,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly dog.',
        adoption_status: 'available'
      )
    end
    let(:application_params) do
      {
        pet_id: pet.id,
        housing_type: 'House',
        household_description: 'A family household.',
        previous_pet_experience: 'Previously owned dogs.',
        additional_comments: 'Excited to adopt!'
      }
    end

    let!(:staff) do
      User.create!(
        name: 'Shelter Staff',
        email: 'staff-integration@example.com',
        password: 'TestPassword123!',
        role: 'shelter_staff',
        shelter: shelter
      )
    end

    it 'prevents shelter staff from submitting applications' do
      log_in_as(staff)

      post adoption_applications_path,
           params: { adoption_application: application_params }

      expect(response).to redirect_to(adoption_applications_path)
    end
  end

  describe 'Shelter-scoped application updates' do
    let!(:application_a) { create_application('Shelter A', 'Applicant A', 'applicant-a@test.com') }
    let!(:application_b) { create_application('Shelter B', 'Applicant B', 'applicant-b@test.com') }
    let!(:employee) do
      User.create!(
        shelter_id: application_a.pet.shelter_id,
        name: 'Employee A',
        email: 'employee-a@test.com',
        password: 'password123',
        role: 'shelter_staff'
      )
    end

    before do
      post login_path, params: {
        email: employee.email,
        password: 'password123'
      }

      expect(response).to redirect_to(dashboard_path) # rubocop:disable RSpec/ExpectInHook
    end

    describe 'GET /adoption_applications' do
      it 'lists only applications from the employee’s shelter when no status is specified' do
        get adoption_applications_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include('Applicant A', 'Shelter A Pet')
        expect(response.body).not_to include('Applicant B', 'Shelter B Pet')
      end

      it 'filters the employee’s applications by status' do
        create_application(
          'Accepted Test',
          'Accepted Applicant',
          'accepted-applicant@test.com',
          shelter: application_a.pet.shelter,
          status: 'Approved'
        )

        get adoption_applications_path, params: { status: 'Approved' }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include('Accepted Applicant', 'Accepted Test Pet', 'Approved')
        expect(response.body).not_to include('Applicant A', 'Shelter B Pet')
      end
    end

    it 'does not let an employee update another shelter’s application' do
      patch update_status_adoption_application_path(application_b),
            params: { status: 'Approved' }

      expect(response).to have_http_status(:not_found)
      expect(application_b.reload.status).to eq('Submitted')
    end

    it 'lets an employee approve an application from their shelter' do
      patch update_status_adoption_application_path(application_a),
            params: { status: 'Approved' }

      expect(response).to redirect_to(adoption_application_path(application_a))
      expect(application_a.reload.status).to eq('Approved')
    end

    it 'lets an employee reject an application from their shelter' do
      patch update_status_adoption_application_path(application_a),
            params: { status: 'Denied' }

      expect(response).to redirect_to(adoption_application_path(application_a))
      expect(application_a.reload.status).to eq('Denied')
    end

    it 'shows an error when an employee submits an invalid application update' do
      patch adoption_application_path(application_a),
            params: { adoption_application: { status: 'invalid' } }

      expect(response).to redirect_to(adoption_application_path(application_a))
      expect(flash[:alert]).to eq('Unable to update application')
      expect(application_a.reload.status).to eq('Submitted')
    end

    it 'does not let an employee update an application without a status' do
      patch adoption_application_path(application_a),
            params: { adoption_application: { status: '' } }

      expect(response).to redirect_to(adoption_application_path(application_a))
      expect(flash[:alert]).to eq('Unable to update application')
    end

    it 'lets an employee update an application with a valid status' do
      patch adoption_application_path(application_a),
            params: { adoption_application: { status: 'Approved' } }

      expect(response).to redirect_to(adoption_application_path(application_a))
      expect(application_a.reload.status).to eq('Approved')
    end

    it('updates a submitted application status to under review when staff open the application') do
      get adoption_application_path(application_a)

      expect(response).to have_http_status(:ok)
      expect(application_a.reload.status).to eq('Under Review')
    end

    it 'does not let an applicant update an application' do
      applicant = application_a.user
      post login_path, params: { email: applicant.email, password: 'password123' }

      patch update_status_adoption_application_path(application_a),
            params: { status: 'Approved' }

      expect(response).to redirect_to(root_path)
      expect(application_a.reload.status).to eq('Submitted')
    end

    def create_application(shelter_name, applicant_name, applicant_email, status: 'Submitted', shelter: nil)
      shelter ||= Shelter.create!(name: shelter_name)
      applicant = User.create!(
        shelter_id: shelter.id,
        name: applicant_name,
        email: applicant_email,
        password: 'password123',
        role: 'adopter'
      )
      pet = Pet.create!(
        shelter: shelter,
        name: "#{shelter_name} Pet",
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly test pet',
        adoption_status: 'available'
      )

      AdoptionApplication.create!(
        user: applicant,
        pet: pet,
        status: status,
        housing_type: 'House',
        household_description: 'Test household',
        previous_pet_experience: 'Previously owned dogs'
      )
    end
  end

  describe 'shelter boundaries' do
    let!(:shelter) { Shelter.create!(name: 'Adoption Test Shelter') }
    let!(:adopter) do
      User.create!(
        name: 'Test Adopter',
        email: 'adopter-integration@example.com',
        password: 'TestPassword123!',
        password_confirmation: 'TestPassword123!',
        role: 'adopter'
      )
    end
    let!(:pet) do
      Pet.create!(
        shelter: shelter,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly dog.',
        adoption_status: 'available'
      )
    end
    let!(:staff) do
      User.create!(
        name: 'Boundary Staff',
        email: 'boundary-staff@example.com',
        password: 'TestPassword123!',
        role: 'shelter_staff',
        shelter: shelter
      )
    end

    def local_application
      AdoptionApplication.create!(
        user: adopter,
        pet: pet,
        housing_type: 'House',
        household_description: 'A family household.',
        previous_pet_experience: 'Previously owned dogs.'
      )
    end

    def outside_application(note: 'secret backyard chickens')
      other_shelter = Shelter.create!(name: "Other Shelter #{SecureRandom.hex(3)}")
      other_pet = Pet.create!(
        shelter: other_shelter,
        name: 'Far Dog',
        species: 'Dog',
        adoption_status: 'available'
      )
      other_adopter = User.create!(
        name: 'Outside Adopter',
        email: "outside-#{SecureRandom.hex(3)}@example.com",
        password: 'TestPassword123!',
        role: 'adopter'
      )

      AdoptionApplication.create!(
        user: other_adopter,
        pet: other_pet,
        housing_type: 'Apartment',
        household_description: note,
        previous_pet_experience: 'None'
      )
    end

    before { log_in_as(staff) }

    it 'denies a view of an application for another shelter' do
      application = outside_application

      get adoption_application_path(application)

      expect(response).to have_http_status(:not_found)
    end

    it 'rejects a status change for another shelter and leaves the application unchanged' do
      application = outside_application

      patch adoption_application_path(application),
            params: { adoption_application: { status: 'Approved' } }

      expect(response).to have_http_status(:not_found)
      expect(application.reload.status).to eq('Submitted')
    end

    it 'shows private details for an application at the staff shelter' do
      get adoption_application_path(local_application)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('A family household.')
      expect(response.body).to include(adopter.email)
    end

    it 'updates the status when the pet belongs to the staff shelter' do
      application = local_application

      patch adoption_application_path(application),
            params: { adoption_application: { status: 'Under Review' } }

      expect(response).to redirect_to(adoption_application_path(application))
      expect(application.reload.status).to eq('Under Review')
    end

    it 'leaves another shelter application off the review list' do
      local_application
      outside_application

      get adoption_applications_path

      expect(response.body).to include('Buddy')
      expect(response.body).not_to include('Far Dog')
    end

    it 'hides the other shelter note when the same adopter also applied here' do
      foreign = outside_application(note: 'keeps the other shelter secret')
      foreign.update!(user: adopter)

      get adoption_application_path(foreign)
      expect(response).to have_http_status(:not_found)

      get adoption_application_path(local_application)
      expect(response.body).to include('A family household.')
      expect(response.body).not_to include('keeps the other shelter secret')
    end
  end

  describe 'staff without a shelter' do
    let!(:shelter) { Shelter.create!(name: 'Adoption Test Shelter') }
    let!(:adopter) do
      User.create!(
        name: 'Test Adopter',
        email: 'adopter-integration@example.com',
        password: 'TestPassword123!',
        password_confirmation: 'TestPassword123!',
        role: 'adopter'
      )
    end
    let!(:pet) do
      Pet.create!(
        shelter: shelter,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly dog.',
        adoption_status: 'available'
      )
    end

    def unassigned_staff_application(user)
      AdoptionApplication.create!(
        user: user,
        pet: pet,
        housing_type: 'House',
        household_description: 'A family household.',
        previous_pet_experience: 'Previously owned dogs.'
      )
    end

    before do
      log_in_as(
        User.create!(
          name: 'Unassigned Staff',
          email: 'unassigned-staff@example.com',
          password: 'TestPassword123!',
          role: 'shelter_staff'
        )
      )
    end

    it 'does not show any shelter applications' do
      get adoption_applications_path

      expect(response.body).not_to include('Shelter Applications')
      expect(response.body).not_to include('Buddy')
    end

    it 'cannot open an application it submitted before losing its shelter' do
      own_application = unassigned_staff_application(User.find_by(email: 'unassigned-staff@example.com'))

      get adoption_application_path(own_application)

      expect(response).to redirect_to(root_path)
    end

    it 'cannot view or update an application for a pet at any shelter' do
      application = unassigned_staff_application(adopter)

      get adoption_application_path(application)
      expect(response).to redirect_to(root_path)

      patch adoption_application_path(application),
            params: { adoption_application: { status: 'Approved' } }
      expect(response).to have_http_status(:not_found)
      expect(application.reload.status).to eq('Submitted')
    end
  end

  describe 'adopter status changes' do
    let!(:shelter) { Shelter.create!(name: 'Adoption Test Shelter') }
    let!(:adopter) do
      User.create!(
        name: 'Test Adopter',
        email: 'adopter-integration@example.com',
        password: 'TestPassword123!',
        password_confirmation: 'TestPassword123!',
        role: 'adopter'
      )
    end
    let!(:pet) do
      Pet.create!(
        shelter: shelter,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Labrador',
        age: 2,
        sex: 'Male',
        size: 'Medium',
        description: 'A friendly dog.',
        adoption_status: 'available'
      )
    end

    let!(:local_application) do
      AdoptionApplication.create!(
        user: adopter,
        pet: pet,
        housing_type: 'House',
        household_description: 'A family household.',
        previous_pet_experience: 'Previously owned dogs.'
      )
    end

    it 'does not let an adopter change an application status' do
      log_in_as(adopter)

      patch adoption_application_path(local_application),
            params: { adoption_application: { status: 'Approved' } }

      expect(response).to redirect_to(root_path)
      expect(local_application.reload.status).to eq('Submitted')
    end
  end
end
