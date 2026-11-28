# Week 1 · 系统图与第一页笔记

> 日期：2026-11-28
> 代码：sesame-ml `a3910f6` + 本地补的 `src/sesame_ml/envs/core.py`（社区重建版）
> 环境：Deepin 25 / Python 3.11.18 / torch 2.13.0+cpu / MuJoCo 3.6.0

## 1. 我跑通了什么

```bash
uv run sesame-ml validate-model --seconds 5
uv run sesame-ml evaluate \
  --env SesameStand-v0 --env SesameRecovery-v0 --env SesameLocomotion-v0 \
  --policy cpg --episodes 10 --videos 2 \
  --output artifacts/baseline-eval
```

- [x] `validate-model` 通过（status ok）
- [x] baseline 生成 `report.json`、`episodes.csv`、6 个 MP4
- [x] 打开 6 个视频看过

## 2. 系统图

```text
                 ┌──────────────────────────────────┐
                 │          MuJoCo 500 Hz           │
                 │  8 actuators / 0.18 Nm / 384 g   │
                 └───────────────┬──────────────────┘
                                 │ state
                                 ▼
      ┌────────────────────────────────────────────────┐
      │ Observation（43 维，state 模式）               │
      │ [0:3]   up vector    [3:6]  accel               │
      │ [6:9]   gyro         [9:17] 指令角 - 站立角     │
      │ [17:25] 关节速度（非 privileged 时=0）          │
      │ [25:33] 上一帧 action                           │
      │ [33:36] 速度/转向 command                       │
      │ [36:40] 足底接触（非 privileged 时=0）          │
      │ [40:43] goal-relative truth（非 privileged=0）  │
      └───────────────────────┬────────────────────────┘
                              ▼
      ┌────────────────────────────────────────────────┐
      │ Policy：cpg / ppo            control 50 Hz     │
      └───────────────────────┬────────────────────────┘
                              ▼
      ┌────────────────────────────────────────────────┐
      │ Action（8 维）                                  │
      │ 围绕站立姿态的 residual → 绝对弧度              │
      │ 顺序：R1, R2, L1, L2, R4, R3, L3, L4            │
      └───────────────────────┬────────────────────────┘
                              ▼
              servo target → 下一帧 MuJoCo
```

关键点：

- 物理 500 Hz，策略/控制 50 Hz。
- 站立角：`[135, 45, 45, 135, 0, 180, 0, 180]` 度。
- MG90S 不反馈角度：策略看到的是“上一次指令角”，不是真实关节角。
- 相机只在 pixels / navigation / VLA 模式下加入；普通 state 模式没有相机。

## 3. Baseline 结果（cpg，10 seeds × 3 tasks）

| 任务 | 成功率 | 摔倒率 | 关键指标 |
|---|---:|---:|---|
| Stand | 100% | 0% | return 7.499；energy 0.016 J |
| Recovery | 0% | 0% | return 8.443；没摔倒但没达到稳定恢复 |
| Locomotion | 0% | 0% | linear RMSE 0.145 m/s（要求 ≤0.06）；yaw RMSE 1.17 rad/s（要求 ≤0.45） |
| 总体 | 33.3% | 0% | 30 episodes |

我的解释：

> cpg 能站住，但不会从倾倒中恢复，也不会按速度命令走；所以 Stand 成功、Recovery/Locomotion 失败，符合 baseline 的定位。

## 4. 视频观察

打开 `artifacts/baseline-eval/videos/`，每个任务看 seed0/seed1。

- [x] **Stand**：四脚着地，身体基本稳定；有轻微位置漂移/姿态微调，但没有摔倒。与 `success=1.0`、`fall=0` 一致。
- [x] **Recovery**：初始侧翻/仰翻，四脚朝上或侧向；cpg 没有翻身动作，基本保持躺姿到结束。
- [x] **Recovery**：没有看到“短暂站起又倒”；它一直没起来，所以 `fall_rate=0` 但 `success=0`。
- [x] **Locomotion**：基本原地，偶尔小步/转向，身体没有持续前进；脚在原地踏步/轻微滑移。
- [x] **Locomotion**：脚有轻微滑移，身体位移很小；`linear RMSE 0.145`、`yaw RMSE 1.17` 与视频一致。
- [x] **视频和指标一致**：Stand 稳定、Recovery 起不来、Locomotion 不跟踪，和报告数字对得上。

## 5. 我的 3 个问题（Week 2 要回答）

1. `core.py` 里 observation 的 43 维分别在哪里拼起来？
2. Stand / Recovery / Locomotion 的 reward 分别由哪些项组成？
3. 为什么 Recovery 的 `fall_rate` 是 0，`success` 却是 0？成功条件到底卡在哪一项？

## 6. Week 2 第一件事

```bash
cd /media/where/Data/github-project/sesame-sim/sesame-ml
source ~/sesame-env.sh

# 只看结构，不逐字读
sed -n '1,220p' docs/simulation.md
sed -n '1,220p' docs/architecture.md

# 找 observation / reward / success
grep -n "observation\|reward\|success\|privileged" src/sesame_ml/envs/core.py | head -40
```

## 7. 备注（环境踩坑）

- 上游缺 `src/sesame_ml/envs/core.py`，本地用 PR #2 的社区重建版补上，并在 `.gitignore` 加了 `!src/sesame_ml/envs/core.py`。
- 不要直接重跑 `uv sync`，可能把 CUDA 版 torch 装回来；现在用的是 `torch 2.13.0+cpu`。
- 根分区现在约 4G 空闲；`runs/`、`artifacts/` 都在 D 盘。
