# Currency Converter
## Overview
A simple currency conversion API built with Ruby on Rails 8.0.3. It follows standard REST conventions and includes authentication, validations, and RSpec test coverage.

The project uses an API key (configured via environment variables) to secure external requests. User authentication is handled through JWT tokens, which expire after 7 days.

Because the external API’s /latest endpoint does not specify how often its data is refreshed, no caching or persistence layer was implemented for exchange rates, saving those values without knowing their validity window could lead to inconsistencies. However, Redis is already configured in the project to support future caching once that interval is defined, allowing quick and safe implementation later.

## Prequisites
``` 
Rails 8.0.3
Ruby 3.4.4
```

## Quick Start
You can run the app either with Docker Compose or directly with Rails.

With Docker Compose:
Start the Docker daemon and run (on WSL or terminal):
```
docker compose up --build
```

Without Docker Compose:
Install the required versions of Ruby (3.4.4) and Rails (8.0.3), then run:
```
bundle install
rails db:create
rails db:migrate
rails s
```

## Tests
Run the test suite with RSpec:
``` 
bundle exec rspec
```
Unit and request specs are included to validate models, controllers, and authentication flow. The project also uses SimpleCov to measure test coverage. Reports are generated automatically under the coverage/ directory after running the tests.

## Environment

The .env-example file contains all required environment variables. The project uses the dotenv gem for configuration management.


## Documentation
API documentation was created using Postman. The collection file is available as Currency Converter.postman_collection.json.

## Final thougths

The /transactions index route includes a user_id parameter as per specification. In a real-world setup, this would typically rely on the authenticated current_user context instead.