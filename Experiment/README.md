# 🧠Tricks what I used for training AI Model

## 1. 🛠️ Automated Training Scripts: 
> [auto-run.sh](auto-run.sh)

You need a ShellScript to manage your execution of training python scripts (It's worse if using `python script.py` directly)
- Benefits:
  - Running multiple experiments with different parameters/configurations
  - Running background jobs and logging outputs terminal to files
  - Starting/stopping training processes easily
  - Monitoring training progress and resource usage (CPU/GPU/Memory)

You can even build `mini-app` with CLI interface to manage your training jobs.

![TUI-autorun.png](assets/TUI-autorun.png)