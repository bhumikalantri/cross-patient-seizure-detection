import os
import torch
import hashlib

ckpt_dir = r'C:\Users\hp\Desktop\PROJECT\checkpoints\baseline'
files = sorted([f for f in os.listdir(ckpt_dir) if f.endswith('.pth')])
print(f"Total .pth files found in {ckpt_dir}: {len(files)}")

results = []
for fname in files:
    fpath = os.path.join(ckpt_dir, fname)
    size = os.path.getsize(fpath)
    h = hashlib.sha256()
    with open(fpath, 'rb') as f:
        while chunk := f.read(65536):
            h.update(chunk)
    sha = h.hexdigest()
    
    try:
        ckpt = torch.load(fpath, map_location='cpu')
        state = ckpt.get('model_state_dict', ckpt)
        params = sum(p.numel() for p in state.values() if hasattr(p, 'numel'))
        fold = ckpt.get('fold', 'exp4' if 'exp4' in fname else None)
        epoch = ckpt.get('epoch', None)
        val_loss = ckpt.get('val_loss', None)
        heldout = ckpt.get('heldout_patient', None)
        results.append((fname, size, sha[:16], fold, epoch, heldout, params, 'LOAD_OK'))
    except Exception as e:
        results.append((fname, size, sha[:16], None, None, None, 0, f'ERROR: {e}'))

print(f"Successfully loaded in PyTorch: {sum(1 for r in results if r[-1]=='LOAD_OK')}/{len(files)}")
print(f"{'Filename':25s} | {'Bytes':7s} | {'SHA256 (16-char)':18s} | {'Fold':5s} | {'Epoch':5s} | {'Heldout':8s} | {'Params':7s} | {'Status'}")
print("-" * 105)
for r in results:
    print(f"{r[0]:25s} | {r[1]:7d} | {r[2]:18s} | {str(r[3]):5s} | {str(r[4]):5s} | {str(r[5]):8s} | {r[6]:7d} | {r[7]}")
