/* eslint-disable ember/no-classic-components */
import Component from "@ember/component";
import { action, computed } from "@ember/object";
import { service } from "@ember/service";
import { tagName } from "@ember-decorators/component";
import DButton from "discourse/components/d-button";
import { i18n } from "discourse-i18n";
import EndorseUserModal from "./modal/endorse-user";

@tagName("")
export default class EndorsementButton extends Component {
  @service modal;

  disabled = true;
  user = null;
  categoriesAllowingEndorsements = null;

  init() {
    super.init(...arguments);

    if (
      !this.siteSettings.enable_category_experts ||
      !this.currentUser ||
      this.currentUser.id === this.user.id ||
      this.user.suspended
    ) {
      return;
    }

    this.set(
      "categoriesAllowingEndorsements",
      this.site.categories.filter((c) => c.allowingCategoryExpertEndorsements)
    );
    if (this.categoriesAllowingEndorsements.length) {
      this.set("disabled", false);
    }
  }

  @computed("user.category_expert_endorsements")
  get endorsements() {
    let category_ids = this.categoriesAllowingEndorsements.map((c) => c.id);

    return (this.user?.category_expert_endorsements || []).filter(
      (endorsement) => category_ids.includes(endorsement.category_id)
    );
  }

  @computed("endorsements")
  get endorsementsCount() {
    return this.endorsements.length;
  }

  @computed("endorsementsCount")
  get endorsementButtonLabel() {
    return this.endorsementsCount
      ? i18n("category_experts.edit")
      : i18n("category_experts.endorse");
  }

  @computed("endorsementsCount")
  get endorsementButtonTitle() {
    return this.endorsementsCount
      ? i18n("category_experts.existing_endorsements", {
          count: this.endorsementsCount,
        })
      : i18n("category_experts.endorse");
  }

  @action
  openEndorsementModal() {
    if (this.close) {
      this.close();
    }

    if (this.location) {
      this.appEvents.trigger("category-experts:endorse-clicked", {
        location: this.location,
        user_id: this.currentUser.id,
        endorsed_user_id: this.user.id,
      });
    }

    this.modal.show(EndorseUserModal, {
      model: {
        user: this.user,
        endorsements: this.endorsements,
        location: this.location,
      },
    });
  }

  <template>
    {{#unless this.disabled}}
      <DButton
        @action={{this.openEndorsementModal}}
        class="btn-default category-expert-endorse-btn"
        @icon="thumbs-up"
        @translatedAriaLabel={{this.endorsementButtonLabel}}
        @translatedTitle={{this.endorsementButtonTitle}}
      >
        <span aria-hidden="true">
          &#8203;
        </span>
        {{#if this.endorsementsCount}}
          <span class="category-expert-endorse-count">
            +{{this.endorsementsCount}}
          </span>
        {{/if}}
      </DButton>
    {{/unless}}
  </template>
}
