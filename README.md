# Pi Roam on Railway and Docker

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/pi-roam?utm_medium=integration&utm_source=button&utm_campaign=pi-roam)

Self-host [Pi Roam](https://pi.dev/roam), the open-source AI agent workspace by Earendil, on an always-on server and open it from your laptop, phone or tablet. No tunnel to set up.

Pi here is the [Pi coding agent](https://github.com/earendil-works/pi), not the Raspberry Pi.

> **Unofficial.** A community package, not made or endorsed by Earendil. It installs the unmodified upstream release from npm. Pi Roam itself is an alpha.

![Pi Roam running on a Railway domain, showing the Coding app and model providers](assets/pi-roam-desktop.png)

## What you get

- **Public HTTPS address** on your Railway domain, WebSockets included.
- **One-time owner sign-in link** printed in the logs. No default password.
- **Persistent storage**: sessions, sign-ins, keys, plugins and project files live on one `/data` volume.
- **Tested images**: every image must start, print a link and refuse unknown host names before it is pushed.
- **A container of its own**: agents run commands here, not on your personal computer.

## Deploy on Railway

1. [Deploy the template](https://railway.com/deploy/pi-roam) and wait until the service is online.
2. Open the service's **Deploy Logs** and scroll to the end.
3. Open the link under `OPEN THIS LINK TO SIGN IN`. It works once, for 10 minutes. Restart the service for a new one.
4. Add a model provider, then open **Coding** and start a session.

## Use Pi Roam on your phone

1. On a computer where you are signed in, open **Your settings → Sign-ins and security → Sign in another device**.
2. Scan the QR code with your phone, or open the link there.

The phone then has its own sign-in, which you can end from the same page. You don't need Radius, Earendil's optional remote access service.

## Run with Docker

Pi Roam answers only on host names it is told about, and expects HTTPS in front of it. Behind your own reverse proxy:

```sh
docker run -d --name pi-roam --restart unless-stopped \
  -p 127.0.0.1:8080:8080 \
  -e RAILWAY_PUBLIC_DOMAIN=roam.example.com \
  -v pi-roam:/data \
  ghcr.io/dielect/pi-roam-railway:latest
docker logs pi-roam
```

`RAILWAY_PUBLIC_DOMAIN` is the host name your proxy serves; Railway sets it for you. The proxy must pass on the original `Host` header and support WebSockets. The image is built for x86-64 only.

## Configuration

| Variable | Default | What it does |
| --- | --- | --- |
| `PORT` | `8080` | Port the container listens on |
| `RAILWAY_PUBLIC_DOMAIN` | set by Railway | Host name Pi Roam answers on |
| `ROAM_VERSION` | the release in the image | A release number such as `1.11.0`, or `latest`, checked at every start |
| `ROAM_EXTRA_HOSTS` | empty | More host names, comma-separated, such as a custom domain |

### Choosing a version

Set `ROAM_VERSION` to any [release on npm](https://www.npmjs.com/package/@earendil-works/pi-roam?activeTab=versions) from `1.11.0` on to stay on it, or to `latest` to get the newest release at every start. A release that isn't in the image is installed on the volume. If `latest` can't be fetched, the last version used is started.

A newer Pi Roam may convert your data. Back up before you upgrade, and don't expect to go back.

## How it works

Pi Roam listens on loopback only and refuses unknown host names, a guard against DNS rebinding. This image keeps that guard. Caddy forwards public traffic to it, and a [small plugin](plugin/server.ts) allows exactly your domain through Pi Roam's own plugin API.

## Security

- Whoever is signed in as the owner can run commands in the container and use its model credentials. Keep the sign-in link private.
- Pi Roam has no sandbox yet. Agents can read everything in this container, including its environment variables, so don't add secrets it doesn't need.
- Back up the `/data` volume. Pi Roam is an alpha.

## Troubleshooting

- **No sign-in link in the logs:** check that the service has a public domain, then redeploy.
- **"Link expired" or already used:** restart the service and open the new link.
- **403 on a custom domain or behind a reverse proxy:** Pi Roam refuses host names it doesn't know. On Railway, add the domain to `ROAM_EXTRA_HOSTS` and redeploy. With Docker, set `RAILWAY_PUBLIC_DOMAIN` to the public name, and make the proxy keep the `Host` header (nginx: `proxy_set_header Host $host;`).
- **Data gone after a redeploy:** make sure a volume is mounted at `/data`.

## License

The packaging in this repository is MIT. Pi Roam is MIT-licensed by its authors: [earendil-works/pi](https://github.com/earendil-works/pi). The Pi name and logo belong to Earendil and are used here only to identify the software.
