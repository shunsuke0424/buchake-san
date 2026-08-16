source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.1.6"

gem "rails", "~> 7.0.4", ">= 7.0.4.3"

# アセットは Sprockets のみ。JS のエントリポイントは
# app/assets/javascripts/application.js の1本だけ（importmap / Turbo は未使用）。
gem "sprockets-rails"
gem "sassc-rails"

gem "mysql2", "~> 0.5"
gem "puma", "~> 5.0"

# has_secure_password 用
gem "bcrypt", "~> 3.1.7"

# jquery_ujs が link_to の method: / remote: true を処理している。
# 外すと投票・いいねの Ajax が動かなくなるので注意。
gem "jquery-rails"
gem "bootstrap"
gem "clipboard-rails"
gem "chartkick"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

group :development, :test do
  gem "debug", platforms: %i[ mri mingw x64_mingw ]
  gem "pry-rails"
  gem "pry-byebug"
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
  gem "webdrivers"
end
