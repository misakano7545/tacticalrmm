# Native Windows server

Runs the Tactical RMM server on Windows without Docker or WSL: PostgreSQL, Redis, NATS,
nats-api, MeshCentral, uvicorn (Django ASGI), Celery worker/beat and nginx, all as native
processes.

## Code changes for Windows

- `core/consumers.py`: `fcntl`/`pty`/`termios` imports are optional; the server web terminal is
  disabled on Windows (no pty).
- `core/models.py`: `web_terminal_enabled` and `server_scripts_enabled` are `False` on Windows
  (server side scripts rely on a POSIX shell and `chmod +x`).
- `core/utils.py`: `sysd_svc_is_running()` returns `False` off Linux (no `systemctl`).
- `tacticalrmm/utils.py`: NATS reload uses `settings.NATS_SERVER_BIN` (default
  `/usr/local/bin/nats-server`).
- `tacticalrmm/settings.py`: on Windows, `GTK_BIN` is added to the DLL search path so WeasyPrint
  finds the GTK3 runtime (Python 3.8+ ignores `PATH` for DLL dependencies).
- `tacticalrmm/util_settings.py`: `get_root_domain()` handles single label hosts such as
  `*.localhost`.
- `requirements.txt`: `uWSGI` is skipped on Windows (`sys_platform != "win32"`); uvicorn serves
  both HTTP and websockets.

## Layout (`D:\tactical`, override with `$env:TRMM_ROOT`)

```
pg\pgsql\bin          PostgreSQL 18 binaries (EDB zip)
data\pg               PostgreSQL data dir (initdb)
redis\redis-server.exe  Redis 5.0.14.1 Windows build
bin\nats-server.exe   NATS 2.15.1
bin\nats-api.exe      go build -o nats-api.exe .   (repo root, go.mod)
gtk3\bin              GTK3 runtime 3.24.31 (WeasyPrint reporting PDF)
meshcentral\          npm install meshcentral 1.3.1 + archiver + otplib + pg
nginx\nginx-1.28.0    nginx for Windows
certs\                fullchain.pem / privkey.pem
www\rmm\dist          frontend (tacticalrmm-web release tarball)
www\agents            agent exe built from rmmagent, served at /agent-exe/ (AGENT_DOWNLOAD_URL)
venv                  Python 3.12 virtualenv (requirements.txt)
logs, pids            runtime files
```

`venv\Lib\site-packages\sitecustomize.py` adds `GTK_BIN` (default `D:\tactical\gtk3\bin`) to the
DLL search path for every process that uses the venv.

## Install

1. Python 3.12 (nuget package `python.3.12.10`), unpack to `D:\tactical\python312\tools`, then
   `python -m venv D:\tactical\venv` and `pip install -r api\tacticalrmm\requirements.txt`.
2. PostgreSQL: unpack the EDB binaries zip to `D:\tactical\pg`, then
   `initdb -D D:\tactical\data\pg -U postgres --pwfile=... -E UTF8 --locale=C` and create the
   `tacticalrmm` and `meshcentral` databases and users.
3. Redis, NATS, nginx: unpack the Windows zips; `nats-server.exe` into `D:\tactical\bin`.
4. `nats-api.exe`: `go build -ldflags "-s -w" -o D:\tactical\bin\nats-api.exe .` from the repo root.
5. MeshCentral: `package.json` with meshcentral 1.3.1, `npm install`, `meshcentral-data\config.json`
   (port 4430, postgres pointing at the `meshcentral` database), then
   `node node_modules/meshcentral --createaccount ... --adminaccount ...` and `--logintokenkey`.
6. `api\tacticalrmm\tacticalrmm\local_settings.py` (gitignored): `SECRET_KEY`, `DATABASES`,
   `ALLOWED_HOSTS`, `CORS_ORIGIN_WHITELIST`, `MESH_USERNAME`, `MESH_SITE`, `MESH_TOKEN_KEY`,
   `REDIS_HOST`, `NATS_SERVER_BIN`, `CERT_FILE`/`KEY_FILE`.
7. In `api\tacticalrmm`: `manage.py migrate`, `generate_json_schemas`, `collectstatic --no-input`,
   `initial_db_setup`, `load_chocos`, `load_community_scripts` (needs the community-scripts repo in
   `SCRIPTS_DIR`), `create_natsapi_conf`, `create_installer_user`, `createsuperuser`,
   `generate_totp` + `generate_barcode <code> <user> <frontend host>` (optional: leave
   `totp_key` empty and the user signs in with just username and password), then start the stack once and
   run `initial_mesh_setup`.
8. Frontend: extract the `trmm-web-v*.tar.gz` release into `D:\tactical\www\rmm` and write
   `dist\env-config.js` with `window._env_ = {PROD_URL: "https://<api host>"};`.
9. nginx: `services.ps1` renders `windows\nginx.conf.template` into
   `nginx\nginx-1.28.0\conf\nginx.conf` from `TRMM_ROOT`, `TRMM_REPO` and `TRMM_API_HOST` /
   `TRMM_APP_HOST` / `TRMM_MESH_HOST` (defaults `api.localhost` / `rmm.localhost` /
   `mesh.localhost`), so nothing needs editing by hand.
10. `api\tacticalrmm\nats-rmm.conf` (gitignored): set the TRMM user's `password` to
   `SECRET_KEY` — `nats-api` authenticates to NATS as user `tacticalrmm` with that key, and the
   repo's placeholder (`sekret`) gives `Authorization Violation` on start.

## Run

```powershell
powershell -ExecutionPolicy Bypass -File windows\services.ps1 start
powershell -ExecutionPolicy Bypass -File windows\services.ps1 status
powershell -ExecutionPolicy Bypass -File windows\services.ps1 stop
```

Run it from PowerShell directly, or redirect its output to a file; do not pipe it in a shell
(Windows children inherit the pipe and keep it open).

## IP + HTTP mode (no DNS names, no TLS)

Set `TRMM_LAN` to the server IP and `services.ps1` renders `nginx.ip.conf.template` instead:
frontend on `:80`, API on `:8001`, MeshCentral on `:8002` (`TRMM_LAN_APP_PORT` /
`TRMM_LAN_API_PORT` / `TRMM_LAN_MESH_PORT` override them). Then the browser opens
`http://<ip>/` with no hostnames and no certificate warning.

```powershell
$env:TRMM_LAN = "192.168.10.252"
powershell -ExecutionPolicy Bypass -File windows\services.ps1 start
```

`local_settings.py` must match: `ALLOWED_HOSTS = ["<ip>"]`, `CORS_ORIGIN_WHITELIST = ["http://<ip>"]`,
`TRMM_PROTO = "http"`, `MESH_SITE = "http://<ip>:8002"`, and the frontend `dist\env-config.js` must
carry `PROD_URL: "http://<ip>:8001"`. Re-run `manage.py initial_mesh_setup` after changing
`MESH_SITE`; MeshCentral's `meshcentral-data\config.json` `certUrl` should be `http://<ip>:8002/`.

## Limitations

- Server web terminal and server side scripts are disabled on Windows.
- `install.sh`, `update.sh`, `restore.sh` and `backup.sh` are Linux only; on Windows the stack is
  managed with `windows\services.ps1`.
- Celery runs with `--pool=solo` (no prefork on Windows).
- nginx for Windows is a development-grade build (no `reuseport`, no unix sockets).
- MeshCentral needs its own PostgreSQL database (`meshcentral`) and runs on Node.
