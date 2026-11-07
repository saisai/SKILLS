---
name: docker-remove
description: >-
  Stop and remove Docker containers, force-remove all images, and optionally
  tear down Compose projects or volumes. Use when the user asks to docker-remove,
  stop and remove containers, docker rmi/rm/stop cleanup, remove all images, or
  tear down a Compose stack.
disable-model-invocation: true
---

# Docker Remove

Stop running containers, then remove them. Prefer the helper script so naming and
status checks stay consistent.

## Default behavior

- Target: containers the user names (name or ID), or containers from the current
  Compose project when they say "this project" / point at a compose file
- Do **not** remove images, volumes, or networks unless the user explicitly asks
- Do **not** run `docker system prune` unless the user explicitly asks

## Workflow

1. Resolve targets:
   - Named containers → use those IDs/names
   - Compose project → find the compose file (`compose.yaml`, `compose.yml`,
     `docker-compose.yml`, or a path the user gives)
   - All images → when the user asks to remove images / all images
   - If unclear, list candidates with `docker ps -a` (and Compose `ps` if
     relevant) and ask which to remove

2. Show what will be stopped/removed, then proceed (user already asked to remove)

3. Run the helper (preferred):

   ```bash
   bash ~/.cursor/skills/docker-remove/scripts/docker-remove.sh <container>...
   ```

   Compose tear-down (containers + default network for the project):

   ```bash
   bash ~/.cursor/skills/docker-remove/scripts/docker-remove.sh --compose [path-to-compose-file]
   ```

   Also remove anonymous volumes attached to those containers:

   ```bash
   bash ~/.cursor/skills/docker-remove/scripts/docker-remove.sh --volumes <container>...
   # or
   bash ~/.cursor/skills/docker-remove/scripts/docker-remove.sh --compose --volumes [path]
   ```

   Force-remove **all** local images (only when the user asks for images):

   ```bash
   bash ~/.cursor/skills/docker-remove/scripts/docker-remove.sh --images
   ```

   That runs:

   ```bash
   docker rmi -f $(docker images -q)
   ```

4. Report what was stopped and removed (names/IDs). If something was already
   stopped or missing, say so briefly and continue with the rest.

## Manual fallback

If the script is unavailable:

```bash
docker stop <container>...
docker rm <container>...
# Compose:
docker compose -f <file> down
# Compose + volumes (only when user asked):
docker compose -f <file> down -v
# All images (only when user asked):
docker rmi -f $(docker images -q)
```

## Hard rules

- Never remove resources outside the resolved targets
- Never prune unused images/volumes/networks unless explicitly requested
- Never run `docker rmi -f $(docker images -q)` unless the user explicitly asks
  to remove images
- Never use `docker rm -f` on containers the user did not name or approve via
  Compose project scope
- If Docker daemon is unreachable, report the error and stop
