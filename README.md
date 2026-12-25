# ComfyUI (CPU) + Realistic Vision on GitHub Codespaces

Free image generation host: ComfyUI in CPU mode with the Realistic Vision
V6.0 B1 model, running in a GitHub Codespace. No GPU, so each image takes
a few minutes — but it costs $0 within the free personal quota
(120 core-hours/month on GitHub Free = 30 hours on a 4-core machine).

## Launch

1. Create a new GitHub repository (private is fine) and upload these files,
   keeping the `.devcontainer/` folder.
2. On the repo page: **Code → Codespaces → Create codespace on main**.
   Choose a **4-core** machine if offered (faster generation; 2-core works
   but is slower). Setup runs automatically and takes several minutes
   (CPU PyTorch + ~2.3 GB of models).
3. In the codespace terminal, run:

   ```bash
   bash start.sh
   ```

   It prints your API token. Keep it private.
4. **PORTS tab** (next to Terminal): right-click port **8189** →
   **Port Visibility → Public**. Keep **8188 private**.
   Your API base URL is `https://<codespace-name>-8189.app.github.dev`.
5. Give Emily the API URL + token, and she will wire up the Space sidebar
   page (prompt box, portrait/landscape, Generate button) to call it.

## Day to day

- Codespaces stop after 30 minutes idle. Restart from
  <https://github.com/codespaces>, then run `bash start.sh` again.
  The URL and token stay the same for the life of the codespace.
- Storage counts while the codespace exists. Delete codespaces you no
  longer use.
- Without a payment method on your GitHub account, usage blocks at the
  free quota instead of billing you.

## Files

- `.devcontainer/devcontainer.json` — Python 3.12 environment, forwards
  ports 8188/8189, runs setup on creation.
- `setup.sh` — installs ComfyUI (CPU PyTorch) and downloads Realistic
  Vision V6.0 B1 + the recommended VAE. Safe to re-run.
- `start.sh` — starts ComfyUI and the token proxy, prints the token.
- `proxy.py` — token-protected API proxy on 8189. ComfyUI has no auth of
  its own, so only the proxy port should ever be public.
