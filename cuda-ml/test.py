import sys

import torch
print("PyTorch version:", torch.__version__, file=sys.stderr)

# This is the CUDA version PyTorch was *built* with:
print("CUDA version (built with):", torch.version.cuda, file=sys.stderr)

# This checks if CUDA is available on this machine:
print("CUDA available:", torch.cuda.is_available(), file=sys.stderr)

# If available, you can also print the current device:
if torch.cuda.is_available():
    print("Current CUDA device:", torch.cuda.current_device(), file=sys.stderr)
    print("Device name:", torch.cuda.get_device_name(torch.cuda.current_device()), file=sys.stderr)

print("PyTorch OK", file=sys.stderr)
import torchvision
print("PyTorch torchvision OK", file=sys.stderr)
import cv2
print("OpenCV OK", file=sys.stderr)
import albumentations
import albucore
print("Albumentations OK", file=sys.stderr)
