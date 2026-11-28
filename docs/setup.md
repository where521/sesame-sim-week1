# 环境与复现说明

## 机器

- Deepin 25（Linux），8 核 CPU，7.5G 内存
- Intel UHD 核显，**无 CUDA**
- Linux 根分区 ext4；D 盘 NTFS（`/media/where/Data`）
- 训练在原生 Linux 下完成，不用 WSL

## 磁盘策略

| 内容 | 位置 | 原因 |
|---|---|---|
| 代码、`runs/`、`artifacts/` | D 盘 `.../sesame-sim/sesame-ml` | 大文件，D 盘空间足够 |
| venv、uv 缓存、Python 3.11 | ext4 `/home/where/...` | NTFS 对符号链接/权限支持不完整 |
| 临时文件 | D 盘 `sesame-sim/tmp` | 避免根分区被临时文件占满 |

根分区装完 venv 后只剩约 4G，训练结果不要再往根分区写。

## 安装摘要

```bash
sudo apt install -y git curl libgl1 libegl1 libosmesa6 libglfw3 libglib2.0-0 ffmpeg
curl -LsSf https://astral.sh/uv/install.sh | sh
source ~/.local/bin/env

cd /media/where/Data/github-project/sesame-sim
git clone --depth 1 https://github.com/lukehollis/sesame-ml.git
cd sesame-ml

# venv 在 ext4
uv venv /home/where/.venvs/sesame-ml --python 3.11
uv sync --extra train --extra data --extra video --extra dev
```

## 上游 `core.py` 缺失

`sesame_ml.envs.__init__` 导入 `sesame_ml.envs.core`，但该文件没有被提交：
`.gitignore` 的 `core.*` 规则（原本用于 core dump）误伤了 `src/sesame_ml/envs/core.py`。
上游 issue：[lukehollis/sesame-ml#1](https://github.com/lukehollis/sesame-ml/issues/1)。

本地采用的修复：

1. 从 [PR #2](https://github.com/lukehollis/sesame-ml/pull/2) 取社区重建的 `core.py`，放到
   `src/sesame_ml/envs/core.py`。
2. 在 `.gitignore` 末尾加入：

```gitignore
!src/sesame_ml/envs/core.py
```

> 这是社区重建版，不是官方原文件；上游修复后建议替换。

## CPU 版 PyTorch

`uv sync` 的锁文件可能解析到 CUDA 版 torch（`2.13.0+cu130`），占用 2–3G。
在没有 NVIDIA GPU 的机器上换成 CPU wheel：

```bash
uv pip install --python "$SESAME_VENV/bin/python" \
  --force-reinstall "torch==2.13.0" \
  --index-url https://download.pytorch.org/whl/cpu

uv pip uninstall --python "$SESAME_VENV/bin/python" \
  cuda-bindings cuda-pathfinder cuda-toolkit \
  $(uv pip list --python "$SESAME_VENV/bin/python" | awk '$1 ~ /^nvidia-/ {print $1}') \
  triton
```

确认：

```bash
uv run python -c "import torch; print(torch.__version__, torch.cuda.is_available())"
# 2.13.0+cpu False
```

之后不要直接重跑 `uv sync`，否则可能按锁文件装回 CUDA 版。

## 本次运行

```bash
uv run sesame-ml validate-model --seconds 5
uv run sesame-ml evaluate \
  --env SesameStand-v0 \
  --env SesameRecovery-v0 \
  --env SesameLocomotion-v0 \
  --policy cpg \
  --episodes 10 \
  --videos 2 \
  --output artifacts/baseline-eval
```

输出目录已存在时 CLI 会拒绝覆盖；重跑请换新目录或用时间戳。
