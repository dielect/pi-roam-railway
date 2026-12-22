# Deploy and Host Pi Roam on Railway

[Pi Roam](https://pi.dev/roam) is Earendil's open-source workspace for AI agents. It ships with a coding app and lets agents build their own plugins and apps. Run it on an always-on server, then open it from any browser on your laptop, phone or tablet and pick up where you left off.

![Pi Roam on Railway: Coding app and model providers](https://raw.githubusercontent.com/dielect/pi-roam-railway/main/assets/pi-roam-desktop.png)

## About Hosting Pi Roam

Pi Roam is a server that keeps your sessions, sign-ins and files. By default it listens on localhost only, so reaching it from a phone normally needs a tunnel. This template gives it a public HTTPS domain, WebSockets, a health check and a persistent volume in one service. There is no default password: you sign in with a one-time link from the deploy logs. Agents run commands inside this container instead of on your personal computer.

This is an unofficial community template that installs the unmodified upstream build. Pi Roam is still an alpha, so keep backups.

## Getting Started

1. Deploy the template and wait until the service is online.
2. Open the service's **Deploy Logs** and scroll to the end.
3. Open the link under `OPEN THIS LINK TO SIGN IN`. It works once, for 10 minutes. Restart the service for a new one.
4. Add a model provider, then open **Coding** and start a session.

To use Pi Roam on your phone, open **Your settings → Sign-ins and security → Sign in another device**.

## Common Use Cases

- Run a coding agent that keeps working after you close your laptop
- Continue the same agent session from your phone or another computer
- Keep agent commands and files off your personal machine
- Invite someone into a session with a role you choose

## Dependencies for Pi Roam Hosting

- An API key or account for a model provider, such as OpenRouter, Anthropic, OpenAI or Google
- A modern browser

### Deployment Dependencies

- [Template source and Dockerfile](https://github.com/dielect/pi-roam-railway)
- [Pi Roam documentation](https://docs.earendil.com/pi/latest/roam)
- [Pi source code](https://github.com/earendil-works/pi)

### Implementation Details

| Variable | Default | What it does |
| --- | --- | --- |
| `ROAM_VERSION` | `tested` | `tested` runs the build this template was tested with. `latest` installs the newest upstream release at every start |
| `PORT` | `8080` | Port behind the public domain. Leave as is |
| `ROAM_EXTRA_HOSTS` | not set | Your custom domain, if you add one |

Everything is stored on the volume at `/data`. A newer Pi Roam may convert your data, so back up before switching to `latest`, and don't expect to go back.

In our test the idle service used about 220 MB of memory, with peaks around 430 MB. Agent work needs more. Model usage is billed by your provider.

## Frequently Asked Questions

**Where is the sign-in link?** At the end of the Deploy Logs, not the Build Logs. If it has expired, restart the service.

**Do I need Radius?** No. Radius is Earendil's optional service for remote access. This template uses your Railway domain instead.

**How is this different from a Pi CLI template?** The Pi CLI is a terminal coding agent. Pi Roam is a web workspace with sessions, apps, plugins and roles for several people.

**Is it safe to expose?** Every visitor must sign in, but Pi Roam has no sandbox yet. Whoever signs in as the owner can run commands in this container, so keep the link private and don't store unrelated secrets here.

**Can I use a custom domain?** Yes. Add it in Railway, set it as `ROAM_EXTRA_HOSTS` and redeploy.

## Why Deploy Pi Roam on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying Pi Roam on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.
