#!/bin/bash
set -euo pipefail

# Run this script inside a Slurm allocation. For the local resource defaults,
# submit scripts/evaluate-slurm.sh instead.
usage() {
    cat <<'EOF'
Usage: bash scripts/evaluate.sh MODEL --mt-dirs CODE=NAME CODE=NAME \
         [--lm-eval TASK [TASK ...]] [OPTIONS] [--euroeval --dataset DATASET ...]
       bash scripts/evaluate.sh MODEL --euroeval --dataset DATASET [EUROEVAL_OPTIONS]

Run translation evaluation, EuroEval, or both inside an existing Slurm allocation.

  MODEL           Model directory under models/, models/NAME, or an absolute path.
  --mt-dirs       Required language code/name pairs; supply at least two.
                  All ordered translation directions are evaluated by default.
  --lm-eval       Optional lm_eval tasks, separated by spaces or commas.
  OPTIONS         Additional options accepted by scripts/evaluation/evaluate-mt.py.
  --euroeval      Append after translation options to run EuroEval in env-euroeval.
                  Place immediately after MODEL for EuroEval alone, which also accepts
                  Hugging Face IDs. All following arguments go to the EuroEval CLI.
                  Repeat --dataset to evaluate multiple datasets.

Common options:
  --n-shot N      Few-shot examples per prompt (default: 3; use 0 without data/dev).
  --dev-dir DIR   Aligned examples for few-shot evaluation.
  --output FILE   Override the default translation JSON path.
  --no-comet      Skip COMET scoring (enabled by default: Unbabel/wmt22-comet-da).
  --comet-model MODEL  Use a Hugging Face model ID or local COMET .ckpt.
  --comet-batch-size N  COMET batch size (default: 8).
  --comet-gpus N   COMET devices: 0 for CPU, 1 for GPU (default: 1).
  --validate-only Check translation data without inference, scoring, or reporting.

Results: runs/evaluate/LABEL__job-EVAL_JOB_ID/{translation.json,lm-eval_*.json,summary.xlsx}
LABEL uses the training run name for artifacts under runs/.../RUN_ID/work/.
EuroEval saves euroeval_benchmark_results.jsonl and adds Accuracy to summary.xlsx.
Translation samples are saved beside the JSON for later COMET scoring.
COMET runs by default after the translation process exits. See docs/evaluation.md for setup.

Environment:
  PROJECT_DIR     Repository path (defaults to this project's host path).
  COMET_PYTHON    Separate COMET interpreter (default: PROJECT_DIR/env-comet/bin/python).

Example (inside a Slurm allocation):
  bash scripts/evaluate.sh SmolLM3-3B \
    --mt-dirs eng_Latn=English swe_Latn=Swedish --n-shot 0 \
    --lm-eval belebele_swe_Latn --euroeval --dataset hellaswag-sv

  bash scripts/evaluate.sh HuggingFaceTB/SmolLM3-3B --euroeval --dataset hellaswag-sv

Use scripts/evaluate-slurm.sh to request the local Slurm resources.
EOF
}

if (( $# == 0 )); then
    usage >&2
    exit 2
fi
if [[ "$1" == -h || "$1" == --help ]]; then
    usage
    exit 0
fi

MODEL="$1"
shift
PROJECT_DIR="${PROJECT_DIR:-/scratch/project_2008161/zihao/LangAcqBench}"

prepare_run_dir() {
    local job_id model_path model_name training_run
    local training_run_pattern='/runs/([^/]+/)*([^/]+-[0-9]+)/work/'
    job_id="${SLURM_JOB_ID:?Run this script inside a Slurm allocation}"
    model_path="${MODEL%/}"
    model_name="${model_path##*/}"
    if [[ "$model_path" =~ $training_run_pattern ]] ||
       [[ -d "$model_path" && "$(realpath -e -- "$model_path")" =~ $training_run_pattern ]]; then
        training_run="${BASH_REMATCH[2]}"
        if [[ "$model_name" == final_model ]]; then
            model_name="$training_run"
        else
            model_name="$training_run--$model_name"
        fi
    fi
    model_name="$(printf '%s' "$model_name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9._-]+/-/g; s/^-+//; s/-+$//')"
    RUN_DIR="$PROJECT_DIR/runs/evaluate/${model_name}__job-${job_id}"
    EUROEVAL_RESULTS="$RUN_DIR/euroeval_benchmark_results.jsonl"
    mkdir -p "$RUN_DIR"
}

run_euroeval() (
    cd "$PROJECT_DIR" || exit
    if declare -F deactivate >/dev/null; then
        deactivate || exit
    fi
    module --force purge || exit
    module load python-vllm/0.29.0 || exit
    source env-euroeval/bin/activate || exit

    cd "$RUN_DIR" || exit
    srun euroeval --model "$MODEL" --raise-errors \
        --cache-dir "$PROJECT_DIR/runs/evaluate/.euroeval_cache" "$@"
)

if [[ "${1:-}" == --euroeval ]]; then
    shift
    if [[ "$MODEL" != /* ]]; then
        if [[ -d "$MODEL" ]]; then
            MODEL="$(realpath -s -- "$MODEL")"
        elif [[ -d "$PROJECT_DIR/$MODEL" ]]; then
            MODEL="$PROJECT_DIR/$MODEL"
        elif [[ -d "$PROJECT_DIR/models/$MODEL" ]]; then
            MODEL="$PROJECT_DIR/models/$MODEL"
        fi
    fi
    MODEL="${MODEL%/}"
    prepare_run_dir
    run_euroeval "$@"
    if [[ -s "$EUROEVAL_RESULTS" ]]; then
        "$PROJECT_DIR/env-eval/bin/python" "$PROJECT_DIR/scripts/evaluation/evaluate-report.py" \
            --euroeval-jsonl "$EUROEVAL_RESULTS" --output "$RUN_DIR/summary.xlsx"
    fi
    echo "Evaluation results: $RUN_DIR"
    exit 0
fi

lm_eval_tasks=""
has_mt_dirs=0
evaluator_args=()
translation_output=""
comet_enabled=1
comet_model="Unbabel/wmt22-comet-da"
comet_batch_size=8
comet_gpus=1
validate_only=0
euroeval_enabled=0
euroeval_args=()
while (( $# )); do
    case "$1" in
        --euroeval)
            euroeval_enabled=1
            shift
            euroeval_args=("$@")
            break
            ;;
        --no-comet)
            comet_enabled=0
            shift
            ;;
        --comet)
            comet_enabled=1
            shift
            ;;
        --comet-model|--comet-model=*|--comet-batch-size|--comet-batch-size=*|--comet-gpus|--comet-gpus=*)
            option="${1%%=*}"
            if [[ "$1" == *=* ]]; then
                value="${1#*=}"
                shift
            else
                if (( $# < 2 )) || [[ "$2" == -* ]]; then
                    echo "$1 requires a value." >&2
                    exit 2
                fi
                value="$2"
                shift 2
            fi
            if [[ -z "$value" ]]; then
                echo "$option requires a value." >&2
                exit 2
            fi
            case "$option" in
                --comet-model) comet_model="$value" ;;
                --comet-batch-size) comet_batch_size="$value" ;;
                --comet-gpus) comet_gpus="$value" ;;
            esac
            ;;
        --validate-only)
            validate_only=1
            evaluator_args+=("$1")
            shift
            ;;
        --lm-eval|--lm-eval=*)
            if [[ "$1" == *=* ]]; then
                lm_eval_tasks="${lm_eval_tasks:+$lm_eval_tasks,}${1#*=}"
            fi
            shift
            while (( $# )) && [[ "$1" != -* ]]; do
                lm_eval_tasks="${lm_eval_tasks:+$lm_eval_tasks,}$1"
                shift
            done
            if [[ -z "$lm_eval_tasks" ]]; then
                echo "--lm-eval requires at least one task name." >&2
                exit 2
            fi
            ;;
        --mt-dirs|--mt-dirs=*)
            has_mt_dirs=1
            evaluator_args+=("$1")
            shift
            ;;
        --output)
            if (( $# < 2 )) || [[ "$2" == -* ]]; then
                echo "--output requires a file path." >&2
                exit 2
            fi
            translation_output="$2"
            evaluator_args+=("$1" "$2")
            shift 2
            ;;
        --output=*)
            translation_output="${1#*=}"
            if [[ -z "$translation_output" ]]; then
                echo "--output requires a file path." >&2
                exit 2
            fi
            evaluator_args+=("$1")
            shift
            ;;
        *)
            evaluator_args+=("$1")
            shift
            ;;
    esac
done
if [[ ! "$comet_batch_size" =~ ^[1-9][0-9]*$ ]] || [[ ! "$comet_gpus" =~ ^[01]$ ]]; then
    echo "COMET requires --comet-batch-size > 0 and --comet-gpus 0 or 1." >&2
    exit 2
fi
if (( ! has_mt_dirs )); then
    echo "Missing --mt-dirs; provide at least two CODE=NAME values." >&2
    exit 2
fi

cd "${PROJECT_DIR}"

module --force purge
module load python-vllm/0.29.0
source env-eval/bin/activate

comet_python="${COMET_PYTHON:-$PROJECT_DIR/env-comet/bin/python}"
if (( comet_enabled && ! validate_only )) && [[ ! -x "$comet_python" ]]; then
    echo "COMET interpreter not found: $comet_python" >&2
    echo "Create the separate env-comet environment using docs/evaluation.md; do not install COMET into env-eval." >&2
    exit 2
fi

case "$MODEL" in
    /*) ;;
    models/*) MODEL="$PROJECT_DIR/$MODEL" ;;
    *) MODEL="$PROJECT_DIR/models/$MODEL" ;;
esac
test -d "$MODEL" || {
    echo "Model directory not found: $MODEL" >&2
    exit 2
}

prepare_run_dir
translation_output="${translation_output:-$RUN_DIR/translation.json}"

# Extra arguments can override these defaults, including --n-shot and --output.
srun python -u "$PROJECT_DIR/scripts/evaluation/evaluate-mt.py" \
    --model "$MODEL" \
    --test-dir "$PROJECT_DIR/data/test" \
    --dev-dir "$PROJECT_DIR/data/dev" \
    --n-shot 3 \
    --output "$RUN_DIR/translation.json" \
    "${evaluator_args[@]}"

if (( validate_only )); then
    exit 0
fi

if (( comet_enabled )); then
    srun "$comet_python" -u "$PROJECT_DIR/scripts/evaluation/evaluate-comet.py" \
        --translation "$translation_output" --model "$comet_model" \
        --batch-size "$comet_batch_size" --gpus "$comet_gpus"
fi

if [[ -n "$lm_eval_tasks" ]]; then
    srun lm_eval \
        --model_args "pretrained=$MODEL,trust_remote_code=True" \
        --device cuda:0 \
        --batch_size 4 \
        --tasks "$lm_eval_tasks" \
        --num_fewshot 0 \
        --output_path "$RUN_DIR/lm-eval.json"
else
    echo "Skipping lm_eval: pass --lm-eval to run monolingual tasks."
fi

report_args=(--translation "$translation_output" --output "$RUN_DIR/summary.xlsx")
if [[ -n "$lm_eval_tasks" ]]; then
    report_args+=(--lm-eval-dir "$RUN_DIR")
fi
euroeval_status=0
if (( euroeval_enabled )); then
    run_euroeval "${euroeval_args[@]}" || euroeval_status=$?
    if [[ -s "$EUROEVAL_RESULTS" ]]; then
        report_args+=(--euroeval-jsonl "$EUROEVAL_RESULTS")
    fi
fi
python "$PROJECT_DIR/scripts/evaluation/evaluate-report.py" "${report_args[@]}"
if (( euroeval_status != 0 )); then
    exit "$euroeval_status"
fi
echo "Evaluation results: $RUN_DIR"
