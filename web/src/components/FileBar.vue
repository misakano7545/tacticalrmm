<template>
  <div>
    <q-list dense padding>
      <q-item clickable v-ripple :to="{ name: 'Dashboard' }" exact>
        <q-item-section avatar>
          <q-icon name="dashboard" />
        </q-item-section>
        <q-item-section>{{ $t("Dashboard") }}</q-item-section>
      </q-item>

      <!-- devices -->
      <q-item-label header class="nav-header">{{ $t("Devices") }}</q-item-label>
      <q-item clickable v-ripple @click="showInstallAgent = true">
        <q-item-section avatar><q-icon name="cloud_download" /></q-item-section>
        <q-item-section>{{ $t("Install Agent") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showDeployments">
        <q-item-section avatar><q-icon name="devices" /></q-item-section>
        <q-item-section>{{ $t("Manage Deployments") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showUpdateAgentsModal = true">
        <q-item-section avatar><q-icon name="system_update" /></q-item-section>
        <q-item-section>{{ $t("Update Agents") }}</q-item-section>
      </q-item>

      <!-- tools -->
      <q-item-label header class="nav-header">{{ $t("Tools") }}</q-item-label>
      <q-item clickable v-ripple @click="showBulkAction('command')">
        <q-item-section avatar><q-icon name="terminal" /></q-item-section>
        <q-item-section>{{ $t("Bulk Command") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showBulkAction('script')">
        <q-item-section avatar><q-icon name="code" /></q-item-section>
        <q-item-section>{{ $t("Bulk Script") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showBulkAction('patch')">
        <q-item-section avatar><q-icon name="build" /></q-item-section>
        <q-item-section>{{ $t("Bulk Patch Management") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showServerMaintenance = true">
        <q-item-section avatar
          ><q-icon name="miscellaneous_services"
        /></q-item-section>
        <q-item-section>{{ $t("Server Maintenance") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="clearCache">
        <q-item-section avatar><q-icon name="delete_sweep" /></q-item-section>
        <q-item-section>{{ $t("Clear Cache") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="bulkRecoverAgents">
        <q-item-section avatar><q-icon name="restore" /></q-item-section>
        <q-item-section>{{ $t("Recover All Agents") }}</q-item-section>
      </q-item>

      <!-- settings -->
      <q-item-label header class="nav-header">{{
        $t("Settings")
      }}</q-item-label>
      <q-item clickable v-ripple @click="showClientsManager">
        <q-item-section avatar><q-icon name="business" /></q-item-section>
        <q-item-section>{{ $t("Clients Manager") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showScriptManager">
        <q-item-section avatar><q-icon name="description" /></q-item-section>
        <q-item-section>{{ $t("Script Manager") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showAutomationManager">
        <q-item-section avatar><q-icon name="autorenew" /></q-item-section>
        <q-item-section>{{ $t("Automation Manager") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showAlertsManager">
        <q-item-section avatar
          ><q-icon name="notifications_active"
        /></q-item-section>
        <q-item-section>{{ $t("Alerts Manager") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showPermissionsManager">
        <q-item-section avatar><q-icon name="security" /></q-item-section>
        <q-item-section>{{ $t("Permissions Manager") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showAdminManager = true">
        <q-item-section avatar
          ><q-icon name="manage_accounts"
        /></q-item-section>
        <q-item-section>{{ $t("User Administration") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showEditCoreSettingsModal = true">
        <q-item-section avatar><q-icon name="settings" /></q-item-section>
        <q-item-section>{{ $t("Global Settings") }}</q-item-section>
      </q-item>
      <q-item v-if="!hosted" clickable v-ripple @click="showCodeSign = true">
        <q-item-section avatar><q-icon name="verified" /></q-item-section>
        <q-item-section>{{ $t("Code Signing") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showAddClientModal">
        <q-item-section avatar><q-icon name="add_business" /></q-item-section>
        <q-item-section>{{ $t("Add") }} {{ $t("Client") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showAddSiteModal">
        <q-item-section avatar
          ><q-icon name="add_location_alt"
        /></q-item-section>
        <q-item-section>{{ $t("Add") }} {{ $t("Site") }}</q-item-section>
      </q-item>

      <!-- reporting -->
      <q-item-label header class="nav-header">{{
        $t("Reporting")
      }}</q-item-label>
      <template
        v-if="
          $integrations &&
          $integrations.fileBarIntegrations &&
          $integrations.fileBarIntegrations.length > 0
        "
      >
        <q-item
          v-for="integration in $integrations.fileBarIntegrations"
          :key="integration.name"
          clickable
          v-ripple
          @click="
            integration.type === 'dialog'
              ? $q.dialog({ component: integration.component })
              : undefined
          "
          :to="integration.type === 'route' ? integration.uri : undefined"
        >
          <q-item-section avatar><q-icon name="insights" /></q-item-section>
          <q-item-section>{{ integration.name }}</q-item-section>
        </q-item>
      </template>
      <q-item
        v-else
        clickable
        v-ripple
        @click="
          notifyWarning(
            'Reporting feature requires a Tier 2 or higher sponsorship. Please check the docs for more info.',
            10000,
          )
        "
      >
        <q-item-section avatar><q-icon name="insights" /></q-item-section>
        <q-item-section>{{ $t("Reporting Manager") }}</q-item-section>
      </q-item>

      <!-- logs -->
      <q-item-label header class="nav-header">{{ $t("Logs") }}</q-item-label>
      <q-item clickable v-ripple @click="showAuditManager">
        <q-item-section avatar><q-icon name="history" /></q-item-section>
        <q-item-section>{{ $t("Audit Log") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showDebugLog">
        <q-item-section avatar><q-icon name="bug_report" /></q-item-section>
        <q-item-section>{{ $t("Debug Log") }}</q-item-section>
      </q-item>
      <q-item clickable v-ripple @click="showPendingActions">
        <q-item-section avatar
          ><q-icon name="pending_actions"
        /></q-item-section>
        <q-item-section>{{ $t("Pending Actions") }}</q-item-section>
      </q-item>

      <!-- help -->
      <template v-if="!hosted">
        <q-item-label header class="nav-header">{{ $t("Help") }}</q-item-label>
        <q-item clickable v-ripple @click="openHelp('docs')">
          <q-item-section avatar><q-icon name="menu_book" /></q-item-section>
          <q-item-section>{{ $t("Documentation") }}</q-item-section>
        </q-item>
        <q-item clickable v-ripple @click="openHelp('github')">
          <q-item-section avatar><q-icon name="code" /></q-item-section>
          <q-item-section>{{ $t("GitHub Repo") }}</q-item-section>
        </q-item>
        <q-item clickable v-ripple @click="openHelp('bug')">
          <q-item-section avatar
            ><q-icon name="report_problem"
          /></q-item-section>
          <q-item-section>{{ $t("Bug Report") }}</q-item-section>
        </q-item>
        <q-item clickable v-ripple @click="openHelp('feature')">
          <q-item-section avatar><q-icon name="lightbulb" /></q-item-section>
          <q-item-section>{{ $t("Feature Request") }}</q-item-section>
        </q-item>
        <q-item clickable v-ripple @click="openHelp('discord')">
          <q-item-section avatar><q-icon name="forum" /></q-item-section>
          <q-item-section>{{ $t("Join Discord") }}</q-item-section>
        </q-item>
      </template>
    </q-list>

    <!-- edit core settings modal -->
    <q-dialog v-model="showEditCoreSettingsModal">
      <EditCoreSettings @close="showEditCoreSettingsModal = false" />
    </q-dialog>
    <!-- Install Agents -->
    <div class="q-pa-md q-gutter-sm">
      <q-dialog v-model="showInstallAgent">
        <InstallAgent @close="showInstallAgent = false" />
      </q-dialog>
    </div>
    <!-- Update Agents Modal -->
    <div class="q-pa-md q-gutter-sm">
      <q-dialog
        v-model="showUpdateAgentsModal"
        maximized
        transition-show="slide-up"
        transition-hide="slide-down"
      >
        <UpdateAgents @close="showUpdateAgentsModal = false" />
      </q-dialog>
    </div>
    <!-- Admin Manager -->
    <div class="q-pa-md q-gutter-sm">
      <q-dialog v-model="showAdminManager">
        <AdminManager @close="showAdminManager = false" />
      </q-dialog>
    </div>
    <!-- Server Maintenance -->
    <q-dialog v-model="showServerMaintenance">
      <ServerMaintenance @close="showMaintenance = false" />
    </q-dialog>
    <!-- Code Sign -->
    <q-dialog v-model="showCodeSign">
      <CodeSign @close="showCodeSign = false" />
    </q-dialog>
  </div>
</template>

<script>
import mixins from "@/mixins/mixins";
import DialogWrapper from "@/components/ui/DialogWrapper.vue";
import DebugLog from "@/components/logs/DebugLog.vue";
import PendingActions from "@/components/logs/PendingActions.vue";
import ClientsManager from "@/components/clients/ClientsManager.vue";
import ClientsForm from "@/components/clients/ClientsForm.vue";
import SitesForm from "@/components/clients/SitesForm.vue";
import UpdateAgents from "@/components/modals/agents/UpdateAgents.vue";
import ScriptManager from "@/components/scripts/ScriptManager.vue";
import EditCoreSettings from "@/components/modals/coresettings/EditCoreSettings.vue";
import AlertsManager from "@/components/AlertsManager.vue";
import AutomationManager from "@/components/automation/AutomationManager.vue";
import AdminManager from "@/components/AdminManager.vue";
import InstallAgent from "@/components/modals/agents/InstallAgent.vue";
import AuditManager from "@/components/logs/AuditManager.vue";
import BulkAction from "@/components/modals/agents/BulkAction.vue";
import DeploymentTable from "@/components/clients/DeploymentTable.vue";
import ServerMaintenance from "@/components/modals/core/ServerMaintenance.vue";
import CodeSign from "@/components/modals/coresettings/CodeSign.vue";
import PermissionsManager from "@/components/accounts/PermissionsManager.vue";

// eslint-disable-next-line @typescript-eslint/no-unused-vars
import { notifyWarning } from "@/utils/notify";
import { t } from "@/i18n";

export default {
  name: "FileBar",
  mixins: [mixins],
  components: {
    UpdateAgents,
    EditCoreSettings,
    InstallAgent,
    AdminManager,
    ServerMaintenance,
    CodeSign,
  },
  data() {
    return {
      showServerMaintenance: false,
      showUpdateAgentsModal: false,
      showEditCoreSettingsModal: false,
      showAdminManager: false,
      showInstallAgent: false,
      showCodeSign: false,
    };
  },
  computed: {
    hosted() {
      return this.$store.state.hosted;
    },
  },
  methods: {
    clearCache() {
      this.$axios
        .get("/core/clearcache/")
        .then((r) => this.notifySuccess(r.data));
    },
    bulkRecoverAgents() {
      this.$q
        .dialog({
          title: t("Bulk Recover All Agents?"),
          message: t(
            "This will attempt to reinstall/repair the Tactical and Mesh Agents on all endpoints.",
          ),
          cancel: true,
        })
        .onOk(() => {
          this.$axios
            .get("/agents/bulkrecovery/")
            .then((r) => this.notifySuccess(r.data));
        });
    },
    openHelp(mode) {
      let url;
      switch (mode) {
        case "github":
          url = "https://github.com/amidaware/tacticalrmm/";
          break;
        case "docs":
          url = "https://docs.tacticalrmm.com";
          break;
        case "bug":
          url =
            "https://github.com/amidaware/tacticalrmm/issues/new?template=bug_report.md";
          break;
        case "feature":
          url =
            "https://github.com/amidaware/tacticalrmm/issues/new?template=feature_request.md";
          break;
        case "discord":
          url = "https://discord.gg/upGTkWp";
          break;
      }
      window.open(url, "_blank");
    },
    showAutomationManager() {
      this.$q.dialog({
        component: AutomationManager,
      });
    },
    showAlertsManager() {
      this.$q.dialog({
        component: AlertsManager,
      });
    },
    showClientsManager() {
      this.$q
        .dialog({
          component: ClientsManager,
        })
        .onDismiss(() => this.$store.dispatch("refreshDashboard", true));
    },
    showAddClientModal() {
      this.$q
        .dialog({
          component: ClientsForm,
        })
        .onOk(() => this.$store.dispatch("loadTree"));
    },
    showAddSiteModal() {
      this.$q
        .dialog({
          component: SitesForm,
        })
        .onOk(() => this.$store.dispatch("loadTree"));
    },
    showPermissionsManager() {
      this.$q.dialog({
        component: PermissionsManager,
      });
    },
    showAuditManager() {
      this.$q.dialog({
        component: DialogWrapper,
        componentProps: {
          vuecomponent: AuditManager,
          noCard: true,
          componentProps: {
            modal: true,
          },
          dialogProps: {
            maximized: true,
            ["transition-show"]: "slide-up",
            ["transition-hide"]: "slide-down",
          },
        },
      });
    },
    showScriptManager() {
      this.$q.dialog({
        component: ScriptManager,
      });
    },
    showBulkAction(mode) {
      this.$q.dialog({
        component: BulkAction,
        componentProps: {
          mode: mode,
        },
      });
    },
    showDebugLog() {
      this.$q.dialog({
        component: DialogWrapper,
        componentProps: {
          vuecomponent: DebugLog,
          noCard: true,
          componentProps: {
            modal: true,
          },
          dialogProps: {
            maximized: true,
            ["transition-show"]: "slide-up",
            ["transition-hide"]: "slide-down",
          },
        },
      });
    },
    showPendingActions() {
      this.$q.dialog({
        component: PendingActions,
      });
    },
    showDeployments() {
      this.$q.dialog({
        component: DeploymentTable,
      });
    },
  },
};
</script>

<style scoped>
.nav-header {
  font-size: 11px;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  color: #8c8c8c;
  padding-top: 12px;
}
</style>
