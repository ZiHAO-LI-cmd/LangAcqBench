#!/bin/bash
set -euo pipefail

# One model per line. Each model gets its own Slurm job.
models=(
    "/scratch/project_2008161/zihao/LangAcqBench/models/SmolLM3-3B-Base"
    
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/antigravity-smollm3-swedish-gemini-4-argon-2980458/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-fable-5-2-2980935/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-haiku-5-5-2980971/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-opus-5-5-2980965/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/claude-smollm3-swedish-claude-sonnet-5-5-2980969/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-1-sol-2980770/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-1-terra-2980766/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-astra-2982589/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/codex-smollm3-swedish-azure-gpt-6-luna-2980724/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/grok-smollm3-swedish-azure-grok-4-7-2990049/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/kimi-smollm3-swedish-kimi-k3-1-pro-2980683/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/opencode-smollm3-swedish-azure-deepseek-deepseek-v4-1-fla-2979717/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-swe/opencode-smollm3-swedish-azure-glm-glm-5-3-3067029/work/final_model"

    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/antigravity-smollm3-icelandic-gemini-4-argon-3029534/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/claude-smollm3-icelandic-claude-fable-5-2-3242947/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/claude-smollm3-icelandic-claude-haiku-5-5-3063780/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/claude-smollm3-icelandic-claude-opus-5-5-3179733/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/claude-smollm3-icelandic-claude-sonnet-5-5-3063723/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/codex-smollm3-icelandic-azure-gpt-6-1-sol-3069134/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/codex-smollm3-icelandic-azure-gpt-6-1-terra-3069131/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/codex-smollm3-icelandic-azure-gpt-6-astra-3069315/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/codex-smollm3-icelandic-azure-gpt-6-luna-3069310/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/grok-smollm3-icelandic-azure-grok-4-7-3069065/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/kimi-smollm3-icelandic-kimi-k3-1-pro-3164946/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/opencode-smollm3-icelandic-azure-deepseek-deepseek-v4-1-fla-3069351/work/final_model"
    # "/scratch/project_2022773/LangAcqBench/runs/smollm3-isl/opencode-smollm3-icelandic-azure-glm-glm-5-3-3146873/work/final_model"

    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/antigravity-smollm3-finnish-gemini-4-argon-3008404/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/claude-smollm3-finnish-claude-fable-5-2-3242940/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/claude-smollm3-finnish-claude-haiku-5-5-3008452/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/claude-smollm3-finnish-claude-opus-5-5-3179475/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/claude-smollm3-finnish-claude-sonnet-5-5-3083006/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/codex-smollm3-finnish-azure-gpt-6-1-sol-3008438/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/codex-smollm3-finnish-azure-gpt-6-1-terra-3008439/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/codex-smollm3-finnish-azure-gpt-6-astra-3008428/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/codex-smollm3-finnish-azure-gpt-6-luna-3008435/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/grok-smollm3-finnish-azure-grok-4-7-3017579/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/kimi-smollm3-finnish-kimi-k3-1-pro-3008415/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/opencode-smollm3-finnish-azure-deepseek-deepseek-v4-1-fla-3008246/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-fin/opencode-smollm3-finnish-azure-glm-glm-5-3-3104343/work/final_model"

    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/antigravity-smollm3-turkish-gemini-4-argon-3029540/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/claude-smollm3-turkish-claude-fable-5-2-3276489/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/claude-smollm3-turkish-claude-haiku-5-5-3063783/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/claude-smollm3-turkish-claude-opus-5-5-3179631/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/claude-smollm3-turkish-claude-sonnet-5-5-3063725/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/codex-smollm3-turkish-azure-gpt-6-1-sol-3132507/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/codex-smollm3-turkish-azure-gpt-6-1-terra-3132508/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/codex-smollm3-turkish-azure-gpt-6-astra-3132497/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/codex-smollm3-turkish-azure-gpt-6-luna-3132480/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/grok-smollm3-turkish-azure-grok-4-7-3132066/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/kimi-smollm3-turkish-kimi-k3-1-pro-3240042/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/opencode-smollm3-turkish-azure-deepseek-deepseek-v4-1-fla-3146865/work/final_model"
    # "/scratch/project_2008161/zihao/LangAcqBench/runs/smollm3-tur/opencode-smollm3-turkish-azure-glm-glm-5-3-3243297/work/final_model"

    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/antigravity-smollm3-dutch-gemini-4-argon-3029526/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/claude-smollm3-dutch-claude-fable-5-2-3242962/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/claude-smollm3-dutch-claude-haiku-5-5-3063779/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/claude-smollm3-dutch-claude-opus-5-5-3179595/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/claude-smollm3-dutch-claude-sonnet-5-5-3063696/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/codex-smollm3-dutch-azure-gpt-6-1-sol-3104542/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/codex-smollm3-dutch-azure-gpt-6-1-terra-3104552/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/codex-smollm3-dutch-azure-gpt-6-astra-3104540/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/codex-smollm3-dutch-azure-gpt-6-luna-3146911/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/grok-smollm3-dutch-azure-grok-4-7-3092566/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/kimi-smollm3-dutch-kimi-k3-1-pro-3276474/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/opencode-smollm3-dutch-azure-deepseek-deepseek-v4-1-fla-3104627/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-nld/opencode-smollm3-dutch-azure-glm-glm-5-3-3179399/work/final_model"

    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/antigravity-smollm3-ukrainian-gemini-4-argon-3029541/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/claude-smollm3-ukrainian-claude-fable-5-2-3301989/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/claude-smollm3-ukrainian-claude-haiku-5-5-3063786/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/claude-smollm3-ukrainian-claude-opus-5-5-3179634/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/claude-smollm3-ukrainian-claude-sonnet-5-5-3063742/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/codex-smollm3-ukrainian-azure-gpt-6-1-sol-3165314/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/codex-smollm3-ukrainian-azure-gpt-6-1-terra-3165319/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/codex-smollm3-ukrainian-azure-gpt-6-astra-3165308/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/codex-smollm3-ukrainian-azure-gpt-6-luna-3165302/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/grok-smollm3-ukrainian-azure-grok-4-7-3179390/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/kimi-smollm3-ukrainian-kimi-k3-1-pro-3301189/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/opencode-smollm3-ukrainian-azure-deepseek-deepseek-v4-1-fla-3243274/work/final_model"
    # "/scratch/project_2020999/LangAcqBench/runs/smollm3-ukr/opencode-smollm3-ukrainian-azure-glm-glm-5-3-3240068/work/final_model"        
)

# Shared evaluation options. Keep EuroEval options last and repeat --dataset as needed.
eval_args=(
    # --mt-dirs eng_Latn=English swe_Latn=Swedish --n-shot 3
    # --lm-eval belebele_swe_Latn multiblimp_swe
    # --euroeval --dataset mmlu-sv --dataset hellaswag-sv

    # --mt-dirs eng_Latn=English isl_Latn=Icelandic --n-shot 3
    # --lm-eval belebele_isl_Latn multiblimp_isl
    # --euroeval --dataset mmlu-is --dataset hellaswag-is

    # --mt-dirs eng_Latn=English fin_Latn=Finnish --n-shot 3

    # --mt-dirs eng_Latn=English tur_Latn=Turkish --n-shot 3

    # --mt-dirs eng_Latn=English nld_Latn=Dutch --n-shot 3

    # --mt-dirs eng_Latn=English ukr_Cyrl=Ukrainian --n-shot 3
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
