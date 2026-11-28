#!/usr/bin/env bash
set -euo pipefail

cd /media/where/Data/github-project/sesame-sim/sesame-ml
source ~/sesame-env.sh

OUT="artifacts/baseline-eval-$(date +%Y%m%d-%H%M%S)"
uv run sesame-ml evaluate \
  --env SesameStand-v0 \
  --env SesameRecovery-v0 \
  --env SesameLocomotion-v0 \
  --policy cpg \
  --episodes 10 \
  --videos 2 \
  --output "$OUT"

echo "Results: $OUT"
