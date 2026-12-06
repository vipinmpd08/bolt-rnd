# AGENTS.md: bolt-rnd

Guidance for people and coding agents working on this repo.

## Operations

This section is for people and for the ai-engineer agent, which reads it to deploy, undeploy and check this app. Commands run on the target host, in the app folder, with Docker access. Treat changes to this section like changes to production: they need a person's review.

Until ai-engineer#36 lands, the agent still runs the README's `## Deploy` section after each merge. Keep the two in sync.

- **Target host:** `pi-4b-1` (Raspberry Pi 4B with Docker, reached with `ssh vipindas@pi-4b-1`)
- **Folder on the host:** `~/projects/bolt` (a plain copy, **not** a git checkout of this repo)
- **Status:** running (app-bolt, app-bolt-ui, app-bolt-claude). Not auto-deployed by ai-engineer.

### Deploy

```sh
cd ~/projects/bolt
docker compose up -d --build
```

### Undeploy

```sh
cd ~/projects/bolt
docker compose down --rmi local --remove-orphans
docker image rm bolt-mini-dog 2>/dev/null || true
```

Keep: `data/` (Bolt's memories, `data/memory.json`) and `.env` (API keys). Never delete them unless asked.

### Health check

Working:

```sh
docker ps --filter name=app-bolt --format '{{.Names}} {{.Status}}'   # app-bolt* containers Up
```

Gone (after undeploy), this prints nothing:

```sh
docker ps -q --filter name=app-bolt
```

### Notes

- The repo's `mini_dog/` holds the voice-dog container (`app-bolt`, image `bolt-mini-dog`, uses `/dev/snd`). The host folder also runs `app-bolt-ui` and `app-bolt-claude`, which aren't in this repo, so the host copy has drifted from the repo.
- Because the host folder isn't a checkout, merging a PR here changes nothing on the host. Someone has to copy the change over, or the folder has to be replaced by a checkout. Until then, ai-engineer must not mark a host task here Done without running it on the host.
- `mini_dog/cleanup.sh` (from PR #19) also prunes Docker's build cache for the whole host. Prefer Undeploy above.
