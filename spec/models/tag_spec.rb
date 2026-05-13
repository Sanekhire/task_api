require "rails_helper"

RSpec.describe Tag, type: :model do
  it "normalizes and protects known medical tags" do
    tag = described_class.create!(name: " Отчетность ")

    expect(tag.name).to eq("отчетность")
    expect(tag).to be_protected
  end

  it "does not allow protected tags to be renamed" do
    tag = described_class.create!(name: "операции")

    tag.name = "операции архив"

    expect(tag).not_to be_valid
  end
end
