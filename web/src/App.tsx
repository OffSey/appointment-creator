import React, { useEffect } from "react";
import { debugData } from "@/hook";
import { isEnvBrowser } from "@/utils";
import { Booking, Management, PermissionDenied } from "@/features";
import { PlacementHud } from "@/components/PlacementHud";
import { LocaleProvider } from "@/context/LocaleContext";
import "./index.css";

const BROWSER = isEnvBrowser();

const App: React.FC = () => {
  useEffect(() => {
    if (!BROWSER) return;

    debugData([
      {
        action: "management:open",
        data: {
          points: [],
          settings: {
            framework: "standalone",
            target: "standalone",
            locale: "en",
            debug: true,
            aceIdentifier: "appointmentcreator.use",
            webhooks: { appointmentLogs: "", adminLogs: "" },
            notifications: { notifyJobOnCreate: true },
          },
          jobs: [{ name: "police", label: "Police" }],
          locale: {},
          targetOptions: ["ox_target", "qb-target", "standalone"],
          frameworkOptions: ["esx", "qb", "standalone"],
        },
      },
    ], 200);
  }, []);

  return (
    <LocaleProvider>
      <Booking />
      <Management />
      <PermissionDenied />
      <PlacementHud />
    </LocaleProvider>
  );
};

export default App;
