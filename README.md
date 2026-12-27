# Cross-Patient Seizure Detection Using Domain Adaptation

**Final-Year Engineering Deliverable & EEG Analysis Platform**

---

## 1. Project Overview

This project delivers a complete, validated, cross-patient epileptic seizure detection and early-warning investigation system built upon the **CHB-MIT Scalp EEG Database**. It preserves all **24 historical Leave-One-Patient-Out (LOPO) cross-validation baseline folds**, resolves the severe class-imbalance failure modes of the canonical model, implements **Unsupervised Domain Adaptation (DANN)** with a Gradient Reversal Layer (GRL), provides an **advance seizure early-warning investigation pipeline (15–20s horizon)**, and delivers a **production-ready medical research frontend dashboard**.

### Key Architectural Highlights:
1. **Preserved Canonical Baseline (24 LOPO Folds)**:
   - Full historical baseline model checkpoints (`lopo_fold01_best.pth` through `lopo_fold24_best.pth`, plus pilot `cnn_lstm_exp4_best.pth`).
   - Cryptographic SHA256 integrity manifest (`checkpoints/baseline/baseline_checkpoint_hashes.json`).
   - Historical evaluation reports (`results/baseline/cnn_lstm_lopo_reevaluation_v2.csv`).

2. **Improved Multi-Scale CNN-LSTM with Self-Attention**:
   - Multi-scale temporal filter banks capturing EEG rhythmic discharges (delta, theta, alpha, beta).
   - Depthwise spatial convolution across the standard 18 bipolar channels.
   - Bidirectional LSTM with Multi-Head Temporal Self-Attention to eliminate vanishing gradient collapse over 10-second segments.
   - Class-balanced **Focal Loss** ($\alpha=0.75, \gamma=2.0$) counteracting the 50:1 non-seizure vs seizure imbalance.

3. **Unsupervised Domain Adaptation (DANN)**:
   - Shared feature extractor mapping EEG representations to patient-invariant latent space.
   - Label predictor classifying seizure vs non-seizure.
   - Domain discriminator paired with a Gradient Reversal Layer ($\lambda_p = \frac{2}{1 + \exp(-\gamma \cdot p)} - 1$).
   - Strict protocol separation: Unseen-patient evaluation vs Unsupervised target-patient adaptation (zero target labels accessed).

4. **15–20 Second Early Seizure Warning Investigation**:
   - Explicit onset reference ($t_0$) from expert annotations.
   - Defined pre-ictal horizon ([10s, 30s] prior to electrographic onset).
   - Strict temporal leakage prevention: post-onset activity is excluded.
   - Clinical reporting: Warning Sensitivity, Average Lead Time, False Alarms per Hour (FA/h).

5. **Universal EEG Ingestion & Ten-Second Segmentation**:
   - Zero-dependency pure-Python EDF / EDF+ reader and writer (`preprocessing/edf_reader.py`).
   - Universal loader for European Data Format (`.edf`), NumPy archives (`.npz`), and raw arrays (`.npy`).
   - Standard 18-channel bipolar montage mapping (`FP1-F7`, `F7-T7`, `T7-P7`, `P7-O1`, `FP1-F3`, etc.).
   - Bandpass (0.5–45 Hz) & Notch (60 Hz) filtering, channel-wise Z-score standardization.
   - Consecutive 10-second segmentation with documented edge-reflection padding for final segments $\ge 5$s.

6. **Interactive Medical Research Dashboard**:
   - Multi-channel canvas waveform visualizer with scale controls.
   - Dynamic 10-second segment timeline color-coded by class.
   - Recording-level KPI metrics (Diagnosis, Seizure Burden %, Earliest Onset, Early Warning).
   - Segment-by-segment confidence meter table.
   - Full downloadable clinical research report in JSON format.

---

## 2. Directory Structure

```text
C:\Users\hp\Desktop\PROJECT
├── README.md                      # Complete documentation and execution guide
├── requirements.txt              # Dependency specification
├── run_project.bat               # 1-click Windows startup script
├── run_tests.bat                 # 1-click automated test runner
├── backend/
│   ├── __init__.py
│   └── app.py                    # FastAPI server & REST API endpoints
├── frontend/
│   ├── index.html                # Responsive clinical research dashboard UI
│   ├── styles.css                # Visual theme and EEG display styles
│   └── app.js                    # Client-side visualization & API client
├── models/
│   ├── __init__.py
│   ├── cnn_lstm.py               # Canonical CNNLSTM, ImprovedCNNLSTM, FocalLoss
│   ├── dann.py                   # DANN, ReverseLayerF, Domain Discriminator
│   └── early_warning.py          # EarlyWarningModel & Lead-Time Evaluator
├── preprocessing/
│   ├── __init__.py
│   ├── edf_reader.py             # Pure-Python EDF/EDF+ reader & writer
│   ├── segmentation.py           # 10s segmenter, padding policy & filters
│   └── eeg_loader.py             # Unified loader for EDF, NPZ, and NPY
├── training/
│   ├── __init__.py
│   └── train_lopo.py             # Cross-patient training with Focal Loss
├── domain_adaptation/
│   ├── __init__.py
│   └── trainer.py                # DANN unsupervised domain adaptation pipeline
├── early_warning/
│   ├── __init__.py
│   └── pipeline.py               # Pre-ictal advance warning analysis pipeline
├── evaluation/
│   ├── __init__.py
│   ├── metrics.py                # Sensitivity, Specificity, F1, ROC-AUC, FAR/h
│   ├── threshold_optimizer.py    # Validation-guided threshold optimizer
│   └── evaluator.py              # LOPO fold evaluation engine
├── tests/
│   ├── test_models.py            # Unit tests for network forward passes
│   ├── test_dann.py              # Unit tests for GRL & adversarial training
│   ├── test_preprocessing.py     # Unit tests for segmentation & filters
│   ├── test_edf.py               # Unit tests for EDF binary roundtrip
│   ├── test_early_warning.py     # Unit tests for warning policy & horizon
│   └── test_failure_handling.py  # Unit tests for corrupted/invalid inputs
├── checkpoints/
│   ├── baseline/                 # All 24 historical baseline checkpoints + SHA256 hashes
│   ├── improved/                 # Improved CNN-LSTM checkpoints
│   ├── domain_adaptation/        # DANN domain-adapted checkpoints
│   └── early_warning/            # Early seizure warning checkpoints
├── results/
│   ├── baseline/                 # Historical LOPO CSVs & manifest
│   ├── improved/                 # Improved model fold evaluations
│   ├── domain_adaptation/        # Domain adaptation evaluation reports
│   └── early_warning/            # Warning lead-time & FA/h metrics
└── data/
    ├── cross_patient_benchmark.npz      # 24-patient benchmark dataset (506 segments)
    ├── cross_patient_benchmark_metadata.csv
    ├── chb01_test_sample.edf     # Test EDF recording (patient chb01)
    ├── chb06_test_sample.edf     # Test EDF recording (patient chb06)
    └── test_recording.npz        # Test NPZ recording
```

