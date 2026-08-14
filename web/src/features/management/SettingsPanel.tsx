import React, { useState } from "react";
import { fetchNui } from "@/hook/fetchNui";
import { useNuiEvent } from "@/hook/nuiEvent";
import { useLocale } from "@/context/LocaleContext";
import { Select } from "@/components/Select";
import { Icon } from "@/components/Icon";
import type { LocaleTable, PublicSettings } from "@/types";

interface Props {
  settings: PublicSettings;
  frameworkOptions: string[];
  targetOptions: string[];
}

interface LocalePreviewPayload {
  locale: string;
  table: LocaleTable;
}

const LOCALE_LABELS: Record<string, string> = {
  en: "English",
  fr: "Français",
};

const SettingsPanel: React.FC<Props> = ({ settings, frameworkOptions, targetOptions }) => {
  const { t, setLocale } = useLocale();
  const [form, setForm] = useState(settings);
  const [dirty, setDirty] = useState(false);
  const [saved, setSaved] = useState(false);
  const [showAdminWebhook, setShowAdminWebhook] = useState(false);

  useNuiEvent<LocalePreviewPayload>("locale:preview", (data) => {
    if (data.locale === form.locale) {
      setLocale(data.table);
    }
  });

  const update = (patch: Partial<PublicSettings>) => {
    setForm((prev) => ({ ...prev, ...patch }));
    setDirty(true);
  };

  const handleLocaleChange = (locale: string) => {
    update({ locale });
    fetchNui("appointment-creator:previewLocale", { locale });
  };

  const handleSave = () => {
    fetchNui("appointment-creator:saveSettings", form);
    setDirty(false);
    setSaved(true);
    setTimeout(() => setSaved(false), 1500);
  };

  return (
    <div className="settings-panel">
      <div className="mgmt-field">
        <label>{t("settings.framework")}</label>
        <Select
          value={form.framework}
          options={frameworkOptions.map((o) => ({ value: o, label: o }))}
          onChange={(value) => update({ framework: value })}
        />
      </div>

      <div className="mgmt-field">
        <label>{t("settings.target")}</label>
        <Select
          value={form.target}
          options={targetOptions.map((o) => ({ value: o, label: o }))}
          onChange={(value) => update({ target: value })}
        />
      </div>

      <div className="mgmt-field">
        <label>{t("settings.locale")}</label>
        <Select
          value={form.locale}
          options={Object.entries(LOCALE_LABELS).map(([value, label]) => ({ value, label }))}
          onChange={handleLocaleChange}
        />
      </div>

      <label className="mgmt-toggle">
        <input type="checkbox" checked={form.debug} onChange={(e) => update({ debug: e.target.checked })} />
        <span>{t("settings.debug")}</span>
      </label>

      <label className="mgmt-toggle">
        <input
          type="checkbox"
          checked={form.notifications.notifyJobOnCreate}
          onChange={(e) => update({ notifications: { ...form.notifications, notifyJobOnCreate: e.target.checked } })}
        />
        <span>{t("settings.notify_job_on_create")}</span>
      </label>

      <div className="mgmt-field">
        <label>{t("settings.webhook_admin")}</label>
        <div className="webhook-input">
          <input
            type={showAdminWebhook ? "text" : "password"}
            value={form.webhooks.adminLogs}
            placeholder="https://discord.com/api/webhooks/111111111111111111/xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
            onChange={(e) => update({ webhooks: { ...form.webhooks, adminLogs: e.target.value } })}
          />
          <button type="button" onClick={() => setShowAdminWebhook((prev) => !prev)}>
            <Icon name={showAdminWebhook ? "eyeOff" : "eye"} size={13} />
          </button>
        </div>
      </div>

      <div className="mgmt-field">
        <label>{t("settings.ace_identifier")}</label>
        <input type="text" value={form.aceIdentifier} disabled />
      </div>

      <div className="settings-footer">
        <button className="mgmt-btn primary" onClick={handleSave} disabled={!dirty}>
          {t("settings.save")}
        </button>
        {saved && <span className="settings-saved">{t("settings.saved")}</span>}
      </div>
    </div>
  );
};

export default SettingsPanel;
