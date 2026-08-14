import React, { useEffect, useState } from "react";
import { fetchNui } from "@/hook/fetchNui";
import { useNuiEvent } from "@/hook/nuiEvent";
import { useLocale } from "@/context/LocaleContext";
import { Icon } from "@/components/Icon";
import { Select } from "@/components/Select";
import type { AppointmentPoint, Job } from "@/types";

interface Props {
  jobs: Job[];
  editing: AppointmentPoint | null;
  onClose: () => void;
  onPlacingChange: (placing: boolean) => void;
}

interface PlacementConfirmed {
  x: number;
  y: number;
  z: number;
  heading: number;
}

type Step = "general" | "location" | "ped" | "blip" | "review";
const STEPS: Step[] = ["general", "location", "ped", "blip", "review"];

const BLIP_COLORS = [1, 2, 3, 4, 5, 6, 7, 8, 66, 25, 27, 46, 47, 68];

interface CoordsForm {
  x: number | string;
  y: number | string;
  z: number | string;
  heading: number | string;
}

const emptyForm = (job: string) => ({
  label: "",
  job,
  webhook: "",
  targetLabel: "",
  interactionDistance: 2.5,
  coords: { x: 0, y: 0, z: 0, heading: 0 } as CoordsForm,
  ped: { enabled: false, model: "s_m_y_cop_01" },
  blip: { enabled: false, sprite: 1, color: 3, scale: 0.8, label: "" },
});

const asNumber = (value: number | string): number => {
  const n = typeof value === "number" ? value : parseFloat(value);
  return Number.isFinite(n) ? n : 0;
};

