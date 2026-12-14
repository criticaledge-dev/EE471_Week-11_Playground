# EE471 Week 12 — Task 1: Hermes + Telegram

The recorded Task 1 demo uses **Hermes Agent** in Docker, **Telegram** for the private conversation, and Hermes' **ChatGPT/Codex subscription provider** (`openai-codex`) with model `gpt-6.2-sol`. OpenCode and Codex are distinct integrations. An earlier Ollama test verified local model connectivity; the final Telegram model-and-time response used the Codex provider.

## Start in an isolated environment

Use Docker Compose on a host or VM without personal mail, banking, or university sessions available to the agent. The Compose template persists Hermes state in a named volume and publishes no host ports. It does not mount host files, GitHub credentials, or the Docker socket. In this container, Hermes' **Local** terminal backend runs commands inside the container.

Run the following from this directory:

```powershell
docker compose run --rm hermes model
docker compose run --rm hermes gateway setup
docker compose up -d
```

1. In the model wizard, select **ChatGPT or Codex Subscription**, complete device authorization in your browser, and select `gpt-6.2-sol` if it is available in your account. Do not copy authorization codes into the repository. Do not use an API key if you intend to use subscription access.
2. In gateway setup, choose **Telegram**. Enter your own bot token and one allowed numeric user ID: your own. Do not allow everyone and do not add the bot to a group.
3. Alternatively, after selecting Telegram, pass the Telegram values using a local `.env` based on `.env.example`. Use one source for these values; if you use the wizard to store them in the volume, a host `.env` is unnecessary.
4. Use only necessary tools. Do not install marketplace skills for this exercise. Leave GitHub credentials unconfigured for this setup-only task.

## Verify Task 1

In the private Telegram conversation, send:

> Which model are you running on, and what is the current time on your machine?

The bot should report its actual model and current time with the timezone. Verify the access restriction locally:

```powershell
docker compose exec hermes hermes config get TELEGRAM_ALLOWED_USERS
```

The output should contain exactly one ID. Show the Telegram response and the allow-list check in `Task-1.avi`, with the bot token and any authentication screens off camera. The video is submitted separately. Do not commit live `.env` files, Telegram tokens, OAuth state, actual Telegram IDs, or chat logs.

References: [Hermes Docker setup](https://hermesagent.com/docs/user-guide/docker), [Hermes providers](https://hermesagent.com/docs/integrations/providers), [Hermes Telegram setup](https://hermesagent.com/docs/user-guide/messaging/telegram).
