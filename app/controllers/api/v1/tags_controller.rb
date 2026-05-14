module Api
  module V1
    class TagsController < ApplicationController
      def index
        tags = policy_scope(Tag).order(protected: :desc, name: :asc)
        render json: TagSerializer.new(tags).serializable_hash
      end
    end
  end
end
