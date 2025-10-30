# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

puts "Finding user with id 1..."
user = User.find(1)

puts "Creating mangas fixture..."
50.times do
  Manga.create!(
    title: Faker::Book.title,
    author: Faker::Book.author,
    status: "Reading",
    rating: Faker::Number.between(from: 1, to: 5),
    notes: Faker::Lorem.paragraph,
    user: user
  )
end
