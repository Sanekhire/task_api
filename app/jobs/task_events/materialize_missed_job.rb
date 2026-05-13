module TaskEvents
  class MaterializeMissedJob < ApplicationJob
    queue_as :default

    def perform(user_id = nil)
      users = user_id ? User.where(id: user_id) : User.all
      users.find_each { |user| MaterializeMissed.new(user:).call }
    end
  end
end
