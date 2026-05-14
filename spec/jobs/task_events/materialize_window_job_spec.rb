require "rails_helper"

RSpec.describe TaskEvents::MaterializeWindowJob do
  it "materializes the default planning window for each user" do
    users = create_list(:user, 2)
    services = {}

    users.each do |user|
      services[user] = instance_spy(TaskEvents::MaterializeWindow)
      allow(TaskEvents::MaterializeWindow).to receive(:new).with(user:).and_return(services[user])
    end

    described_class.perform_now

    users.each do |user|
      expect(TaskEvents::MaterializeWindow).to have_received(:new).with(user:)
      expect(services[user]).to have_received(:call)
    end
  end

  it "materializes the default planning window for a selected user" do
    selected_user = create(:user)
    create(:user)
    service = instance_spy(TaskEvents::MaterializeWindow)

    allow(TaskEvents::MaterializeWindow).to receive(:new).with(user: selected_user).and_return(service)

    described_class.perform_now(selected_user.id)

    expect(TaskEvents::MaterializeWindow).to have_received(:new).with(user: selected_user)
    expect(service).to have_received(:call)
  end

  it "skips missing users" do
    allow(TaskEvents::MaterializeWindow).to receive(:new)

    described_class.perform_now(-1)

    expect(TaskEvents::MaterializeWindow).not_to have_received(:new)
  end
end
