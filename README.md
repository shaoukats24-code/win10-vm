# Windows 10 in GitHub Codespaces (Docker)

This project attempts to run a **real Windows 10 Pro virtual machine** using
[`dockur/windows`](https://github.com/dockur/windows), with its web viewer
available through GitHub Codespaces port forwarding.

> **Important compatibility warning:** Windows-in-Docker is still a virtual
> machine. It needs virtualization support. GitHub Codespaces does not
> guarantee that `/dev/kvm` or nested virtualization is available. If it is
> unavailable, startup may fail or software emulation may be too slow to use.
> Docker does not remove this host limitation.

## Files

- `.devcontainer/devcontainer.json` — Codespaces environment and Docker-in-Docker feature.
- `docker-compose.yml` — Windows 10 VM configuration.
- `scripts/start.sh` — starts the VM and checks for KVM.
- `scripts/status.sh` — shows container status and recent logs.
- `scripts/stop.sh` — stops the VM without deleting its data volume.
- `scripts/backup.sh` — archives the complete Windows storage volume.
- `scripts/restore.sh` — restores a storage backup (overwrites the current VM disk).

## Create the Codespace

1. Create a new **public or private GitHub repository** and upload these files.
2. Open the repository on GitHub.
3. Select **Code → Codespaces → Create codespace on main**.
4. Wait for the Codespace to finish building.
5. In the Codespaces terminal, run:

   ```bash
   chmod +x scripts/*.sh
   ./scripts/start.sh
   ```

6. Open the **Ports** tab in the Codespaces panel.
7. Find port `8006` and open it in your browser. Keep its visibility set to **Private**.

The first launch downloads the Windows installation files and creates the virtual
disk. Allow time for this to complete. Check progress with:

```bash
./scripts/status.sh
```

## Stop the VM

```bash
./scripts/stop.sh
```

The Compose-managed named Docker volume mounted at `/storage` holds the Windows
virtual disk. It survives container restarts, `docker compose down`, and
container recreation **inside the same Codespace**, provided you do not remove
the volume. Do not run `docker compose down -v` or `docker volume prune`.

### Back up all Windows files

Stop the VM cleanly, then run:

```bash
./scripts/stop.sh
./scripts/backup.sh
```

The archive is written to `backups/`. It may be very large. Copy it to storage
outside the Codespace (for example, download it to your computer or store it in
a separate backup service). The `backups/` directory is intentionally ignored
by Git because VM disk backups can be huge and may contain private files.

To restore a backup, put the archive in `backups/` and run:

```bash
./scripts/restore.sh backups/windows-storage-YYYYMMDD-HHMMSS.tar.gz
```

Restore overwrites the current VM storage volume. The script asks for
confirmation and requires the VM container to be stopped.

**Persistence limit:** a Docker volume inside a Codespace is not durable storage
outside that Codespace. If the Codespace is deleted, its volume may be deleted
too. For protection against deletion, keep a backup outside the Codespace and
restore it into a newly created Codespace. Codespaces may also stop after
inactivity or be subject to account retention limits.

## Configuration

Edit `docker-compose.yml` to change:

- `RAM_SIZE` — default `4G`
- `CPU_CORES` — default `2`
- `DISK_SIZE` — default `64G`
- `LANGUAGE`, `REGION`, and `KEYBOARD` — installation language and locale

The Windows virtual disk is stored in the Docker volume named `windows-data`.

## Troubleshooting

### Docker command is unavailable

Rebuild the Codespace container and wait for the Docker-in-Docker feature to
finish installing. Then run `docker info`.

### `/dev/kvm` is missing

This is a host capability, not a setting inside the project. Codespaces may not
provide nested virtualization. Check the container logs:

```bash
docker compose logs --tail=150 windows
```

If the VM reports that KVM is unavailable or cannot initialize its virtual
machine, this Codespace environment may not be compatible. Changing Docker
settings inside the container cannot create hardware virtualization that the
host does not expose.

### The browser viewer does not open

Confirm the container is running with `docker compose ps`, then check that
port `8006` appears in the Codespaces **Ports** tab. Keep the forwarded port
private; do not make an administrative desktop publicly accessible.

## Windows licensing

The project downloads Windows installation media; it does not provide a
Windows licence. You are responsible for using a valid licence and complying
with Microsoft's terms. Windows may run unactivated until a valid licence is
applied.

## Upstream documentation

- [dockur/windows README](https://github.com/dockur/windows)
- [GitHub Codespaces documentation](https://docs.github.com/en/codespaces)
