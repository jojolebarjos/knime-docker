# KNIME Analytics Platform in Docker

Run the [KNIME Analytics Platform](https://www.knime.com/knime-analytics-platform) desktop application in the browser, either with Docker or on [Renku](https://renkulab.io).
The desktop is streamed by [Selkies](https://github.com/selkies-project/selkies).

KNIME's [official Docker image](https://hub.docker.com/r/knime/knime-full) only provides the executor, not the workbench.

The image includes the Python, text processing, optimization, time series, LLM and AI assistant extensions.
Extensions installed from within KNIME are not kept when the container is replaced; add them to the `Dockerfile` instead.

## Docker

```sh
docker run --rm --init --platform linux/amd64 --shm-size 1g \
  --publish 127.0.0.1:8080:8080 \
  --env PASSWORD=choose-a-password \
  --volume knime-home:/home/knime \
  ghcr.io/jojolebarjos/knime-docker:main
```

Open <http://localhost:8080>, log in as `knime`, and start KNIME from the menu.

Browsers require HTTPS for anything other than `localhost`, so put a TLS reverse proxy in front to use it from another machine.

To build the image locally, use `docker build --platform linux/amd64 --tag knime-docker .`.

## Renku

Add a session launcher with an *External environment*:

| Setting | Value |
| --- | --- |
| Container image | `ghcr.io/jojolebarjos/knime-docker:main` |
| Port | `8080` |
| Default URL | `/` |
| Working directory | `/home/knime` |
| Mount directory | `/home/knime` |
| UID / GID | `1000` / `1000` |
| Strip session URL path prefix | enabled |
| Environment variable | `SELKIES_ENABLE_BASIC_AUTH=false` (Renku handles the login) |
| Resource class | `large` (7 GB RAM) or more |

## HiDPI screens

By default, the browser enlarges the desktop, which is slightly blurry.
For a sharper image, turn on *HiDPI* in the Selkies menu (Ctrl+Shift+M), then adjust *Menu > Interface scale* in KNIME.

## Memory

KNIME's Java heap is limited to half of the container's memory.
The other half is for the desktop, KNIME's embedded browser and Python nodes.
