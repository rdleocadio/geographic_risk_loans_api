# spec/requests/loans_spec.rb

require "rails_helper"

RSpec.describe "Loans API", type: :request do
  describe "POST /loans" do
    context "when the loan is valid" do
      it "creates the loan" do
        expect do
          post "/loans",
               params: {
                 loan: {
                   amount: 1000,
                   state: "SP"
                 }
               }
        end.to change(Loan, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context "when the state is invalid" do
      it "returns validation errors" do
        post "/loans",
             params: {
               loan: {
                 amount: 1000,
                 state: "XX"
               }
             }

        expect(response).to have_http_status(:unprocessable_content)

        body = JSON.parse(response.body)

        expect(body["errors"]).to include(
          "State is not included in the list"
        )
      end
    end

    context "when amount is zero" do
      it "returns a concentration validator error" do
        post "/loans",
             params: {
               loan: {
                 amount: 0,
                 state: "SP"
               }
             }

        expect(response).to have_http_status(:unprocessable_content)

        body = JSON.parse(response.body)

        expect(body["error"]).to eq(
          "Amount must be greater than zero"
        )
      end
    end

    context "when concentration limit is exceeded" do
      it "rejects the loan" do
        Loan.create!(
          amount: 1000,
          state: "SP"
        )

        post "/loans",
             params: {
               loan: {
                 amount: 100,
                 state: "SP"
               }
             }

        expect(response).to have_http_status(:unprocessable_content)

        body = JSON.parse(response.body)

        expect(body["error"]).to eq(
          "Loan rejected: SP would exceed the allowed concentration limit"
        )
      end
    end
  end
end
