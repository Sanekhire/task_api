require "rails_helper"
require "fugit"

# rubocop:disable RSpec/DescribeClass
RSpec.describe "Solid Queue recurring schedule" do
  let(:config) do
    ActiveSupport::ConfigurationFile
      .parse(Rails.root.join("config/recurring.yml"))
      .deep_symbolize_keys
  end

  it "defines task event materialization schedules for development and production" do
    %i[development production].each do |environment|
      expect(config.dig(environment, :materialize_missed_task_events, :class)).to eq("TaskEvents::MaterializeMissedJob")
      expect(config.dig(environment, :materialize_planning_window_task_events, :class)).to eq("TaskEvents::MaterializeWindowJob")
    end
  end

  it "uses supported cron schedules at the beginning of the day" do
    %i[development production].each do |environment|
      missed_schedule = config.dig(environment, :materialize_missed_task_events, :schedule)
      window_schedule = config.dig(environment, :materialize_planning_window_task_events, :schedule)

      expect(Fugit.parse(missed_schedule, multi: :fail).original).to eq("0 0 * * *")
      expect(Fugit.parse(window_schedule, multi: :fail).original).to eq("0 0 * * 0")
    end
  end
end
# rubocop:enable RSpec/DescribeClass
