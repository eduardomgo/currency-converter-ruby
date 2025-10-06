README

Rails version 8.0.3
Ruby 3.4.4

Com Docker Compose:
Start the Docker daemon
Run: docker compose up --build in the terminal, WSL, or PowerShell

Sem Docker Compose:
Install the corresponding versions of Rails(8.0.3) and Ruby(3.4.4).
bundle install
rails db:create
rails db:migrate
rails s

Testes rodam com rspec:
bundle exec rspec

O arquivo .env-example contem todas as variáveis de ambiente que o projeto espera encontrar, crie um .env e as adicione. O projeto está usando a lib "dotenv".

A coleção do postman está na base do projeto, é o arquivo "Currency Converter.postman_collection.json".

Considerações finais

A rota de index de transações por usuário foi implementada como o pedido, enviando o user_id, mesmo que eu ache que não faz muito sentido o usuário poder ver as transações de outro usuário. Se a rota só pode ser acessada logado poderia simplesmente pegar o user_id pelo current_user.