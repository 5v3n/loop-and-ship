require "rails_helper"

RSpec.describe "14 - Harbour photos", story: "CARD-14" do
  context "given a harbour with a photo" do
    let!(:harbour) do
      Harbour.create!(name: "Husum").tap do |h|
        h.photo.attach(io: file_fixture("husum.jpg").open, filename: "husum.jpg", content_type: "image/jpeg")
      end
    end

    it "shows the photo as a thumbnail in the harbour list" do
      get harbours_path
      expect(Nokogiri::HTML(response.body).css("[data-testid=harbour] img").first["src"]).to include("/representations/")
    end

    it "shows the photo in full width on the harbour's page" do
      get harbour_path(harbour)
      expect(Nokogiri::HTML(response.body).css("[data-testid=harbour-photo]").first["src"]).to include("/representations/")
    end
  end

  context "given a harbour without a photo" do
    it "shows the placeholder picture" do
      Harbour.create!(name: "Pellworm")
      get harbours_path
      expect(response.body).to include("harbour-placeholder")
    end
  end
end
