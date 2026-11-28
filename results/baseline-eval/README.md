# Baseline evaluation

- Policy: `cpg` (central pattern generator baseline, not PPO)
- Tasks: `SesameStand-v0`, `SesameRecovery-v0`, `SesameLocomotion-v0`
- Seeds: 0–9, 1 episode per seed, 10 episodes per task
- Videos: 2 per task (`seed0`, `seed1`), 50 fps, external view
- `report.json`: full per-episode + summary metrics
- `episodes.csv`: flat table for analysis