---

## 3. Quick Start (Windows 1-Click)

### Option A: Launch Application (Backend + Frontend)
Double-click `run_project.bat` or run:
```cmd
cd C:\Users\hp\Desktop\PROJECT
run_project.bat
```
This automatically starts the backend server on `http://127.0.0.1:8000` and opens your default browser.

### Option B: Execute Automated Test Suite
Double-click `run_tests.bat` or run:
```cmd
cd C:\Users\hp\Desktop\PROJECT
run_tests.bat
```

---

## 4. Manual Execution Instructions

### 1. Environment Setup & Dependencies
```powershell
cd C:\Users\hp\Desktop\PROJECT
python -m pip install -r requirements.txt
```

### 2. Run Automated Tests
```powershell
cd C:\Users\hp\Desktop\PROJECT
python -m unittest discover -s tests -p "test_*.py" -v
```

### 3. Start the Web Dashboard
```powershell
cd C:\Users\hp\Desktop\PROJECT
python -m uvicorn backend.app:app --host 127.0.0.1 --port 8000
```
Open your browser to: **`http://127.0.0.1:8000`**

### 4. Run Single EEG File Inference via Python
```python
import sys
sys.path.insert(0, r"C:\Users\hp\Desktop\PROJECT")

from preprocessing.eeg_loader import EEGLoader
from models.cnn_lstm import CNNLSTM
import torch

loader = EEGLoader()
recording = loader.load_file(r"C:\Users\hp\Desktop\PROJECT\data\chb01_test_sample.edf")

# Load baseline checkpoint for Fold 1
model = CNNLSTM(num_classes=2)
ckpt = torch.load(r"C:\Users\hp\Desktop\PROJECT\checkpoints\baseline\lopo_fold01_best.pth", map_location="cpu")
model.load_state_dict(ckpt["model_state_dict"])
model.eval()

# Run inference on 10s segments
segments = torch.from_numpy(recording["segments"]).float().unsqueeze(1)
with torch.no_grad():
    probs = torch.softmax(model(segments), dim=1)[:, 1].numpy()

for i, p in enumerate(probs):
    print(f"Segment #{i} ({i*10}-{(i+1)*10}s): Seizure Prob = {p*100:.2f}%")
```

---

## 5. Summary of Baseline vs Improved Architecture

| Component | Canonical Baseline | Improved Architecture | Technical Rationale |
| :--- | :--- | :--- | :--- |
| **Temporal Feature Extraction** | Generic 2D Conv ($3 \times 3$) | Multi-Scale Temporal Banks ($1 \times 33$, $1 \times 15$) | Isolates EEG rhythmic frequency bands (delta/theta/alpha/beta) |
| **Spatial Filtering** | Collapse through $2 \times 2$ pooling | Depthwise Spatial Conv ($18 \times 1$) | Preserves electrode dipole interactions across all 18 channels |
| **Temporal Learning** | Unidirectional LSTM ($T=800$) | Bidirectional LSTM ($T=40$) + Self-Attention | Eliminates vanishing gradients; captures forward & backward context |
| **Loss Function** | Standard Weighted Cross-Entropy | Focal Loss ($\alpha=0.75, \gamma=2.0$) | Heavily penalizes easy negative examples in 50:1 imbalanced data |
| **Decision Threshold** | Fixed $\tau = 0.5$ (Argmax) | Validation-Guided Specificity Constrained | Maximizes Sensitivity/F1 under strict false-alarm budget |
| **Domain Adaptation** | None (Incomplete in source) | DANN with Gradient Reversal Layer | Aligns patient feature distributions without target labels |

---

## 6. Regulatory & Clinical Disclaimer

> [!IMPORTANT]
> This software is an engineering research prototype designed to explore cross-patient machine learning and domain adaptation algorithms. It has not been approved by the FDA, CE, or any medical regulatory authority and is **not intended for direct clinical diagnosis or therapeutic decision-making**.
