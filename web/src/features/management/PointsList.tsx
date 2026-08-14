import React, { useState } from "react";
import { fetchNui } from "@/hook/fetchNui";
import { useLocale } from "@/context/LocaleContext";
import { Icon } from "@/components/Icon";
import type { AppointmentPoint } from "@/types";

interface Props {
  points: AppointmentPoint[];
  onCreate: () => void;
  onEdit: (point: AppointmentPoint) => void;
}

const PointsList: React.FC<Props> = ({ points, onCreate, onEdit }) => {
  const { t } = useLocale();
  const [pendingDelete, setPendingDelete] = useState<string | null>(null);

  const handleDelete = (pointId: string) => {
    fetchNui("appointment-creator:deletePoint", { pointId });
    setPendingDelete(null);
  };

  return (
    <div className="points-list">
      <div className="points-list-toolbar">
        <button className="mgmt-btn primary" onClick={onCreate}>
          <Icon name="add" size={13} />
          <span>{t("management.add_point")}</span>
        </button>
      </div>

      {points.length === 0 && <div className="points-empty">{t("management.no_points")}</div>}

      <div className="points-grid">
        {points.map((point) => (
          <div className="point-card" key={point.id}>
            <div className="point-card-header">
              <Icon name="pin" size={13} />
              <span className="point-card-label">{point.label}</span>
            </div>
            <div className="point-card-job">{point.job}</div>

            {pendingDelete === point.id ? (
              <div className="point-card-confirm">
                <span>{t("management.confirm_delete")}</span>
                <div className="point-card-confirm-actions">
                  <button className="mgmt-btn danger small" onClick={() => handleDelete(point.id)}>
                    {t("management.yes")}
                  </button>
                  <button className="mgmt-btn secondary small" onClick={() => setPendingDelete(null)}>
                    {t("management.no")}
                  </button>
                </div>
              </div>
            ) : (
              <div className="point-card-actions">
                <button className="mgmt-btn secondary small" onClick={() => onEdit(point)}>
                  <Icon name="edit" size={11} />
                  <span>{t("management.edit")}</span>
                </button>
                <button className="mgmt-btn danger small" onClick={() => setPendingDelete(point.id)}>
                  <Icon name="delete" size={11} />
                  <span>{t("management.delete")}</span>
                </button>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
};

export default PointsList;
