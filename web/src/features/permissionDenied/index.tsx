import "./style.scss";
import React, { useState } from "react";
import { useNuiEvent } from "@/hook/nuiEvent";
import { fetchNui } from "@/hook/fetchNui";
import { setClipboard } from "@/utils/clipboard";
import { useLocale } from "@/context/LocaleContext";
import { Icon } from "@/components/Icon";
import type { LocaleTable } from "@/types";

interface PermissionDeniedPayload {
  aceLine?: string;
  locale: LocaleTable;
}

const PermissionDenied: React.FC = () => {
  const { t, setLocale } = useLocale();
  const [aceLine, setAceLine] = useState("");
  const [visible, setVisible] = useState(false);
  const [copied, setCopied] = useState(false);

  useNuiEvent<PermissionDeniedPayload>("permissionDenied:open", (data) => {
    setLocale(data.locale);
    setAceLine(data.aceLine ?? "");
    setVisible(true);
    setCopied(false);
  });

  if (!visible) return null;

  const handleCopy = () => {
    setClipboard(aceLine);
    setCopied(true);
    setTimeout(() => setCopied(false), 1500);
  };

  const handleClose = () => {
    fetchNui("appointment-creator:closeUI");
    setVisible(false);
  };

  return (
    <div className="denied-root">
      <div className="denied-card">
        <button className="denied-close" onClick={handleClose}>
          <Icon name="close" size={13} />
        </button>

        <div className="denied-icon">
          <Icon name="warning" size={20} />
        </div>

        <div className="denied-header">{t("permission.denied_title")}</div>
        <p className="denied-message">{t("permission.denied_message")}</p>

        <label className="denied-label">{t("permission.ace_line_label")}</label>
        <div className="denied-ace-row">
          <div className="denied-ace-scroll">
            <code>{aceLine}</code>
          </div>
          <button className="denied-copy" onClick={handleCopy}>
            <Icon name={copied ? "check" : "copy"} size={12} />
            <span>{copied ? t("permission.copied") : t("permission.copy")}</span>
          </button>
        </div>
      </div>
    </div>
  );
};

export default PermissionDenied;
