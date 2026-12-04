# frozen_string_literal: true

describe "Reviewables - Category expert suggestion" do
  fab!(:current_user, :user)
  fab!(:other_user, :user)
  fab!(:category)
  fab!(:group)
  let(:modal) { PageObjects::Modals::Base.new }
  let(:review_page) { PageObjects::Pages::Review.new }

  before do
    SiteSetting.enable_category_experts = true
    SiteSetting.category_expert_suggestion_threshold = 1

    sign_in(current_user)
    category.custom_fields[CategoryExperts::CATEGORY_EXPERT_GROUP_IDS] = group.id.to_s
    category.custom_fields[CategoryExperts::CATEGORY_ACCEPTING_ENDORSEMENTS] = true
    other_user.user_stat.update!(post_count: 1)
    category.save!
  end

  it "can endorse users as category experts to place them in the review queue" do
    visit "/u/#{other_user.username_lower}"

    find(".category-expert-endorse-btn").click
    find(".category-endorsement-checkbox").click
    modal.click_primary_button

    expect(page).to have_css(
      ".category-expert-endorse-btn .category-expert-endorse-count",
      text: "+1",
    )
    expect(page).to have_css(".category-expert-endorse-btn .d-icon-thumbs-up")

    endorsement_button = find(".category-expert-endorse-btn")
    expect(endorsement_button["aria-label"]).to eq(I18n.t("js.category_experts.edit"))
    expect(endorsement_button).to have_no_css(".d-button-label")

    reviewable = ReviewableCategoryExpertSuggestion.find_by(created_by: current_user)
    expect(reviewable.status).to eq("pending")
    expect(reviewable.target_type).to eq("CategoryExpertEndorsement")
  end

  context "as an admin reviewing endorsements" do
    fab!(:current_user, :admin)

    it "can approve an endorsement" do
      # Approval kicks off a system PM that's slow enough to race the Capybara wait.
      allow(SystemMessage).to receive(:create_from_system_user)

      endorsement =
        Fabricate(:category_expert_endorsement, category: category, endorsed_user: other_user)
      visit "/review"

      reviewable = ReviewableCategoryExpertSuggestion.find_by(target: endorsement)
      expect(page).to have_css(".review-item[data-reviewable-id=\"#{reviewable.id}\"]")

      find(".category-expert-endorsement-approve-category-expert", text: /Approve/).click
      expect(modal).to have_content(group.name)
      find("#tap_tile_#{group.id}").click

      expect(review_page).to have_reviewable_with_approved_status(reviewable)
      expect(reviewable.reload.status).to eq("approved")
    end

    it "can reject an endorsement" do
      endorsement =
        Fabricate(:category_expert_endorsement, category: category, endorsed_user: other_user)
      visit "/review"

      reviewable = ReviewableCategoryExpertSuggestion.find_by(target: endorsement)
      expect(page).to have_css(".review-item[data-reviewable-id=\"#{reviewable.id}\"]")

      find(".category-expert-endorsement-deny-category-expert", text: /Ignore/).click

      expect(review_page).to have_reviewable_with_rejected_status(reviewable)
    end
  end
end
