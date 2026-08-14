# appointment-creator

Multi-job, multi-framework appointment booking system for FiveM. Works with ESX, QBCore, or standalone, and with ox_target, qb-target, or a built-in standalone interaction system. Every appointment point (NPC, blip, coordinates, job, target label) is created and managed in-game through a React NUI, protected by FiveM ACE permissions.

## ScreenShot
<img width="1919" height="1079" alt="image" src="https://github.com/user-attachments/assets/0588ed97-4f53-4a0d-9b3a-50d90a9ebfd9" />
<img width="1919" height="1079" alt="image" src="https://github.com/user-attachments/assets/87b51761-18be-4fb9-8c08-01949021cb56" />
<img width="1919" height="1079" alt="image" src="https://github.com/user-attachments/assets/74e2ad8b-929d-4b2f-a077-d9db33d664db" />
<img width="1919" height="1079" alt="image" src="https://github.com/user-attachments/assets/d61dd77a-f946-4031-9658-b4d4e5e08916" />
<img width="1919" height="1079" alt="image" src="https://github.com/user-attachments/assets/a3547693-ea38-4802-8de8-c1f87e853d26" />


## Dependencies

- [oxmysql](https://github.com/overextended/oxmysql)
- One of: `es_extended`, `qb-core`, or nothing (standalone)
- One of: `ox_target`, `qb-target`, or nothing (built-in standalone targeting)

## Installation

1. Copy `appointment-creator/` into your server's resources folder.
2. Import `sql/install.sql` into your database.
3. Add `ensure appointment-creator` to your `server.cfg`, after your framework and target resources.
4. Start your server. On first boot the resource detects your framework (`es_extended` / `qb-core` / standalone) and writes `settings.json` at the resource root.
5. Give yourself the management permission (see below), then run `/appointment-creator` in-game to create your first appointment point.

## Permissions

Access to `/appointment-creator` (creating/editing points and changing settings) is controlled by a FiveM ACE permission. If you run the command without the permission, the menu tells you exactly which line to add to your `server.cfg`, built from your own license identifier:

```
add_ace identifier.license:YOUR_LICENSE appointmentcreator.use allow
```

Copy that line into `server.cfg`, restart the resource, and run the command again. Booking an appointment as a regular player requires no permission.

## Settings

All settings are stored in `settings.json` at the resource root (ignored by git so your configuration survives updates) and can be changed live from the in-game Settings tab, no restart required:

- Framework (`esx` / `qb` / `standalone`)
- Target system (`ox_target` / `qb-target` / `standalone`)
- Language
- Debug mode
- Discord webhooks: one for appointment logs, one for admin logs

Webhook URLs are only ever read server-side and are never sent to a client that hasn't already passed the ACE permission check.

## Building the NUI

```
cd web
npm install
npm run build
```

The build output goes to `web/build/`, already referenced by `fxmanifest.lua`.

## License

MIT
OffSey
