# Create sample users
def create_users
  users_data = [
    {
      email: "test@example.com",
      name: "Mehmet Özkan",
      password: "secret123",
      password_confirmation: "secret123"
    },
    {
      email: "user@test.com",
      name: "Anna Schmidt",
      password: "secret123",
      password_confirmation: "secret123"
    },
    {
      email: "ahmet.yilmaz@email.com",
      name: "Ahmet Yılmaz",
      password: "secret123",
      password_confirmation: "secret123"
    },
    {
      email: "sophie.mueller@email.com",
      name: "Sophie Müller",
      password: "secret123",
      password_confirmation: "secret123"
    },
    {
      email: "fatma.demir@email.com",
      name: "Fatma Demir",
      password: "secret123",
      password_confirmation: "secret123"
    },
    {
      email: "thomas.weber@email.com",
      name: "Thomas Weber",
      password: "secret123",
      password_confirmation: "secret123"
    }
  ]

  users_data.each do |user_data|
    user = User.create!(
      email: user_data[:email],
      name: user_data[:name],
      password: user_data[:password],
      password_confirmation: user_data[:password_confirmation]
    )
    puts "Created user: #{user.email}"
  end

  # Subscribe the first user to the first school
  first_school = School.first
  first_user = User.first
  if first_school && !first_user.subscribed_to?(first_school)
    first_user.subscribe_to(first_school)
    puts "Subscribed #{first_user.email} to #{first_school.name}"
  end
end
