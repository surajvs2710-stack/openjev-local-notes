# OpenJev — local deployment notes (explain-only)

By Suraj Singh. Notes and launcher glue only — **no OpenJev code or model weights are included or republished here.**

## What OpenJev is

[OpenJev](https://github.com/razorback16/openjev) is a third-party open-source "System One" decision server (Apache-2.0, upstream). It accepts a state plus typed questions (yes/no `noul`, `choice`, `score`) and returns probabilities/confidence read directly from model probabilities, using a Jev-compatible wire API (`POST /v1/systemone`). Upstream supports several backends/models, including DiffusionGemma and small encoder models such as Laya and Verdict — see the upstream README for the authoritative list, credits, and licences. OpenJev states it is not affiliated with or endorsed by TypeSafe AI.

## How it is used in this setup

- Run locally on CPU with a small-encoder backend, bound to localhost only.
- A local decision client routes typed questions (proceed / verify-first / stop-and-ask style choices) to it.
- Design rule: routing must fail open — if the local server is down, the caller falls back to a local default rather than blocking.
- Calibration/confidence thresholds are treated as policy, not as probabilities of correctness; low-confidence or ambiguous results abstain/escalate.

## Use

1. Clone and install upstream OpenJev yourself, following its README.
2. Point `OPENJEV_DIR` at that checkout (with its `.venv`), then run `./start-openjev.sh`.
3. Check `curl http://127.0.0.1:8080/v1/models`.

## Licence

Notes and `start-openjev.sh` in this repo: Apache-2.0 (see LICENSE). OpenJev itself remains under its upstream licence and authorship; see NOTICE.
