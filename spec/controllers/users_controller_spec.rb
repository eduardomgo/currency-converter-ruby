require 'rails_helper'

RSpec.describe UsersController, type: :controller do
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
          request.headers.merge!(api_key_header)
          post :create, params: valid_params
        }.to change(User, :count).by(1)
      end

      it 'return 201 status (created)' do
        request.headers.merge!(api_key_header)
        post :create, params: valid_params
        expect(response).to have_http_status(:created)
      end
    end

    context 'invalid params' do
      it 'do not create new user' do
        expect {
          request.headers.merge!(api_key_header)
          post :create, params: invalid_params
        }.not_to change(User, :count)
      end

      it 'retorna status 422 (unprocessable entity)' do
        request.headers.merge!(api_key_header)
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
