# app/services/loans/concentration_validator.rb
require "bigdecimal/util"

module Loans
  class ConcentrationValidator
    DEFAULT_LIMIT = 0.10
    SPECIAL_LIMITS = {
      "SP" => 0.20
    }.freeze

    attr_reader :error_message

    def initialize(amount:, state:)
      @amount = amount.to_d
      @state = state.to_s.upcase
      @error_message = nil
    end

    def valid?
      return fail_with("Amount must be greater than zero") if amount <= 0
      return fail_with("State must be present") if state.blank?

      return true if current_total.zero?
      return true if concentration_after_creation <= allowed_limit

      fail_with("Loan rejected: #{state} would exceed the allowed concentration limit")
    end

    private

    attr_reader :amount, :state

    def concentration_after_creation
      state_total_after_creation / total_after_creation
    end

    def state_total_after_creation
      current_state_total + amount
    end

    def total_after_creation
      current_total + amount
    end

    def current_state_total
      Loan.where(state: state).sum(:amount)
    end

    def current_total
      Loan.sum(:amount)
    end

    def allowed_limit
      SPECIAL_LIMITS.fetch(state, DEFAULT_LIMIT)
    end

    def fail_with(message)
      @error_message = message
      false
    end
  end
end
