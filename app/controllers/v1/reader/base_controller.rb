# frozen_string_literal: true

class V1::Reader::BaseController < ApplicationController
  before_action :authenticate_reader_user!
end
