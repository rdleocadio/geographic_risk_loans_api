# spec/services/loans/concentration_validator_spec.rb

require "rails_helper"

RSpec.describe Loans::ConcentrationValidator do
  describe "#valid?" do
    context "when portfolio is empty" do
      it "allows the first loan" do
        validator = described_class.new(amount: 1000, state: "SP")

        expect(validator.valid?).to be true
      end
    end

    context "when loan would exceed SP concentration limit" do
      it "rejects the loan" do
        Loan.create!(amount: 1000, state: "SP")

        validator = described_class.new(amount: 100, state: "SP")

        expect(validator.valid?).to be false
        expect(validator.error_message).to eq(
          "Loan rejected: SP would exceed the allowed concentration limit"
        )
      end
    end

    context "when loan would exceed default concentration limit" do
      it "rejects the loan" do
        Loan.create!(amount: 1000, state: "SP")

        validator = described_class.new(amount: 9000, state: "RJ")

        expect(validator.valid?).to be false
        expect(validator.error_message).to eq(
          "Loan rejected: RJ would exceed the allowed concentration limit"
        )
      end
    end

    context "when loan respects SP concentration limit" do
      it "allows the loan" do
        Loan.create!(amount: 1000, state: "SP")
        Loan.create!(amount: 1000, state: "RJ")
        Loan.create!(amount: 1000, state: "MG")
        Loan.create!(amount: 1000, state: "BA")
        Loan.create!(amount: 1000, state: "PR")
        Loan.create!(amount: 1000, state: "SC")
        Loan.create!(amount: 1000, state: "RS")
        Loan.create!(amount: 1000, state: "PE")
        Loan.create!(amount: 1000, state: "GO")
        Loan.create!(amount: 1000, state: "CE")

        validator = described_class.new(amount: 1000, state: "SP")

        expect(validator.valid?).to be true
      end
    end

    context "when amount is zero" do
      it "rejects the loan" do
        validator = described_class.new(amount: 0, state: "SP")

        expect(validator.valid?).to be false
        expect(validator.error_message).to eq("Amount must be greater than zero")
      end
    end
  end
end
