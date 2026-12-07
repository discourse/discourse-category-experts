import { withPluginApi } from "discourse/lib/plugin-api";

function initialize(api) {
  api.modifyClass(
    "component:search-advanced-options",
    (Superclass) =>
      class extends Superclass {
        _updateCategoryExpertTerm(checked, term) {
          let searchTerm = this.searchTerm || "";
          if (checked) {
            searchTerm += ` ${term}`;
          } else {
            searchTerm = searchTerm.replace(term, "");
          }
          this._updateSearchTerm(searchTerm);
        }

        updateWithCategoryExpertResponse() {
          this._updateCategoryExpertTerm(
            this.searchedTerms.withCategoryExpertResponse,
            "with:category_expert_response"
          );
        }

        updateIsCategoryExpertQuestion() {
          this._updateCategoryExpertTerm(
            this.searchedTerms.isCategoryExpertQuestion,
            "is:category_expert_question"
          );
        }

        updateWithoutCategoryExpertPost() {
          this._updateCategoryExpertTerm(
            this.searchedTerms.withoutCategoryExpertPost,
            "without:category_expert_post"
          );
        }

        updateWithUnapprovedPost() {
          this._updateCategoryExpertTerm(
            this.searchedTerms.withUnapprovedPost,
            "with:unapproved_ce_post"
          );
        }
      }
  );
}

export default {
  name: "category-experts-search",

  initialize() {
    withPluginApi(initialize);
  },
};
