import "./style.scss";
import React, { useState } from "react";
import { useNuiEvent } from "@/hook/nuiEvent";
import { fetchNui } from "@/hook/fetchNui";
import { useLocale } from "@/context/LocaleContext";
import { Icon } from "@/components/Icon";
import { DateTimePicker } from "@/components/DateTimePicker";
import type { AppointmentPoint } from "@/types";

interface BookingPayload {
  point: AppointmentPoint;
  locale: Record<string, Record<string, string>>;
}

interface BookingResult {
  success: boolean;
  error?: string;
}

const Booking: React.FC = () => {
  const { t, setLocale } = useLocale();
  const [point, setPoint] = useState<AppointmentPoint | null>(null);
  const [subject, setSubject] = useState("");
  const [requestedAt, setRequestedAt] = useState("");
  const [contactName, setContactName] = useState("");
  const [contactPhone, setContactPhone] = useState("");
  const [status, setStatus] = useState<"idle" | "submitting" | "error">("idle");
  const [errorMessage, setErrorMessage] = useState("");

  useNuiEvent<BookingPayload>("booking:open", (data) => {
    setLocale(data.locale);
    setPoint(data.point);
    setSubject("");
    setRequestedAt("");
    setContactName("");
    setContactPhone("");
    setStatus("idle");
    setErrorMessage("");
  });

  useNuiEvent<BookingResult>("booking:result", (result) => {
    if (result.success) {
      fetchNui("appointment-creator:closeUI");
      setPoint(null);
    } else {
      setStatus("error");
      setErrorMessage(t(`booking.${result.error ?? "error"}`));
    }
  });

  if (!point) return null;

  const handleSubmit = () => {
    if (!contactName.trim()) {
      setStatus("error");
      setErrorMessage(t("booking.invalid_contact_name"));
      return;
    }
    if (!subject.trim()) {
      setStatus("error");
      setErrorMessage(t("booking.invalid_subject"));
      return;
    }
    if (!requestedAt) {
      setStatus("error");
      setErrorMessage(t("booking.invalid_date"));
      return;
    }

    setStatus("submitting");
    fetchNui("appointment-creator:submitBooking", {
      pointId: point.id,
      subject,
      requestedAt,
      contactName,
      contactPhone: contactPhone.trim() || undefined,
    });
  };

  const handleCancel = () => {
    fetchNui("appointment-creator:closeUI");
    setPoint(null);
  };

  return (
    <div className="booking-root">
      <div className="booking-card">
        <div className="booking-header">
          <div className="booking-header-title">
            <Icon name="calendar" size={15} />
            <span>{t("booking.title")}</span>
          </div>
          <button className="booking-close" onClick={handleCancel}>
            <Icon name="close" size={13} />
          </button>
        </div>

        <div className="booking-point-label">{point.label}</div>

        <div className="booking-field">
          <label>{t("booking.name_label")}</label>
          <input
            type="text"
            value={contactName}
            placeholder={t("booking.name_placeholder")}
            onChange={(e) => setContactName(e.target.value)}
          />
        </div>

        <div className="booking-field">
          <label>{t("booking.phone_label")}</label>
          <input
            type="text"
            value={contactPhone}
            placeholder={t("booking.phone_placeholder")}
            onChange={(e) => setContactPhone(e.target.value)}
          />
        </div>

        <div className="booking-field">
          <label>{t("booking.subject_label")}</label>
          <textarea
            value={subject}
            placeholder={t("booking.subject_placeholder")}
            onChange={(e) => setSubject(e.target.value)}
            rows={3}
          />
        </div>

        <div className="booking-field">
          <label>{t("booking.date_label")}</label>
          <DateTimePicker value={requestedAt} onChange={setRequestedAt} placeholder={t("booking.date_placeholder")} />
        </div>

        {status === "error" && <div className="booking-error">{errorMessage}</div>}

        <div className="booking-actions">
          <button className="booking-btn secondary" onClick={handleCancel}>
            {t("booking.cancel")}
          </button>
          <button className="booking-btn primary" onClick={handleSubmit} disabled={status === "submitting"}>
            {t("booking.submit")}
          </button>
        </div>
      </div>
    </div>
  );
};

export default Booking;
