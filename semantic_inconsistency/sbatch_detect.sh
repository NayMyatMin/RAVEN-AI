#!/bin/bash

# SBATCH directives (copied from run_full_pipeline.sh for consistency)
#------------------------------------------------------
#SBATCH --nodes=1
#SBATCH --cpus-per-task=10          # Detection might involve entailment checks
#SBATCH --mem=32GB                  # Allocate sufficient memory
#SBATCH --time=02:00:00             # 2 hours should be enough for detection
#SBATCH --output=%u.detect # Log file location (%A = job ID array, %a = task ID)
#SBATCH --job-name=semantic_inconsistency_detect   # Job name
#SBATCH --partition=researchshort
#SBATCH --account=sunjunresearch
#SBATCH --qos=research-1-qos
#SBATCH --mail-user=myatmin.nay.2022@phdcs.smu.edu.sg
##SBATCH --mail-type=END,FAIL  # Optional: Email notifications
#------------------------------------------------------

# Input arguments
BASE_RESULTS_DIR="$1"
DATASET_NAME="$2"
MODELS_STR="$3" # Comma-separated list of models
DETECTION_OUTPUT_DIR="$4" # Not used, we'll set the correct path based on standard structure

# Set the base detection output directory (without dataset)
# detect_semantic_inconsistency.py will append the dataset name automatically
DETECTION_OUTPUT_DIR="semantic_inconsistency_detection"

echo "Starting Semantic Inconsistency Detection Job"
echo "=========================================="
echo "Base Results Directory: $BASE_RESULTS_DIR"
echo "Dataset Name: $DATASET_NAME"
echo "Models: $MODELS_STR"
echo "Detection Output Directory: $DETECTION_OUTPUT_DIR/$DATASET_NAME"
echo "=========================================="

# Purge the environment, load the modules we require.
module purge
module load Python/3.10.16-GCCcore-13.3.0
module load CUDA/12.6.0 # CUDA might be needed if using GPU-based models

# Activate the environment
source ~/myenv/bin/activate

# Set PYTHONPATH to include the project root directory
# Ensure this path points to the parent directory of 'semantic_inconsistency'
export PYTHONPATH="/common/home/users/m/myatmin.nay.2022/semantic_inconsistency_detection"
echo "PYTHONPATH set to: $PYTHONPATH"

# Ensure the base output directory exists
mkdir -p "$DETECTION_OUTPUT_DIR"

# Convert comma-separated models to array
IFS=',' read -ra MODEL_ARRAY <<< "$MODELS_STR"

# Run the detection script
echo "Running detect_semantic_inconsistency.py..."

# Build the command with proper model arguments
CMD="python detect_semantic_inconsistency.py --dataset \"$DATASET_NAME\""

# Add each model as a separate argument
CMD+=" --models"
for model in "${MODEL_ARRAY[@]}"; do
    # Remove any leading/trailing whitespace
    model=$(echo "$model" | xargs)
    CMD+=" \"$model\""
done

# Add the base output directory (without dataset - script will add it)
CMD+=" --output_dir \"$DETECTION_OUTPUT_DIR\""

# Execute the command
echo "Executing: $CMD"
eval $CMD

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "Semantic inconsistency detection completed successfully."
else
    echo "Semantic inconsistency detection failed with exit code $EXIT_CODE."
fi

echo "=========================================="
echo "Detection Job Finished"
echo "=========================================="

exit $EXIT_CODE 

