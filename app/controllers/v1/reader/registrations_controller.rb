# frozen_string_literal: true

class V1::Reader::RegistrationsController < Devise::RegistrationsController
  before_action :required_params, only: [:create]

  respond_to :json

  # POST /v1/reader/sign_up
  def create
    build_resource(user_params.merge(reader_id: reader.id)).save!

    render(json: create_response_body(resource), status: :created)
  end

  private

  def required_params
    [:email, :password].each { |required_param| user_params.require(required_param) }
  end

  def user_params
    params.require(:data).require(:attributes).permit(:email, :password)
  end

  def create_response_body(resource)
    {
      data: {
        type: 'reader',
        attributes: { email: resource.email }
      },
      meta: { info: 'User created with success.' }
    }
  end

  def reader
    @reader ||= Reader.find_by!(email: user_params[:email])
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Reader not found', 'Reader', 'email')
  end
end
