#!/bin/sh

cloudflared tunnel run --token $CF_TOKEN &
vllm serve --host 0.0.0.0 --model $MODEL &

wait -n
exit $?
