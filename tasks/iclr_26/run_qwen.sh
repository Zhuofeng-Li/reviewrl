#!/bin/bash

############ [1] Batching Run ############
PROJECT_DIR="./"

############
# Define multiple LLMs to run
LLMS=(
    "Qwen/Qwen2.5-1.5B-Instruct"
    "Qwen/Qwen2.5-3B-Instruct"
    "Qwen/Qwen2.5-7B-Instruct"
    "Qwen/Qwen2.5-14B-Instruct"
)

THREADS=8
TASK="iclr_26"
DATA_FILE="ZhuofengLi/ICLR_25_Review_benchmark"
BASE_PORT=8000  # Starting port for VLLM servers

############

cd $PROJECT_DIR

# Loop through each LLM with index
PORT=$BASE_PORT
for LLM in "${LLMS[@]}"; do
    echo "================================"
    echo "Processing LLM: $LLM on port $PORT"
    echo "================================"

    # Set label and directories based on LLM name
    LABEL="${LLM//\//_}"  # Replace / with _ for valid directory names
    LOG_DIR="$TASK/logs/$LABEL"
    OUT_DIR="$TASK/results/$LABEL"

    mkdir -p $LOG_DIR
    mkdir -p $OUT_DIR

    # Define the array of specific indices
    indices=($(seq 0 199))

    # Skip indices if the output file already exists
    new_indices=()
    for i in "${indices[@]}"; do
        if [ ! -f "$OUT_DIR/output_$i.json" ]; then
            new_indices+=($i)
        else
            echo "Output file already exists: $OUT_DIR/output_$i.json"
        fi
    done
    indices=("${new_indices[@]}")
    echo "Final indices: ${indices[@]}"

    # Check if indices array is empty
    if [ ${#indices[@]} -eq 0 ]; then
        echo "All tasks completed for $LLM."
    else
        # Function to run the task for a single index
        run_task() {
            local i=$1
            echo "Running task for index $i with $LLM on port $PORT"
            python solve.py \
            --index $i \
            --task $TASK \
            --data_file $DATA_FILE \
            --llm_engine_name $LLM \
            --output_json_dir $OUT_DIR \
            --output_types base \
            --port $PORT \
            2>&1 | tee $LOG_DIR/$i.log
            echo "Completed task for index $i"
            echo "------------------------"
        }

        # Export the function and variables so they can be used by parallel
        export -f run_task
        export TASK DATA_FILE LOG_DIR OUT_DIR LLM PORT

        # Run the tasks in parallel using GNU Parallel
        echo "Starting parallel execution for $LLM..."
        parallel -j $THREADS run_task ::: "${indices[@]}"
        echo "All tasks completed for $LLM."
    fi

    ############ [2] Calculate Scores ############
    RESPONSE_TYPE="base_response"
    python $TASK/calculate_score.py \
    --data_file $DATA_FILE \
    --result_dir $OUT_DIR \
    --response_type $RESPONSE_TYPE \
    --output_file "final_results_$RESPONSE_TYPE.json" \
    | tee "$OUT_DIR/final_score_$RESPONSE_TYPE.log"

    echo "Completed processing for $LLM"
    echo ""

    # Increment port for next LLM
    PORT=$((PORT + 1))
done

echo "All LLMs processed successfully!"

