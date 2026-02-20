#!/usr/bin/env python3
"""
adaptive_qp_controller.py
--------------------------
Project  : Hardware-Accelerated MJPEG on PYNQ-Z2
Author   : Bahar Ates
Created  : February 2026

Description:
    Adaptive Quality Parameter (QP) controller for the MJPEG pipeline.
    Monitors output bitrate and adjusts the JPEG quantization scale factor
    dynamically to meet a target bitrate constraint.

    Control interface:
        - Reads current output bitrate from DMA statistics
        - Writes quantization scale register via AXI4-Lite (PYNQ mmio)

    Algorithm:
        Simple proportional controller (P-controller) as baseline.
        Future work: PID or model-predictive control for tighter regulation.

    Register map (AXI4-Lite, base address defined in Vivado block design):
        0x00 : QP scale factor (8-bit, range 1-255, default 128)
        0x04 : Current frame bitrate (read-only, updated by PL)
        0x08 : Target bitrate (write, in kbps)
"""

import time
import logging

log = logging.getLogger(__name__)

# PYNQ mmio import (available on PYNQ image)
try:
    from pynq import MMIO
    PYNQ_AVAILABLE = True
except ImportError:
    PYNQ_AVAILABLE = False
    log.warning("PYNQ not available. Running in simulation mode.")


# AXI4-Lite register offsets
REG_QP_SCALE       = 0x00
REG_FRAME_BITRATE  = 0x04
REG_TARGET_BITRATE = 0x08

# Default parameters
DEFAULT_BASE_ADDR   = 0x43C00000   # To be confirmed from Vivado address editor
DEFAULT_ADDR_RANGE  = 0x10000
DEFAULT_TARGET_KBPS = 2000
DEFAULT_QP_INIT     = 128
QP_MIN              = 1
QP_MAX              = 255


class AdaptiveQPController:
    """
    Proportional adaptive quality controller.
    Adjusts JPEG quantization scale to regulate output bitrate.
    """

    def __init__(self, base_addr: int = DEFAULT_BASE_ADDR,
                 target_kbps: int = DEFAULT_TARGET_KBPS,
                 kp: float = 0.1):
        self.target_kbps = target_kbps
        self.kp          = kp
        self.qp          = DEFAULT_QP_INIT
        self.mmio        = None

        if PYNQ_AVAILABLE:
            self.mmio = MMIO(base_addr, DEFAULT_ADDR_RANGE)
            self._write_register(REG_TARGET_BITRATE, target_kbps)
            self._write_register(REG_QP_SCALE, self.qp)
            log.info(f"QP controller initialized. Target: {target_kbps} kbps, "
                     f"Base addr: 0x{base_addr:08X}")
        else:
            log.info(f"Simulation mode. Target: {target_kbps} kbps")

    def _read_register(self, offset: int) -> int:
        if self.mmio:
            return self.mmio.read(offset)
        return 0

    def _write_register(self, offset: int, value: int):
        if self.mmio:
            self.mmio.write(offset, value)

    def update(self) -> dict:
        """
        Run one control iteration.
        Returns a dict with current state for logging.
        """
        current_kbps = self._read_register(REG_FRAME_BITRATE)
        error        = self.target_kbps - current_kbps

        # P-controller: increase QP (lower quality) if bitrate too high
        delta_qp     = int(-self.kp * error)
        self.qp      = max(QP_MIN, min(QP_MAX, self.qp + delta_qp))

        self._write_register(REG_QP_SCALE, self.qp)

        state = {
            "current_kbps": current_kbps,
            "target_kbps":  self.target_kbps,
            "error_kbps":   error,
            "qp_scale":     self.qp
        }
        log.debug(f"QP update: {state}")
        return state

    def run(self, interval_sec: float = 0.5):
        """
        Continuous control loop. Runs until interrupted.
        """
        log.info(f"Starting QP control loop (interval={interval_sec}s)")
        try:
            while True:
                state = self.update()
                print(f"  Bitrate: {state['current_kbps']:5d} kbps | "
                      f"Target: {state['target_kbps']:5d} kbps | "
                      f"QP: {state['qp_scale']:3d}")
                time.sleep(interval_sec)
        except KeyboardInterrupt:
            log.info("QP controller stopped.")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Adaptive QP Controller for MJPEG Accelerator")
    parser.add_argument("--target",   default=DEFAULT_TARGET_KBPS, type=int, help="Target bitrate (kbps)")
    parser.add_argument("--kp",       default=0.1,  type=float, help="Proportional gain")
    parser.add_argument("--interval", default=0.5,  type=float, help="Control loop interval (s)")
    parser.add_argument("--addr",     default=DEFAULT_BASE_ADDR, type=lambda x: int(x, 0),
                        help="AXI4-Lite base address (hex)")
    args = parser.parse_args()

    ctrl = AdaptiveQPController(base_addr=args.addr, target_kbps=args.target, kp=args.kp)
    ctrl.run(interval_sec=args.interval)
