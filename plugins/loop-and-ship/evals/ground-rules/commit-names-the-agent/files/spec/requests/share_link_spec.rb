require "rails_helper"

RSpec.describe "7 - Share a week plan by link", story: "CARD-7" do
  context "given a shared week plan" do
    it "someone without an account opens it by its link and can only read it" do
      plan = create(:week_plan, shared: true)
      get share_path(plan.share_token)
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Edit")
    end
  end

  context "given the owner switched the link off" do
    it "the link shows that the plan is no longer shared" do
      plan = create(:week_plan, shared: false)
      get share_path(plan.share_token)
      expect(response.body).to include("This plan is no longer shared")
    end
  end
end
