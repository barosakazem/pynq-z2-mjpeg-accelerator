# Hardware-Accelerated Adaptive Video Compression on PYNQ-Z2

![Platform](https://img.shields.io/badge/Platform-PYNQ--Z2-blue)
![SoC](https://img.shields.io/badge/SoC-Xilinx%20Zynq--7020-red)
![Language](https://img.shields.io/badge/HDL-VHDL-orange)
![OS](https://img.shields.io/badge/OS-PetaLinux-green)
![Status](https://img.shields.io/badge/Status-In%20Progress-yellow)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

> A DCT-Based MJPEG Pipeline with ARM/FPGA Co-Design

---

## Overview

This project implements a hardware-accelerated Motion JPEG (MJPEG) video compression pipeline on the PYNQ-Z2 development board, leveraging the Xilinx Zynq-7020 SoC's tightly coupled ARM Cortex-A9 Processing System (PS) and Artix-7 Programmable Logic (PL) fabric.

The core objective is to demonstrate measurable throughput and latency improvements over a pure software implementation by offloading the computationally intensive 2D Discrete Cosine Transform (DCT) and Huffman entropy coding stages to dedicated FPGA hardware, while retaining higher-level pipeline orchestration and adaptive quality control on the ARM side under PetaLinux.

This repository accompanies the technical whitepaper of the same title.

---

## System Architecture

```
+---------------------+          AXI4-Stream           +----------------------+
|   ARM Cortex-A9     |  ===========================   |   Artix-7 PL Fabric  |
|   (PetaLinux)       |                                |                      |
|                     |  <--- Compressed Bitstream --- |  Huffman Encoder     |
|  GStreamer Pipeline |                                |  DCT Pipeline        |
|  Adaptive QP Ctrl   |  --- Raw Frame Data -------->  |  AXI Stream IF       |
|  DMA Driver         |                                |                      |
+---------------------+          AXI4-Lite             +----------------------+
         |               (Control/Status Registers)
         |
    PetaLinux
    Network Stack
         |
    [Output Stream]
```

**Key design decisions:**
- MJPEG (intra-frame only) selected over H.264/H.265 to eliminate inter-frame dependencies, enabling a fully stateless, continuously flowing PL pipeline
- Fixed-point arithmetic (Q8.8 format) used throughout the DCT pipeline to maximize DSP slice utilization
- AXI4-Stream for high-bandwidth pixel data transport; AXI4-Lite for control register access
- GStreamer on PetaLinux manages frame packetization and adaptive quality parameter (QP) updates

---

## Repository Structure

```
pynq-z2-mjpeg-accelerator/
├── README.md
├── whitepaper/
│   └── whitepaper_pynq_z2.pdf       
├── notebooks/
│   └── mjpeg_dct_accelerator.ipynb   # PYNQ Jupyter notebook
├── hdl/
│   ├── dct_pipeline.vhd              # 2D DCT pipeline core
│   ├── huffman_encoder.vhd           # Huffman entropy coder
│   └── axi_stream_interface.vhd      # AXI4-Stream wrapper
├── constraints/
│   └── pynq_z2.xdc                   # Pin assignment constraints
├── software/
│   ├── gstreamer_pipeline.py         # GStreamer pipeline orchestration
│   └── adaptive_qp_controller.py     # Adaptive quality parameter control
└── docs/
    └── block_diagram.png             # System architecture diagram
```

---

## Hardware and Software Requirements

| Component | Specification |
|-----------|--------------|
| Development Board | PYNQ-Z2 (Xilinx Zynq-7020) |
| PL Fabric | Artix-7, 85K logic cells, 220 DSP slices, 4.9 Mb BRAM |
| PS | Dual-core ARM Cortex-A9, up to 667 MHz |
| OS | PetaLinux 2022.x |
| PYNQ Image | PYNQ v3.x |
| HDL Toolchain | Vivado 2022.x |
| HLS (optional) | Vitis HLS 2022.x |
| Python | 3.10+ |
| GStreamer | 1.20+ |

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/pynq-z2-mjpeg-accelerator.git
cd pynq-z2-mjpeg-accelerator
```

### 2. Set up PYNQ environment

Flash the PYNQ-Z2 with the official PYNQ v3.x image. Connect via Jupyter at `http://<board-ip>:9090` and upload `notebooks/mjpeg_dct_accelerator.ipynb`.

### 3. Build the HDL design

Open Vivado, create a new project targeting the xc7z020clg400-1 device, and import the HDL sources from the `hdl/` directory. Apply the constraints from `constraints/pynq_z2.xdc`.

### 4. Build PetaLinux

```bash
petalinux-create -t project --name mjpeg_accelerator
petalinux-config --get-hw-description <path-to-xsa>
petalinux-build
petalinux-package --boot --fsbl --fpga --u-boot
```

---

## Performance Targets

| Metric | SW Only (ARM) | HW Accelerated (PS+PL) |
|--------|--------------|------------------------|
| Throughput | TBD | TBD |
| Latency per frame | TBD | TBD |
| Resource utilization | N/A | TBD |
| PSNR (quality) | TBD | TBD |

> Results will be updated upon benchmark completion.

---

## Whitepaper

The accompanying technical whitepaper provides a detailed treatment of the system architecture, fixed-point arithmetic analysis, resource utilization breakdown, and a comparative performance evaluation. See the `whitepaper/` directory.

---

## Author

**Bahar Ates**
FPGA Engineer
Specializing in aerospace-grade digital design, VHDL, and hardware/software co-design.

---

## License

This project is licensed under the MIT License. See `LICENSE` for details.
