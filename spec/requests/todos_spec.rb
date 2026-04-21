# frozen_string_literal: true

require "rails_helper"

RSpec.describe("Dashboard", type: :request) do
  describe "GET /" do
    it "renders a successful response" do
      get root_path
      expect(response).to(be_successful)
      expect(response.body).to(include("Budget Tracker"))
    end
  end
end
