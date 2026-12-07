import { click, visit } from "@ember/test-helpers";
import { test } from "qunit";
import { acceptance } from "discourse/tests/helpers/qunit-helpers";

acceptance("Category Experts - Advanced search", function (needs) {
  needs.user();
  needs.settings({
    enable_category_experts: true,
    show_category_expert_advanced_search_filters: true,
  });

  test("checkboxes follow the search term", async function (assert) {
    await visit("/search?q=with:category_expert_response");
    await click(".advanced-filters__toggle");

    assert.dom(".with-category-expert-response").isChecked();

    await click(".with-category-expert-response");

    assert.dom(".with-category-expert-response").isNotChecked();
    assert
      .dom("input.full-page-search")
      .doesNotIncludeValue("with:category_expert_response");
  });
});
