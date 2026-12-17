# frozen_string_literal: true

# Loads demo data for the shelter side of PetConnect: three shelters, shelter admins, staff,
# adopters, 19 pets with sample photos, and 11 adoption applications. It includes the sample
# data from db/seeds.rb, so production gets the same data. The seeds skip production.
#
# Safe to run more than once. Each record is matched by a key (shelter name, user email,
# shelter and pet name, or user and pet). A record is created only when nothing matches.
# Existing rows stay as they are, except that a pet with no image gets its sample image.
#
# This writes the join table with plain SQL and uses its own small model classes. It skips
# app code and model callbacks, such as the adoption status mailer.
#
# Password for accounts it creates: DEMO_SEED_PASSWORD if set, otherwise 'password123'
# (same as db/seeds.rb).
#
# Rollback leaves the data in place.
class SeedShelterDemoData < ActiveRecord::Migration[8.1] # rubocop:disable Metrics/ClassLength
  # db/seeds.rb also creates this shelter.
  SEED_OWNED_SHELTER = 'Austin Animal Center'
  AGGIELAND = 'Aggieland Pet Shelter'
  HILL_COUNTRY = 'Hill Country Paws Rescue'

  SHELTERS = [
    { name: SEED_OWNED_SHELTER, address: '7201 Levander Loop, Austin, TX 78702',
      phone: '512-978-0500', email: 'aac@austintexas.gov' },
    { name: AGGIELAND, address: '4100 Texas Ave, College Station, TX 77840',
      phone: '979-555-0142', email: 'hello@aggielandpets.example' },
    { name: HILL_COUNTRY, address: '200 Demo Ranch Road, Fredericksburg, TX 78624',
      phone: '830-555-0177', email: 'adopt@hillcountrypaws.example' }
  ].freeze

  # role: shelter_admin, shelter_staff, adopter, or admin (site admin)
  # shelter: primary shelter for staff and shelter admins
  # member_of: shelters an adopter belongs to (the shelters_users table)
  USERS = [
    { name: 'Dana Demo Admin', email: 'demo.admin@example.com', role: 'admin' },

    { name: 'Avery Austin Admin', email: 'avery.austin.admin@example.com',
      role: 'shelter_admin', shelter: SEED_OWNED_SHELTER },
    { name: 'Taylor Staff', email: 'taylor.austin@example.com',
      role: 'shelter_staff', shelter: SEED_OWNED_SHELTER },
    { name: 'Sam Austin Staff', email: 'sam.austin@example.com',
      role: 'shelter_staff', shelter: SEED_OWNED_SHELTER },

    { name: 'Jamie Aggieland Admin', email: 'jamie.aggieland.admin@example.com',
      role: 'shelter_admin', shelter: AGGIELAND },
    { name: 'Riley Staff', email: 'riley.aggieland@example.com',
      role: 'shelter_staff', shelter: AGGIELAND },
    { name: 'Drew Aggieland Staff', email: 'drew.aggieland@example.com',
      role: 'shelter_staff', shelter: AGGIELAND },

    { name: 'Harper Hill Country Admin', email: 'harper.hillcountry.admin@example.com',
      role: 'shelter_admin', shelter: HILL_COUNTRY },

    { name: 'Casey Adopter', email: 'casey@example.com', role: 'adopter', member_of: [SEED_OWNED_SHELTER] },
    { name: 'Morgan Adopter', email: 'morgan@example.com', role: 'adopter', member_of: [AGGIELAND] },
    { name: 'Quinn Adopter', email: 'quinn@example.com', role: 'adopter', member_of: [SEED_OWNED_SHELTER, AGGIELAND] },
    { name: 'Jordan Adopter', email: 'jordan@example.com', role: 'adopter',
      member_of: [SEED_OWNED_SHELTER, HILL_COUNTRY] },
    { name: 'Sky Adopter', email: 'sky@example.com', role: 'adopter' }
  ].freeze

  # Sample photos from Wikimedia Commons, as 960px thumbnails of 60 to 350 KB each.
  WM = 'https://upload.wikimedia.org/wikipedia/commons'
  IMAGES = {
    buddy: "#{WM}/thumb/f/f8/Labrador-retriever.jpg/960px-Labrador-retriever.jpg",
    luna: "#{WM}/thumb/3/36/A_domestic_shorthair_tortie-tabby_cat.jpg/960px-A_domestic_shorthair_tortie-tabby_cat.jpg",
    milo: "#{WM}/thumb/d/de/Fat_Beagle.jpg/960px-Fat_Beagle.jpg",
    cleo: "#{WM}/thumb/8/87/Siam_chocolate_point.jpg/960px-Siam_chocolate_point.jpg",
    copper: "#{WM}/thumb/7/75/Black_Labrador_Retriever_Resting_on_the_Floor.jpg/" \
            '960px-Black_Labrador_Retriever_Resting_on_the_Floor.jpg',
    pepper: "#{WM}/thumb/2/2d/Chihuahua_qui_profite_du_soleil.jpg/960px-Chihuahua_qui_profite_du_soleil.jpg",
    mochi: "#{WM}/6/67/Ragdoll_cat_Zhan.jpg",
    tank: "#{WM}/thumb/a/a0/000_American_Pit_Bull_Terrier.jpg/960px-000_American_Pit_Bull_Terrier.jpg",
    clover: "#{WM}/thumb/5/53/Grey_Holland_Lop_rabbit.jpg/960px-Grey_Holland_Lop_rabbit.jpg",
    oliver: "#{WM}/thumb/b/bd/Cautious_Tabby_Red_Cat.jpg/960px-Cautious_Tabby_Red_Cat.jpg",
    maverick: "#{WM}/thumb/1/15/German_shepherd_enjoying_the_sun.jpg/960px-German_shepherd_enjoying_the_sun.jpg",
    daisy: "#{WM}/thumb/6/68/Pembroke_Welsh_Corgi_Tank.jpg/960px-Pembroke_Welsh_Corgi_Tank.jpg",
    smokey: "#{WM}/thumb/7/72/Russian_Blue_Cat_American_type.jpg/960px-Russian_Blue_Cat_American_type.jpg",
    poppy: "#{WM}/thumb/c/cd/Calico_cat%2C_Lebanon_8.jpg/960px-Calico_cat%2C_Lebanon_8.jpg",
    rocky: "#{WM}/thumb/3/32/Boxer_%28dog%29_%2C_Iran_08.jpg/960px-Boxer_%28dog%29_%2C_Iran_08.jpg",
    hazel: "#{WM}/thumb/3/3d/Guinea_pig_%28Cavia_porcellus%29.jpg/960px-Guinea_pig_%28Cavia_porcellus%29.jpg",
    willow: "#{WM}/thumb/5/56/Australian_shepherd_%284320397449%29.jpg/960px-Australian_shepherd_%284320397449%29.jpg",
    ziggy: "#{WM}/thumb/b/b5/Maine_Coon_cat_%22Mitts%22.jpg/960px-Maine_Coon_cat_%22Mitts%22.jpg",
    penny: "#{WM}/thumb/0/03/Dachshund_Buda_Texas_Weiner_Dog_Races_2023.jpg/960px-Dachshund_Buda_Texas_Weiner_Dog_Races_2023.jpg"
  }.freeze

  # Buddy, Luna, Milo, and Cleo come from db/seeds.rb and stay available. The other pets
  # show pending and adopted statuses.
  PETS = {
    SEED_OWNED_SHELTER => [
      { name: 'Buddy', species: 'Dog', breed: 'Labrador', age: 3, sex: 'Male', size: 'Large',
        description: 'Friendly dog who loves walks.', adoption_status: 'available', image_url: IMAGES[:buddy] },
      { name: 'Luna', species: 'Cat', breed: 'Domestic Shorthair', age: 2, sex: 'Female', size: 'Small',
        description: 'Quiet cat who likes sunny windows.', adoption_status: 'available', image_url: IMAGES[:luna] },
      { name: 'Copper', species: 'Dog', breed: 'Black Labrador', age: 9, sex: 'Male', size: 'Large',
        description: 'Gentle senior who is already house trained.',
        adoption_status: 'pending', image_url: IMAGES[:copper] },
      { name: 'Pepper', species: 'Dog', breed: 'Chihuahua Mix', age: 1, sex: 'Female', size: 'Small',
        description: 'Playful puppy still learning leash manners.',
        adoption_status: 'available', image_url: IMAGES[:pepper] },
      { name: 'Mochi', species: 'Cat', breed: 'Ragdoll', age: 4, sex: 'Female', size: 'Medium',
        description: 'Affectionate and relaxed. Goes limp when you pick her up.',
        adoption_status: 'available', image_url: IMAGES[:mochi] },
      { name: 'Tank', species: 'Dog', breed: 'Pit Bull Terrier Mix', age: 6, sex: 'Male', size: 'Large',
        description: 'Big softie who loves belly rubs and slow walks.',
        adoption_status: 'pending', image_url: IMAGES[:tank] },
      { name: 'Clover', species: 'Rabbit', breed: 'Holland Lop', age: 2, sex: 'Female', size: 'Small',
        description: 'Curious bunny that is comfortable being handled.',
        adoption_status: 'available', image_url: IMAGES[:clover] },
      { name: 'Oliver', species: 'Cat', breed: 'Tabby', age: 7, sex: 'Male', size: 'Medium',
        description: 'Adopted last month. Listing kept to show an adopted pet.',
        adoption_status: 'adopted', image_url: IMAGES[:oliver] }
    ],
    AGGIELAND => [
      { name: 'Milo', species: 'Dog', breed: 'Beagle', age: 4, sex: 'Male', size: 'Medium',
        description: 'Curious beagle who enjoys the yard.', adoption_status: 'available', image_url: IMAGES[:milo] },
      { name: 'Cleo', species: 'Cat', breed: 'Siamese', age: 1, sex: 'Female', size: 'Small',
        description: 'Playful kitten who greets visitors.', adoption_status: 'available', image_url: IMAGES[:cleo] },
      { name: 'Maverick', species: 'Dog', breed: 'German Shepherd', age: 4, sex: 'Male', size: 'Large',
        description: 'Smart and loyal. Needs an active owner.',
        adoption_status: 'available', image_url: IMAGES[:maverick] },
      { name: 'Daisy', species: 'Dog', breed: 'Pembroke Welsh Corgi', age: 2, sex: 'Female', size: 'Medium',
        description: 'Sweet and bossy in equal measure. Gets along with other dogs.',
        adoption_status: 'available', image_url: IMAGES[:daisy] },
      { name: 'Smokey', species: 'Cat', breed: 'Russian Blue', age: 3, sex: 'Male', size: 'Medium',
        description: 'Shy at first, then very cuddly.', adoption_status: 'pending', image_url: IMAGES[:smokey] },
      { name: 'Poppy', species: 'Cat', breed: 'Calico', age: 1, sex: 'Female', size: 'Small',
        description: 'Kitten with plenty of energy. Would love a playmate.',
        adoption_status: 'available', image_url: IMAGES[:poppy] },
      { name: 'Rocky', species: 'Dog', breed: 'Boxer Mix', age: 8, sex: 'Male', size: 'Large',
        description: 'Retired couch potato. Adopted, listing kept to show an adopted pet.',
        adoption_status: 'adopted', image_url: IMAGES[:rocky] },
      { name: 'Hazel', species: 'Guinea Pig', breed: nil, age: 1, sex: 'Female', size: 'Small',
        description: 'Chatty guinea pig who loves fresh greens.',
        adoption_status: 'available', image_url: IMAGES[:hazel] }
    ],
    HILL_COUNTRY => [
      { name: 'Willow', species: 'Dog', breed: 'Australian Shepherd', age: 2, sex: 'Female', size: 'Medium',
        description: 'Herding instincts and endless energy. Great hiking partner.',
        adoption_status: 'available', image_url: IMAGES[:willow] },
      { name: 'Ziggy', species: 'Cat', breed: 'Maine Coon Mix', age: 5, sex: 'Male', size: 'Large',
        description: 'Fluffy gentle giant who follows you from room to room.',
        adoption_status: 'available', image_url: IMAGES[:ziggy] },
      { name: 'Penny', species: 'Dog', breed: 'Dachshund Mix', age: 3, sex: 'Female', size: 'Small',
        description: 'Spunky and food motivated, which makes training easy.',
        adoption_status: 'pending', image_url: IMAGES[:penny] }
    ]
  }.freeze

  # The first five match db/seeds.rb. Each pet is a [shelter name, pet name] pair.
  APPLICATIONS = [
    { user: 'casey@example.com', pet: [SEED_OWNED_SHELTER, 'Buddy'], status: 'Submitted', housing_type: 'House',
      household_description: 'Two adults and a fenced yard.', previous_pet_experience: 'Raised a labrador.' },
    { user: 'casey@example.com', pet: [SEED_OWNED_SHELTER, 'Luna'], status: 'Under Review', housing_type: 'House',
      household_description: 'Two adults and a fenced yard.', previous_pet_experience: 'Also lived with a cat.' },
    { user: 'morgan@example.com', pet: [AGGIELAND, 'Milo'], status: 'Submitted', housing_type: 'Apartment',
      household_description: 'One adult in a pet-friendly apartment.', previous_pet_experience: 'Fostered dogs in college.' },
    { user: 'quinn@example.com', pet: [SEED_OWNED_SHELTER, 'Luna'], status: 'Approved', housing_type: 'House',
      household_description: 'Family with one child.', previous_pet_experience: 'Had cats growing up.' },
    { user: 'quinn@example.com', pet: [AGGIELAND, 'Cleo'], status: 'Under Review', housing_type: 'House',
      household_description: 'Family with one child.', previous_pet_experience: 'Had cats growing up.' },

    { user: 'casey@example.com', pet: [SEED_OWNED_SHELTER, 'Pepper'], status: 'Withdrawn', housing_type: 'House',
      household_description: 'Two adults and a fenced yard.', previous_pet_experience: 'Raised a labrador.' },
    { user: 'morgan@example.com', pet: [SEED_OWNED_SHELTER, 'Copper'], status: 'Approved', housing_type: 'Apartment',
      household_description: 'One adult, ground floor apartment near a park.',
      previous_pet_experience: 'Fostered dogs in college.' },
    { user: 'quinn@example.com', pet: [AGGIELAND, 'Maverick'], status: 'Denied', housing_type: 'House',
      household_description: 'Family with one child and a small yard.',
      previous_pet_experience: 'Had cats growing up.' },
    { user: 'jordan@example.com', pet: [AGGIELAND, 'Maverick'], status: 'Submitted', housing_type: 'House',
      household_description: 'Two adults, large fenced yard, work from home.',
      previous_pet_experience: 'Owned two shepherds.' },
    { user: 'jordan@example.com', pet: [HILL_COUNTRY, 'Willow'], status: 'Under Review', housing_type: 'House',
      household_description: 'Two adults, large fenced yard, work from home.',
      previous_pet_experience: 'Owned two shepherds.' },
    { user: 'sky@example.com', pet: [AGGIELAND, 'Smokey'], status: 'Approved', housing_type: 'Apartment',
      household_description: 'One adult in a quiet apartment.', previous_pet_experience: 'Grew up with cats.' }
  ].freeze

  class DemoShelter < ActiveRecord::Base
    self.table_name = 'shelters'
  end

  class DemoUser < ActiveRecord::Base
    self.table_name = 'users'
  end

  class DemoPet < ActiveRecord::Base
    self.table_name = 'pets'
  end

  class DemoApplication < ActiveRecord::Base
    self.table_name = 'adoption_applications'
  end

  MODELS = [DemoShelter, DemoUser, DemoPet, DemoApplication].freeze

  def up # rubocop:disable Metrics/CyclomaticComplexity
    return if Rails.env.test?

    MODELS.each(&:reset_column_information)

    shelter_ids = SHELTERS.to_h { |attrs| [attrs[:name], ensure_shelter(attrs)] }
    user_ids = USERS.to_h { |attrs| [attrs[:email], ensure_user(attrs, shelter_ids)] }
    pet_ids = {}
    PETS.each do |shelter_name, pets|
      pets.each { |attrs| pet_ids[[shelter_name, attrs[:name]]] = ensure_pet(shelter_ids.fetch(shelter_name), attrs) }
    end
    APPLICATIONS.each { |attrs| ensure_application(attrs, user_ids, pet_ids) }
  end

  # Rollback leaves the data in place.
  def down; end

  private

  def ensure_shelter(attrs)
    existing = DemoShelter.find_by(name: attrs[:name])
    return existing.id if existing

    DemoShelter.create!(attrs.merge(timestamps)).id
  end

  def ensure_user(attrs, shelter_ids)
    user = DemoUser.find_by(email: attrs[:email])
    user ||= DemoUser.create!(
      name: attrs[:name], email: attrs[:email], role: attrs[:role],
      shelter_id: attrs[:shelter] && shelter_ids.fetch(attrs[:shelter]),
      password_digest: password_digest, **timestamps
    )

    Array(attrs[:member_of]).each { |name| ensure_membership(user.id, shelter_ids.fetch(name)) }
    user.id
  end

  def ensure_membership(user_id, shelter_id)
    return if count_rows('shelters_users', shelter_id: shelter_id, user_id: user_id).positive?

    execute("INSERT INTO shelters_users (shelter_id, user_id) VALUES (#{shelter_id.to_i}, #{user_id.to_i})")
  end

  # Creates the pet if it does not exist. An existing pet keeps its data, but gets the
  # sample image if it has none.
  def ensure_pet(shelter_id, attrs)
    pet = DemoPet.find_by(shelter_id: shelter_id, name: attrs[:name])
    if pet
      pet.update!(image_url: attrs[:image_url]) if pet.image_url.blank?
      return pet.id
    end

    DemoPet.create!(attrs.merge(shelter_id: shelter_id, **timestamps)).id
  end

  def ensure_application(attrs, user_ids, pet_ids)
    user_id = user_ids.fetch(attrs[:user])
    pet_id = pet_ids.fetch(attrs[:pet])
    return if DemoApplication.exists?(user_id: user_id, pet_id: pet_id)

    DemoApplication.create!(
      attrs.slice(:status, :housing_type, :household_description, :previous_pet_experience)
           .merge(user_id: user_id, pet_id: pet_id, submitted_at: Time.current, **timestamps)
    )
  end

  def count_rows(table, conditions)
    where = conditions.map { |column, value| "#{column} = #{value.to_i}" }.join(' AND ')
    select_value("SELECT COUNT(*) FROM #{table} WHERE #{where}").to_i
  end

  def timestamps
    now = Time.current
    { created_at: now, updated_at: now }
  end

  # Hashes the password the same way User#password= does: Argon2 if installed, otherwise BCrypt.
  def password_digest
    @password_digest ||= begin
      password = ENV['DEMO_SEED_PASSWORD'].presence || 'password123'
      begin
        require 'argon2'
        Argon2::Password.create(password)
      rescue LoadError
        require 'bcrypt'
        BCrypt::Password.create(password).to_s
      end
    end
  end
end