const PointWizard: React.FC<Props> = ({ jobs, editing, onClose, onPlacingChange }) => {
  const { t } = useLocale();
  const [step, setStep] = useState<Step>("general");
  const [form, setForm] = useState(() => (editing ? { ...editing } : emptyForm(jobs[0]?.name ?? "")));
  const [locationMode, setLocationMode] = useState<"manual" | "placement">("manual");
  const [placing, setPlacing] = useState(false);
  const [showWebhook, setShowWebhook] = useState(false);

  useEffect(() => {
    setForm(editing ? { ...editing } : emptyForm(jobs[0]?.name ?? ""));
    setStep("general");
  }, [editing, jobs]);

  useNuiEvent<PlacementConfirmed>("placement:confirmed", (coords) => {
    setForm((prev) => ({ ...prev, coords }));
    setPlacing(false);
    onPlacingChange(false);
  });

  useNuiEvent("placement:cancelled", () => {
    setPlacing(false);
    onPlacingChange(false);
  });

  useNuiEvent<PlacementConfirmed>("placement:currentPosition", (coords) => {
    setForm((prev) => ({ ...prev, coords }));
  });

  const stepIndex = STEPS.indexOf(step);
  const canLeaveGeneral = step !== "general" || (form.label.trim() !== "" && form.webhook.trim() !== "");

  const goNext = () => {
    if (!canLeaveGeneral) return;
    if (stepIndex < STEPS.length - 1) setStep(STEPS[stepIndex + 1]);
  };

  const goPrevious = () => {
    if (stepIndex > 0) setStep(STEPS[stepIndex - 1]);
  };

  const startPlacement = () => {
    setPlacing(true);
    onPlacingChange(true);
    fetchNui("appointment-creator:enterPlacementMode", { pedModel: form.ped.model || "s_m_y_cop_01" });
  };

  const cancelPlacement = () => {
    setPlacing(false);
    onPlacingChange(false);
    fetchNui("appointment-creator:exitPlacementMode");
  };

  const useCurrentPosition = () => {
    fetchNui("appointment-creator:getCurrentPosition");
  };

  const handleFinish = () => {
    const payload = {
      ...form,
      targetLabel: form.targetLabel || t("target.default_label"),
      coords: {
        x: asNumber(form.coords.x),
        y: asNumber(form.coords.y),
        z: asNumber(form.coords.z),
        heading: asNumber(form.coords.heading),
      },
      blip: { ...form.blip, label: form.blip.label || form.label },
    };

    if (editing) {
      fetchNui("appointment-creator:updatePoint", { pointId: editing.id, payload });
    } else {
      fetchNui("appointment-creator:createPoint", payload);
    }
    onClose();
  };

  if (placing) return null;

  return (
    <div className="wizard-overlay">
      <div className="wizard-card">
        <div className="wizard-header">
          <span>{editing ? t("management.edit") : t("management.add_point")}</span>
          <button className="mgmt-icon-btn" onClick={onClose}>
            <Icon name="close" size={13} />
          </button>
        </div>

        <div className="wizard-steps">
          {STEPS.map((s, idx) => (
            <div key={s} className={`wizard-step-dot${idx === stepIndex ? " active" : ""}${idx < stepIndex ? " done" : ""}`}>
              {t(`wizard.step_${s === "general" ? "general" : s}`)}
            </div>
          ))}
        </div>

        <div className="wizard-body">
          {step === "general" && (
            <>
              <div className="mgmt-field">
                <label>{t("wizard.label_field")}</label>
                <input
                  value={form.label}
                  placeholder={t("wizard.label_placeholder")}
                  onChange={(e) => setForm((p) => ({ ...p, label: e.target.value }))}
                />
              </div>
              <div className="mgmt-field">
                <label>{t("wizard.job_field")}</label>
                <Select
                  value={form.job}
                  options={jobs.map((job) => ({ value: job.name, label: job.label }))}
                  onChange={(value) => setForm((p) => ({ ...p, job: value }))}
                />
              </div>
              <div className="mgmt-field">
                <label>{t("wizard.webhook_field")}</label>
                <div className="webhook-input">
                  <input
                    type={showWebhook ? "text" : "password"}
                    value={form.webhook}
                    placeholder="https://discord.com/api/webhooks/111111111111111111/xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
                    onChange={(e) => setForm((p) => ({ ...p, webhook: e.target.value }))}
                  />
                  <button type="button" onClick={() => setShowWebhook((prev) => !prev)}>
                    <Icon name={showWebhook ? "eyeOff" : "eye"} size={13} />
                  </button>
                </div>
              </div>
              <div className="mgmt-field">
                <label>{t("wizard.target_label_field")}</label>
                <input
                  value={form.targetLabel}
                  onChange={(e) => setForm((p) => ({ ...p, targetLabel: e.target.value }))}
                />
              </div>
              <div className="mgmt-field">
                <label>{t("wizard.interaction_distance_field")}</label>
                <input
                  type="number"
                  step="0.1"
                  value={form.interactionDistance}
                  onChange={(e) => setForm((p) => ({ ...p, interactionDistance: Number(e.target.value) }))}
                />
              </div>
            </>
          )}

          {step === "location" && (
            <>
              <div className="wizard-tabs">
                <button
                  className={`wizard-tab${locationMode === "manual" ? " active" : ""}`}
                  onClick={() => setLocationMode("manual")}
                >
                  {t("wizard.coords_manual")}
                </button>
                <button
                  className={`wizard-tab${locationMode === "placement" ? " active" : ""}`}
                  onClick={() => setLocationMode("placement")}
                >
                  {t("wizard.coords_placement")}
                </button>
              </div>

              {locationMode === "manual" ? (
                <>
                  <div className="wizard-coords-grid">
                    {(["x", "y", "z", "heading"] as const).map((axis) => (
                      <div className="mgmt-field" key={axis}>
                        <label>{axis.toUpperCase()}</label>
                        <input
                          type="text"
                          inputMode="decimal"
                          value={form.coords[axis]}
                          onChange={(e) => {
                            const raw = e.target.value;
                            if (!/^-?\d*\.?\d*$/.test(raw)) return;
                            setForm((p) => ({
                              ...p,
                              coords: { ...p.coords, [axis]: raw === "" || raw === "-" ? raw : Number(raw) },
                            }));
                          }}
                        />
                      </div>
                    ))}
                  </div>
                  <button type="button" className="mgmt-btn secondary wizard-current-pos" onClick={useCurrentPosition}>
                    <Icon name="pin" size={12} />
                    <span>{t("wizard.use_current_position")}</span>
                  </button>
                </>
              ) : (
                <div className="wizard-placement">
                  <p>{t("wizard.placement_hint")}</p>
                  <div className="wizard-coords-preview">
                    {asNumber(form.coords.x).toFixed(2)}, {asNumber(form.coords.y).toFixed(2)}, {asNumber(form.coords.z).toFixed(2)}
                  </div>
                  {placing ? (
                    <button className="mgmt-btn secondary" onClick={cancelPlacement}>
                      {t("wizard.placement_cancel")}
                    </button>
                  ) : (
                    <button className="mgmt-btn primary" onClick={startPlacement}>
                      {t("wizard.placement_start")}
                    </button>
                  )}
                </div>
              )}
            </>
          )}

          {step === "ped" && (
            <>
              <label className="mgmt-toggle">
                <input
                  type="checkbox"
                  checked={form.ped.enabled}
                  onChange={(e) => setForm((p) => ({ ...p, ped: { ...p.ped, enabled: e.target.checked } }))}
                />
                <span>{t("wizard.ped_enabled")}</span>
              </label>
              {form.ped.enabled && (
                <div className="mgmt-field">
                  <label>{t("wizard.ped_model")}</label>
                  <input
                    value={form.ped.model}
                    onChange={(e) => setForm((p) => ({ ...p, ped: { ...p.ped, model: e.target.value } }))}
                  />
                </div>
              )}
            </>
          )}

          {step === "blip" && (
            <>
              <label className="mgmt-toggle">
                <input
                  type="checkbox"
                  checked={form.blip.enabled}
                  onChange={(e) => setForm((p) => ({ ...p, blip: { ...p.blip, enabled: e.target.checked } }))}
                />
                <span>{t("wizard.blip_enabled")}</span>
              </label>
              {form.blip.enabled && (
                <>
                  <div className="mgmt-field">
                    <label>{t("wizard.blip_label")}</label>
                    <input
                      value={form.blip.label}
                      placeholder={form.label}
                      onChange={(e) => setForm((p) => ({ ...p, blip: { ...p.blip, label: e.target.value } }))}
                    />
                  </div>
                  <div className="mgmt-field">
                    <label>{t("wizard.blip_sprite")}</label>
                    <input
                      type="number"
                      value={form.blip.sprite}
                      onChange={(e) => setForm((p) => ({ ...p, blip: { ...p.blip, sprite: Number(e.target.value) } }))}
                    />
                  </div>
                  <div className="mgmt-field">
                    <label>{t("wizard.blip_color")}</label>
                    <Select
                      value={String(form.blip.color)}
                      options={BLIP_COLORS.map((color) => ({ value: String(color), label: String(color) }))}
                      onChange={(value) => setForm((p) => ({ ...p, blip: { ...p.blip, color: Number(value) } }))}
                    />
                  </div>
                  <div className="mgmt-field">
                    <label>{t("wizard.blip_scale")}</label>
                    <input
                      type="number"
                      step="0.1"
                      value={form.blip.scale}
                      onChange={(e) => setForm((p) => ({ ...p, blip: { ...p.blip, scale: Number(e.target.value) } }))}
                    />
                  </div>
                </>
              )}
            </>
          )}

          {step === "review" && (
            <div className="wizard-review">
              <div className="wizard-review-title">{form.label || t("wizard.label_placeholder")}</div>

              <div className="wizard-review-row">
                <span className="wizard-review-label">{t("wizard.job_field")}</span>
                <span className="wizard-review-value">{jobs.find((j) => j.name === form.job)?.label ?? form.job}</span>
              </div>

              <div className="wizard-review-row">
                <span className="wizard-review-label">{t("wizard.step_location")}</span>
                <span className="wizard-review-value">
                  {asNumber(form.coords.x).toFixed(2)}, {asNumber(form.coords.y).toFixed(2)}, {asNumber(form.coords.z).toFixed(2)}
                </span>
              </div>

              <div className="wizard-review-row">
                <span className="wizard-review-label">{t("wizard.ped_enabled")}</span>
                <span className="wizard-review-value">{form.ped.enabled ? form.ped.model : "-"}</span>
              </div>

              <div className="wizard-review-row">
                <span className="wizard-review-label">{t("wizard.blip_enabled")}</span>
                <span className="wizard-review-value">
                  {form.blip.enabled ? `${form.blip.label} (${form.blip.sprite})` : "-"}
                </span>
              </div>
            </div>
          )}
        </div>

        <div className="wizard-footer">
          <button className="mgmt-btn secondary" onClick={onClose}>
            {t("wizard.cancel")}
          </button>
          <div className="wizard-footer-nav">
            {stepIndex > 0 && (
              <button className="mgmt-btn secondary" onClick={goPrevious}>
                <Icon name="chevronLeft" size={11} />
                <span>{t("wizard.previous")}</span>
              </button>
            )}
            {stepIndex < STEPS.length - 1 ? (
              <button className="mgmt-btn primary" onClick={goNext} disabled={!canLeaveGeneral}>
                <span>{t("wizard.next")}</span>
                <Icon name="chevronRight" size={11} />
              </button>
            ) : (
              <button className="mgmt-btn primary" onClick={handleFinish}>
                {t("wizard.finish")}
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default PointWizard;
