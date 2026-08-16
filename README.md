# Deploy and Host FileCodeBox with Railway

[FileCodeBox](https://github.com/vastsa/FileCodeBox) is a passcode-based file and text sharing service. This production-oriented Railway wrapper deploys the official image with persistent storage, deterministic version pinning, and health checks.

## About Hosting FileCodeBox

FileCodeBox is a lightweight, self-managed drop box for temporary files and text snippets. Its Vue interface, FastAPI server, SQLite database, configuration, and local uploads run in one container. A Railway volume at `/app/data` keeps the database and uploaded content across redeployments, while Railway supplies TLS, a public domain, health checks, and restarts.

## Common Use Cases

- Share expiring files through short extraction codes
- Transfer text snippets between devices
- Run a private drop box for a team or household
- Accept controlled client uploads
- Connect S3-compatible or WebDAV storage from the admin panel

## Dependencies for FileCodeBox Hosting

- Official `lanol/filecodebox` container
- One Railway volume mounted at `/app/data`
- Railway public HTTP networking on port `12345`

### Deployment Dependencies

- [FileCodeBox source](https://github.com/vastsa/FileCodeBox)
- [FileCodeBox configuration guide](https://fcb-docs.aiuo.net/en/guide/configuration)
- [FileCodeBox storage guide](https://fcb-docs.aiuo.net/en/guide/storage)
- [Railway volumes](https://docs.railway.com/volumes/reference)

### Implementation Details

Configure one Railway service from this repository:

| Setting | Value |
| --- | --- |
| Container port | `12345` |
| Health check | `/health` |
| Volume mount | `/app/data` |
| `PORT` | `12345` |
| `HOST` | `0.0.0.0` |
| `WORKERS` | `1` |
| `LOG_LEVEL` | `info` |
| `FORWARDED_ALLOW_IPS` | `*` |

`/app/data` contains the SQLite database, configuration, and locally stored uploads. Always attach the volume before the first deployment. Keep one Uvicorn worker and one Railway replica because SQLite and a single writable Railway volume are not designed for horizontal replicas.

FileCodeBox 2.5.4 does not provide an administrator-password environment variable. On the first healthy deployment, open `/setup` immediately and create a unique administrator password. Until setup is complete, anyone who can reach the service can try to claim it.

Before public use, review upload size, expiration, file-type, rate-limit, and storage-quota settings. Anonymous file hosting can create moderation, malware, storage, and egress risk. `FORWARDED_ALLOW_IPS=*` is appropriate only when Railway ingress is the sole public path to the service.

Back up `/app/data` before upgrades. The immutable image digest prevents a moved upstream tag from silently changing new builds.

### Why Deploy FileCodeBox on Railway?

Railway keeps the container, persistent storage, public TLS, health checks, and redeployments together. You can start with a single service and later connect an external storage backend without managing a virtual machine.

## Version Pinning

| Item | Value |
| --- | --- |
| FileCodeBox release | `v2.5.4` |
| Official image | `lanol/filecodebox:2.5.4` |
| Multi-architecture image index | `sha256:cd1cf049d8c466b5992a4e51454e1a5558fa957068970d02702d86ca58478dc2` |
| Upstream source commit | [`287b647da100c41e07b827989c3bca222451e77f`](https://github.com/vastsa/FileCodeBox/commit/287b647da100c41e07b827989c3bca222451e77f) |

## Local Validation

With Docker running:

```bash
docker build --pull -t filecodebox-railway:2.5.4 .
docker volume create filecodebox-data
docker run --rm --name filecodebox \
  -p 12345:12345 \
  -v filecodebox-data:/app/data \
  filecodebox-railway:2.5.4
```

Then request `http://127.0.0.1:12345/health` and confirm the container is healthy. The upstream setup middleware returns setup HTML with HTTP 200 before initialization; after setup, `/health` returns the normal health response.

This community template is maintained independently and is not affiliated with FileCodeBox. FileCodeBox is licensed by its upstream authors under LGPL-3.0; the wrapper files in this repository use the MIT License.
