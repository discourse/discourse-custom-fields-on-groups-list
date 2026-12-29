import Component from "@glimmer/component";
import { action } from "@ember/object";
import TableHeaderToggle from "discourse/components/table-header-toggle";
import { getOwnerWithFallback } from "discourse/lib/get-owner";
import { USER_FIELD_PREFIX } from "../initializers/discourse-custom-fields-on-groups-list";
import getFieldTitle from "../lib/get-field-title";

export default class TableHeaderRenderer extends Component {
  idsToShow = settings.user_custom_field_ids_to_show
    .split("|")
    .map((id) => parseInt(id, 10));
  filteredUserFields = this.args.userFields.filter((field) =>
    this.idsToShow.includes(field.id)
  );

  fieldNameToFieldIdMap = this.filteredUserFields.reduce((acc, field) => {
    acc[getFieldTitle(field)] = `${USER_FIELD_PREFIX}${field.id}`;
    return acc;
  }, {});
  fieldIdToFieldNameMap = this.filteredUserFields.reduce((acc, field) => {
    acc[`${USER_FIELD_PREFIX}${field.id}`] = getFieldTitle(field);
    return acc;
  }, {});

  _groupIndexController = null;

  constructor() {
    super(...arguments);
    const owner = getOwnerWithFallback(this);
    this._groupIndexController =
      owner.lookup("controller:group/index") ??
      owner.lookup("controller:group-index");
  }

  get order() {
    return this.fieldIdToFieldNameMap[this.args.order];
  }

  set order(order) {
    this._groupIndexController.set("order", this.fieldNameToFieldIdMap[order]);
  }

  get asc() {
    return this.args.asc;
  }

  set asc(asc) {
    this._groupIndexController.set("asc", asc);
  }

  @action
  updateOrder(field, asc) {
    this.order = field;
    this.asc = asc;
  }

  <template>
    {{#each this.filteredUserFields as |userField|}}
      <TableHeaderToggle
        @onToggle={{this.updateOrder}}
        @order={{this.order}}
        @asc={{this.asc}}
        @translated={{true}}
        @field={{getFieldTitle userField}}
        @automatic={{false}}
        class="directory-table__column-header--user-field-{{userField.id}}"
      />
    {{/each}}
  </template>
}
