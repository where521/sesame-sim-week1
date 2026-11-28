# Sesame Sim2Real Lab · Week 1

> 0 元仿真 · MuJoCo · CPU-only · 8-DoF Sesame 四足 baseline

这是我在 [Sesame ML](https://github.com/lukehollis/sesame-ml) 上完成的第 1 周：
把 MuJoCo 环境跑通，用 `cpg` 基线在 Stand / Recovery / Locomotion 三个任务上做 10 个种子的评估，
并记录系统图、指标和失败现象。

## 本周成果

- ✅ `sesame-ml validate-model` 通过（MuJoCo 3.6.0，8 actuators，0.384 kg）
- ✅ 3 个任务 × 10 seeds 的 baseline 评估
- ✅ 6 个 50 fps MP4 + `report.json` + `episodes.csv`
- ✅ 系统图与一页笔记：[notes/week1.md](notes/week1.md)
- ✅ 记录了上游 `core.py` 缺失问题的修复方式：[docs/setup.md](docs/setup.md)

## Baseline 结果（policy = cpg）

| 任务 | 成功率 | 摔倒率 | 关键指标 |
|---|---:|---:|---|
| **Stand** | **100%** | 0% | return 7.499；energy 0.016 J |
| **Recovery** | **0%** | 0% | return 8.443；没有摔倒，但未达到“持续 0.5 秒稳定直立” |
| **Locomotion** | **0%** | 0% | linear RMSE 0.145 m/s（要求 ≤0.06）；yaw RMSE 1.17 rad/s（要求 ≤0.45） |
| **总体** | **33.3%** | 0% | 30 episodes |

**解释：** `cpg` 能站住，但不会从倾倒中恢复，也不会按速度命令走。这个结果符合 baseline 的定位，
也给后面 PPO 训练留出了明确的提升空间。

## 仿真预览

| Stand | Recovery |
|---|---|
| ![stand](results/stand-seed0-episode0-sheet.png) | ![recovery](results/recovery-seed0-episode0-sheet.png) |

| Locomotion |
|---|
| ![locomotion](results/locomotion-seed0-episode0-sheet.png) |

## 视频

完整 MP4 在 [`results/baseline-eval/videos/`](results/baseline-eval/videos/)：

- `stand-seed0-episode0.mp4`
- `stand-seed1-episode0.mp4`
- `recovery-seed0-episode0.mp4`
- `recovery-seed1-episode0.mp4`
- `locomotion-seed0-episode0.mp4`
- `locomotion-seed1-episode0.mp4`

## 环境

| 项目 | 配置 |
|---|---|
| 系统 | Deepin 25（Linux） |
| CPU | 8 核 |
| 内存 | 7.5 GB |
| GPU | Intel UHD（无 CUDA） |
| Python | 3.11.18（uv 管理） |
| PyTorch | 2.13.0+cpu |
| MuJoCo | 3.6.0 |
| 仓库位置 | D 盘 `/media/where/Data/github-project/sesame-sim/sesame-ml` |
| venv | ext4 `/home/where/.venvs/sesame-ml` |

## 复现

```bash
cd /media/where/Data/github-project/sesame-sim/sesame-ml
source ~/sesame-env.sh

uv run sesame-ml validate-model --seconds 5

OUT=artifacts/baseline-eval-$(date +%Y%m%d-%H%M%S)
uv run sesame-ml evaluate \
  --env SesameStand-v0 \
  --env SesameRecovery-v0 \
  --env SesameLocomotion-v0 \
  --policy cpg \
  --episodes 10 \
  --videos 2 \
  --output "$OUT"
```

更完整的安装与排错见 [docs/setup.md](docs/setup.md)。

## 已知上游问题

`sesame-ml` 的 `.gitignore` 中 `core.*` 规则误伤了 `src/sesame_ml/envs/core.py`，导致
`ModuleNotFoundError: No module named 'sesame_ml.envs.core'`（上游
[issue #1](https://github.com/lukehollis/sesame-ml/issues/1)）。

本仓库使用 [PR #2](https://github.com/lukehollis/sesame-ml/pull/2) 中的社区重建版
`core.py` 跑通流程；它**不是**官方原文件，后续如果上游修复，应替换为官方文件。
详见 [docs/setup.md](docs/setup.md)。

## 下一步（Week 2）

- 读 `docs/simulation.md` / `docs/architecture.md`
- 在 `src/sesame_ml/envs/core.py` 中找到 observation / reward / success
- 回答笔记里的 3 个问题
- 再开始 PPO，而不是现在

## 上游与许可

- 上游项目：[dorianborian/sesame-robot](https://github.com/dorianborian/sesame-robot)（Apache-2.0）
- 仿真/训练栈：[lukehollis/sesame-ml](https://github.com/lukehollis/sesame-ml)（Apache-2.0）
- 视频由上游 MuJoCo 模型与素材渲染；`core.py` 重建版来自 PR #2。
- 本仓库的笔记与实验记录由我整理，详见 [NOTICE.md](NOTICE.md)。
