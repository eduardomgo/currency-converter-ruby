require 'rails_helper'

RSpec.describe UsersController, type: :controller do
  before do
    allow_any_instance_of(ApplicationController).to receive(:authorization).and_return(true)
    allow_any_instance_of(ApplicationController).to receive(:authentication).and_return(true)
  end
  
  describe 'POST #create' do
    let(:valid_params) do
      {
        user: {
          name: 'Eduardo',
          email: 'eduardo@example.com',
          password: 'password123'
        }
      }
    end

    let(:invalid_params) do
      {
        user: {
          name: '',
          email: 'invalid',
          password: ''
        }
      }
    end

    context 'valid params' do
      it 'create new user' do
        expect {
          post :create, params: valid_params
        }.to change(User, :count).by(1)
      end

      it 'return 201 status (created)' do
        post :create, params: valid_params
        expect(response).to have_http_status(:created)
      end
    end

    context 'invalid params' do
      it 'do not create new user' do
        expect {
          post :create, params: invalid_params
        }.not_to change(User, :count)
      end

      it 'retorna status 422 (unprocessable entity)' do
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
