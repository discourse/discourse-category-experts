import Component from "@glimmer/component";
import { service } from "@ember/service";
import CategoryExpertsFormKitSettings from "../../components/category-experts-form-kit-settings";

export default class CategoryExpertsSettings extends Component {
  @service siteSettings;

  <template>
    {{#if this.siteSettings.enable_category_experts}}
      <CategoryExpertsFormKitSettings
        @category={{@outletArgs.category}}
        @form={{@outletArgs.form}}
        @transientData={{@outletArgs.transientData}}
      />
    {{/if}}
  </template>
}
