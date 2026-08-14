export interface Coords {
  x: number;
  y: number;
  z: number;
  heading: number;
}

export interface PedConfig {
  enabled: boolean;
  model: string;
}

export interface BlipConfig {
  enabled: boolean;
  sprite: number;
  color: number;
  scale: number;
  label: string;
}

export interface AppointmentPoint {
  id: string;
  label: string;
  job: string;
  webhook: string;
  coords: Coords;
  ped: PedConfig;
  blip: BlipConfig;
  targetLabel: string;
  interactionDistance: number;
  createdAt: string;
  updatedAt: string;
}

export interface Job {
  name: string;
  label: string;
}

export interface WebhookSettings {
  adminLogs: string;
}

export interface NotificationSettings {
  notifyJobOnCreate: boolean;
}

export interface PublicSettings {
  framework: string;
  target: string;
  locale: string;
  debug: boolean;
  aceIdentifier: string;
  webhooks: WebhookSettings;
  notifications: NotificationSettings;
}

export type LocaleTable = Record<string, Record<string, string>>;

export interface ManagementBootstrap {
  points: AppointmentPoint[];
  settings: PublicSettings;
  jobs: Job[];
  locale: LocaleTable;
  targetOptions: string[];
  frameworkOptions: string[];
}

export interface ActionResult {
  success: boolean;
  error?: string;
  points?: AppointmentPoint[];
  settings?: PublicSettings;
}
