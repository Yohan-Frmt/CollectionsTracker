source "https://rubygems.org"
gem "rails", "~> 8.0.2", ">= 8.0.2.1"
gem "propshaft"
gem "pg"
gem "puma", ">= 5.0"
gem "jbuilder"
gem "tzinfo-data", platforms: %i[windows jruby]
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"
gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false
gem "devise", "~> 4.9"
gem "tailwindcss-ruby", "~> 4.1"
gem "tailwindcss-rails", "~> 4.4"
gem "importmap-rails", "~> 2.2"
gem "stimulus-rails", "~> 1.3"
gem 'httparty', "~> 0.23.2"

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "standard"
  gem "standard-rails"
  gem "factory_bot_rails"
  gem "dotenv-rails"
  gem "faker", "~> 3.5"
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
end
