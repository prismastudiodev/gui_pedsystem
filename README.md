gui_pedsystem
=================

Small RedM resource to manage player PEDs (models) with persistence and temporary/permanent support.

Features
- Save/restore player PED per-character
- Permanent and temporary PEDs (with expiration)
- Outfit save/apply integration
- Admin commands to set/remove PEDs
- Centralized localization (Portuguese and English)

Credits
- Author: @guipdev
- Store / project: Prisma Studio

License / Distribution
- This script is provided free to use and distribute. No warranty provided.

Quick setup
1. Install into your RedM resources folder and add to server config.
2. Ensure dependencies are available (VORP core and ghmattimysql).
3. Open `config.lua` and set your webhooks inside `Config.Logs`.
4. Change language: set `Config.Locale = "pt"` (Português) or `Config.Locale = "en"` (English).

Commands
- /setped [id] [model] [permanente/temporario] [seconds]
- /removeped [id]
- /limparpeds (admin)
- /outfit (client-side)

Notes
- The resource expects a `user_peds` table (identifier, charidentifier, ped_model, is_permanent, expires_at, outfit_index, last_login). Adjust DB statements if your schema differs.
- Configure webhook URLs in `config.lua` to enable admin logs.

If you want, I can also:
- Finish the client-side cleanup and ensure `client.lua` has no leftover commented explanations and passes lint checks.
- Add a SQL file with the suggested `user_peds` table structure.

Contact
- Author Discord: @guipdev

Enjoy!
