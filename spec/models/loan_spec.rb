# spec/models/loan_spec.rb

require "rails_helper"

RSpec.describe Loan, type: :model do
  subject(:loan) { described_class.new(amount: 1000, state: "SP") }

  describe "validations" do
    it { is_expected.to validate_presence_of(:amount) }

    it do
      is_expected.to validate_numericality_of(:amount)
        .is_greater_than(0)
    end

    it { is_expected.to validate_presence_of(:state) }

    it do
      is_expected.to validate_length_of(:state)
        .is_equal_to(2)
    end
  end

  describe "state validation" do
    it "accepts a valid brazilian state" do
      expect(loan).to be_valid
    end

    it "rejects an invalid state" do
      loan.state = "XX"

      expect(loan).not_to be_valid
      expect(loan.errors[:state]).to be_present
    end
  end

  describe "state normalization" do
    it "converts state to uppercase before validation" do
      loan.state = "sp"

      loan.valid?

      expect(loan.state).to eq("SP")
    end
  end
end
