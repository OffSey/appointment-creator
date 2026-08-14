import "./style.scss";
import React, { useState } from "react";
import { useNuiEvent } from "@/hook/nuiEvent";
import { fetchNui } from "@/hook/fetchNui";
import { useLocale } from "@/context/LocaleContext";
import { Icon } from "@/components/Icon";
import PointsList from "./PointsList";
import PointWizard from "./PointWizard";
import SettingsPanel from "./SettingsPanel";
import type { ActionResult, AppointmentPoint, ManagementBootstrap } from "@/types";

type Tab = "points" | "settings";

const Management: React.FC = () => {
  const { t, setLocale } = useLocale();
  const [visible, setVisible] = useState(false);
  const [tab, setTab] = useState<Tab>("points");
  const [bootstrap, setBootstrap] = useState<ManagementBootstrap | null>(null);
  const [wizardOpen, setWizardOpen] = useState(false);
  const [editingPoint, setEditingPoint] = useState<AppointmentPoint | null>(null);
  const [placing, setPlacing] = useState(false);

  useNuiEvent<ManagementBootstrap>("management:open", (data) => {
    setLocale(data.locale);
    setBootstrap(data);
    setVisible(true);
    setTab("points");
    setWizardOpen(false);
  });

  useNuiEvent<ActionResult>("management:result", (result) => {
    if (result.points && bootstrap) {
      setBootstrap({ ...bootstrap, points: result.points });
    }
    if (result.settings && bootstrap) {
      setBootstrap({ ...bootstrap, settings: result.settings });
    }
  });

  if (!visible || !bootstrap) return null;

  const handleClose = () => {
    fetchNui("appointment-creator:closeUI");
    setVisible(false);
  };

  const openCreate = () => {
    setEditingPoint(null);
    setWizardOpen(true);
  };

  const openEdit = (point: AppointmentPoint) => {
    setEditingPoint(point);
    setWizardOpen(true);
  };

  return (
    <div className="mgmt-root">
      <div className={`mgmt-card${placing ? " mgmt-card-hidden" : ""}`}>
        <div className="mgmt-sidebar">
          <div className="mgmt-sidebar-title">{t("management.title")}</div>

          <div className="mgmt-sidebar-nav">
            <button className={`mgmt-nav-item${tab === "points" ? " active" : ""}`} onClick={() => setTab("points")}>
              <Icon name="pin" size={13} />
              <span>{t("management.tab_points")}</span>
            </button>
            <button className={`mgmt-nav-item${tab === "settings" ? " active" : ""}`} onClick={() => setTab("settings")}>
              <Icon name="edit" size={13} />
              <span>{t("management.tab_settings")}</span>
            </button>
          </div>
        </div>

        <div className="mgmt-main">
          <div className="mgmt-header">
            <span>{tab === "points" ? t("management.tab_points") : t("management.tab_settings")}</span>
            <button className="mgmt-icon-btn" onClick={handleClose}>
              <Icon name="close" size={14} />
            </button>
          </div>

          <div className="mgmt-body">
            {tab === "points" && (
              <PointsList points={bootstrap.points} onCreate={openCreate} onEdit={openEdit} />
            )}
            {tab === "settings" && (
              <SettingsPanel
                settings={bootstrap.settings}
                frameworkOptions={bootstrap.frameworkOptions}
                targetOptions={bootstrap.targetOptions}
              />
            )}
          </div>
        </div>
      </div>

      {wizardOpen && (
        <PointWizard
          jobs={bootstrap.jobs}
          editing={editingPoint}
          onClose={() => setWizardOpen(false)}
          onPlacingChange={setPlacing}
        />
      )}
    </div>
  );
};

export default Management;
