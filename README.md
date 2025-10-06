README

Rails version 8.0.3
Ruby 3.4.4

Using Docker Compose:
Start the Docker daemon
Run: docker compose up --build in the terminal, WSL, or PowerShell

Without Docker Compose:
Install the corresponding versions of Rails(8.0.3) and Ruby(3.4.4).
bundle install
rails db:create
rails db:migrate
rails s

Tests are run with RSpec:
bundle exec rspec

The .env-example file contains all the environment variables expected by the project. I’m using the dotenv library.

The post collection is added on the base of the project, "Currency Converter.postman_collection.json".

The transactions route was implemented as requested, sending the user_id, although I believe it doesn’t make much sense for a user to be able to view other users’ transactions.