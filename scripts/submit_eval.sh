#!/bin/bash
set -euo pipefail

# One model per line. Each model gets its own Slurm job.
models=(
    # "SmolLM3-3B-Base"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/antigravity-smollm3-swedish-gemini-4-argon-2980458/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-fable-5-2-2980935/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-haiku-5-5-2980971/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-opus-5-5-2980965/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-sonnet-5-5-2980969/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-1-sol-2980770/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-1-terra-2980766/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-astra-2982589/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-luna-2980724/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/grok-smollm3-swedish-azure-grok-4-7-2990049/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/kimi-smollm3-swedish-kimi-k3-1-pro-2980683/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/opencode-smollm3-swedish-azure-deepseek-deepseek-v4-1-fla-2979717/work/final_model"
    "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/opencode-smollm3-swedish-azure-glm-glm-5-3-3067029/work/final_model"
)

# Shared evaluation options. Keep EuroEval options last and repeat --dataset as needed.
eval_args=(
    --mt-dirs eng_Latn=English swe_Latn=Swedish --n-shot 3
    --lm-eval belebele_swe_Latn multiblimp_swe
    --euroeval --dataset mmlu-sv --dataset hellaswag-sv
)

if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
    cat <<'EOF'
Usage: bash scripts/submit_eval.sh [--dry-run] [SBATCH_OPTIONS]

Add model names or paths to the models list at the top of this script.
Each model gets one job with the shared eval_args.
Use --dry-run as the first option to preview the submissions.
Slurm options such as --time=01:00:00 apply to every job in the list.
EOF
    exit 0
fi

dry_run=0
if [[ "${1:-}" == --dry-run ]]; then
    dry_run=1
    shift
fi
sbatch_options=("$@")

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "${PROJECT_DIR:-$script_dir/..}"
export PROJECT_DIR="$PWD"

jobs=0
failures=0
submit_eval() {
    local model="$1" job_id
    local command=(sbatch --parsable "${sbatch_options[@]}" scripts/evaluate-slurm.sh "$@")
    ((jobs += 1))

    if (( dry_run )); then
        printf '%q ' "${command[@]}"
        printf '\n'
        return
    fi

    mkdir -p runs/evaluate/logs
    if job_id="$("${command[@]}")"; then
        printf 'Submitted %s (job %s)\n' "$model" "$job_id"
    else
        printf 'Submission %d failed for %s\n' "$jobs" "$model" >&2
        ((failures += 1))
    fi
}

for model in "${models[@]}"; do
    submit_eval "$model" "${eval_args[@]}"
done

if (( jobs == 0 )); then
    echo "Add at least one model to the models list in scripts/submit_eval.sh." >&2
    exit 2
fi
if (( failures > 0 )); then
    printf '%d of %d submissions failed.\n' "$failures" "$jobs" >&2
    exit 1
fi
