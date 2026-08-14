import "./placementHud.scss";
import React, { useState } from "react";
import { useNuiEvent } from "@/hook/nuiEvent";
import { useLocale } from "@/context/LocaleContext";

interface PlacementHudPayload {
  visible: boolean;
  confirmKey?: string;
  cancelKey?: string;
}

export const PlacementHud: React.FC = () => {
  const { t } = useLocale();
  const [state, setState] = useState<PlacementHudPayload>({ visible: false });

  useNuiEvent<PlacementHudPayload>("placement:hud", (data) => setState(data));

  if (!state.visible) return null;

  return (
    <div className="placement-hud">
      <span>{t("wizard.placement_hint_scroll")}</span>
      <span className="placement-hud-key">{state.confirmKey}</span>
      <span>{t("wizard.placement_hint_confirm")}</span>
      <span className="placement-hud-key">{state.cancelKey}</span>
      <span>{t("wizard.placement_hint_cancel")}</span>
    </div>
  );
};
