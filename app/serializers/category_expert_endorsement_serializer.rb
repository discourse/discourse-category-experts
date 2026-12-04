# frozen_string_literal: true

class CategoryExpertEndorsementSerializer < ApplicationSerializer
  attributes :id, :user_id, :endorsed_user_id, :category_id
end
