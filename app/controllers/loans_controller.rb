# app/controllers/loans_controller.rb

class LoansController < ApplicationController
  def create
    validator = Loans::ConcentrationValidator.new(
      amount: loan_params[:amount],
      state: loan_params[:state]
    )

    unless validator.valid?
      return render json: { error: validator.error_message }, status: :unprocessable_content
    end

    loan = Loan.new(loan_params)

    if loan.save
      render json: loan, status: :created
    else
      render json: { errors: loan.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def loan_params
    params.require(:loan).permit(:amount, :state)
  end
end
