# frozen_string_literal: true

# Author: Jacob Sanchez
# Request specs for user authentication lifecycle: specific logins (Admin, Shelter Staff, Adoptee),
# session handling, logout, and role-based dashboard access.

require 'rails_helper'

RSpec.describe 'Sessions', type: :request do
  fixtures :shelters, :users

  let(:adopter) { users(:one) }
  let(:staff) { users(:staff) }
  let(:shelter_admin) { users(:shelter_admin) }
  let(:admin) { users(:jacob_admin) }

  describe 'Specific login portals' do
    # Verify the dedicated Admin Login portal renders the proper heading.
    it 'renders the Admin Login portal' do
      get admin_login_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Admin Login')
    end

    # Verify the dedicated Shelter Staff Login portal renders the proper heading.
    it 'renders the Shelter Staff Login portal' do
      get shelter_staff_login_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Shelter Staff Login')
    end

    # Verify the dedicated Adoptee Login portal renders the proper heading.
    it 'renders the Adoptee Login portal' do
      get adoptee_login_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Adoptee Login')
    end
  end

  describe 'GET /login' do
    # Check that the main login page shows the basic login form and does not have the extra portal links.
    it 'returns a successful response and shows the login heading' do
      get login_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('<h1>Login</h1>')
    end

    it 'renders email and password form fields' do
      get login_path
      expect(response.body).to include('name="email"')
      expect(response.body).to include('name="password"')
    end

    it 'does not show extra portal login links' do
      get login_path
      expect(response.body).not_to include('Adoptee Login')
      expect(response.body).not_to include('Shelter Staff Login')
      expect(response.body).not_to include('Admin Login')
    end
  end

  describe 'POST /login' do
    context 'with valid admin credentials' do
      # Upon valid admin credentials, user is logged in and redirected directly to admin dashboard.
      it 'logs in the admin and redirects to admin dashboard' do
        post login_path, params: { email: admin.email, password: 'jsan97password' }
        expect(session[:user_id]).to eq(admin.id)
        expect(response).to redirect_to(admin_dashboard_path)
      end
    end

    context 'with valid adopter credentials' do
      # Non-admin users are logged in and redirected directly to their role dashboard.
      it 'logs in the adopter and redirects directly to dashboard' do
        post login_path, params: { email: adopter.email, password: 'secret123' }
        expect(session[:user_id]).to eq(adopter.id)
        expect(response).to redirect_to(dashboard_path)
      end
    end

    context 'with invalid password' do
      it 'does not log in the user and shows an error' do
        post login_path, params: { email: adopter.email, password: 'wrongpassword' }
        expect(session[:user_id]).to be_nil
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Invalid email or password.')
      end
    end

    context 'with non-existent email' do
      it 'does not log in and returns unprocessable entity' do
        post login_path, params: { email: 'nobody@example.com', password: 'secret123' }
        expect(session[:user_id]).to be_nil
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'DELETE /logout' do
    before do
      post login_path, params: { email: adopter.email, password: 'secret123' }
    end

    it 'logs out the user and clears the session' do
      delete logout_path
      expect(session[:user_id]).to be_nil
      expect(response).to redirect_to(root_path)
    end
  end

  describe 'navigation' do
    # Check that visitors only see clean Register and Login links on the top menu, and no extra portal links.
    it 'shows Register and Login, and hides Logout and extra portal links, when logged out' do
      get root_path
      expect(response).to have_http_status(:success)
      assert_select 'nav a[href=?]', register_path, text: 'Register'
      assert_select 'nav a[href=?]', login_path, text: 'Login'
      assert_select 'nav a[href=?]', logout_path, count: 0
      assert_select 'nav a[href=?]', adoptee_login_path, count: 0
      assert_select 'nav a[href=?]', shelter_staff_login_path, count: 0
      assert_select 'nav a[href=?]', admin_login_path, count: 0
    end

    it 'shows Logout, and hides Register and Login, when logged in' do
      post login_path, params: { email: adopter.email, password: 'secret123' }
      follow_redirect!
      expect(response).to have_http_status(:success)
      assert_select 'nav a[href=?]', logout_path, text: 'Logout'
      assert_select 'nav a[href=?]', register_path, count: 0
      assert_select 'nav a[href=?]', login_path, count: 0
    end

    [
      [:one, 'secret123', 'role-badge-adopter', 'Adopter'],
      [:staff, 'secret123', 'role-badge-shelter-staff', 'Shelter Staff'],
      [:shelter_admin, 'secret123', 'role-badge-shelter-admin', 'Shelter Admin'],
      [:jacob_admin, 'jsan97password', 'role-badge-admin', 'Admin']
    ].each do |fixture, password, css_class, label|
      it "shows a #{label} badge next to the welcome message" do
        user = users(fixture)
        post login_path, params: { email: user.email, password: password }
        follow_redirect!

        assert_select 'nav .app-welcome span', text: "Welcome, #{user.name}!"
        assert_select "nav .app-welcome span.#{css_class}", text: label
      end
    end

    it 'shows no role badge when logged out' do
      get root_path

      assert_select '.role-badge', count: 0
    end
  end

  describe 'Role-based dashboard routing' do
    context 'when user is not logged in' do
      it 'redirects to the login page with an alert' do
        get dashboard_path
        expect(response).to redirect_to(login_path)
        expect(flash[:alert]).to eq('Please log in to access this page.')
      end
    end

    context 'when logged in as an adopter' do
      before do
        post login_path, params: { email: adopter.email, password: 'secret123' }
      end

      it 'renders the regular user dashboard' do
        get dashboard_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include("Welcome to your account dashboard, #{adopter.name}.")
      end
    end

    context 'when logged in as shelter staff' do
      before do
        post login_path, params: { email: staff.email, password: 'secret123' }
      end

      it 'renders the shelter staff dashboard with assigned shelter details' do
        get dashboard_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Shelter Staff Dashboard')
        expect(response.body).to include(staff.shelter.name)
      end
    end

    context 'when logged in as a shelter admin' do
      before do
        post login_path, params: { email: shelter_admin.email, password: 'secret123' }
      end

      it 'renders the shelter admin dashboard with assigned shelter details' do
        get dashboard_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Shelter Admin Dashboard')
        expect(response.body).to include(shelter_admin.shelter.name)
      end
    end

    context 'when logged in as an admin' do
      before do
        post login_path, params: { email: admin.email, password: 'jsan97password' }
      end

      it 'redirects to the admin management dashboard' do
        get dashboard_path
        expect(response).to redirect_to(admin_dashboard_path)
      end
    end
  end
end
