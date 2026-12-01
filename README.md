> [!WARNING]
> **Kora Framework is in alpha and actively being developed.**
>
> This resource is a work in progress. Features may be incomplete or unstable,
> and APIs, configuration, and behavior may change. It is not ready for production use.
>
> **Help shape Kora:** try it out, share feedback, report bugs through this
> repository’s Issues, and contribute improvements through pull requests.

# kora_crafting

Crafting stations and recipes for the Kora framework, built and edited in game by admins with the Crafting Creator.

## Features

- Crafting Creator (`/craftCreator`): create, edit, duplicate and delete recipes and stations without restarting.
- Recipes with a result item, up to 20 required items (optionally kept), progress bar, animation and optional skill requirement and XP (`kora_skills` by default).
- Stations with up to 50 locations (target box or frozen prop), optionally locked to a job and/or gang.
- Server checks on distance, skill, materials and inventory space; materials are returned if the result does not fit.
- Audit log in `kora_crafting_logs` (`craftLogs` server console command).

## Requirements

- `kora_lib`
- `kora_core`
- `kora_sql`
- `kora_target`
- `kora_inventory` (items) and your skills resource (`kora_skills`)

## Installation

1. Install with the [Kora installer](https://github.com/KoraFiveM/kora-installer) or the [txAdmin recipe](https://github.com/KoraFiveM/txAdminRecipe) (the normal path), or copy this folder into your `resources` directory.
2. Start `kora_sql`, `kora_lib`, `kora_core`, `kora_inventory`, `kora_target` and `kora_skills` first, then `kora_crafting`. The tables `kora_crafting_recipes`, `kora_crafting_stations` and `kora_crafting_logs` are created automatically by `kora_sql`. Give admins the `command` ACE, then run `/craftCreator`.
3. Add `ensure kora_crafting` to your `server.cfg` if you are not using the installer.

## Configuration

Settings live in `shared/config.lua` and `shared/constants.lua`; recipes and stations are stored in the database and edited in the creator.

Full documentation: [docs/](.workspace/docs/index.md).

## Licence

GPL-3.0, see [LICENSE](LICENSE).
