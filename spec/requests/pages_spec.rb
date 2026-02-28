require "rails_helper"

RSpec.describe "Pages" do
  describe "GET /" do
    it "returns the welcome page" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Hortavo")
    end
  end
end
