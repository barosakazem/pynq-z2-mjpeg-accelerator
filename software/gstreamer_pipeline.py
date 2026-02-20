#!/usr/bin/env python3
"""
gstreamer_pipeline.py
---------------------
Project  : Hardware-Accelerated MJPEG on PYNQ-Z2
Author   : Bahar Ates
Created  : February 2026

Description:
    GStreamer pipeline orchestration for the MJPEG hardware accelerator.
    Manages frame acquisition, DMA transfer to PL, and network streaming
    of the compressed bitstream.

    Pipeline topology:
        [Source] -> [DMA to PL] -> [HW DCT+Huffman] -> [DMA from PL]
                 -> [MJPEG Payloader] -> [RTP] -> [UDP Sink]

    For testing without a live camera, a videotestsrc is used.
"""

import gi
gi.require_version('Gst', '1.0')
from gi.repository import Gst, GLib

import logging
import sys

logging.basicConfig(level=logging.INFO, format='%(asctime)s [%(levelname)s] %(message)s')
log = logging.getLogger(__name__)

Gst.init(None)


class MJPEGPipeline:
    """
    Hardware-accelerated MJPEG streaming pipeline.
    Wraps GStreamer pipeline with adaptive QP control interface.
    """

    def __init__(self, host: str = "127.0.0.1", port: int = 5000,
                 width: int = 640, height: int = 480, framerate: int = 30):
        self.host      = host
        self.port      = port
        self.width     = width
        self.height    = height
        self.framerate = framerate
        self.pipeline  = None
        self.loop      = None

    def build_sw_pipeline(self) -> str:
        """
        Software-only fallback pipeline (ARM Cortex-A9, no PL acceleration).
        Used as baseline for performance comparison.
        """
        return (
            f"videotestsrc pattern=smpte ! "
            f"video/x-raw,width={self.width},height={self.height},"
            f"framerate={self.framerate}/1 ! "
            f"videoconvert ! "
            f"jpegenc quality=85 ! "                 # SW JPEG encoder on ARM
            f"rtpjpegpay ! "
            f"udpsink host={self.host} port={self.port}"
        )

    def build_hw_pipeline(self) -> str:
        """
        Hardware-accelerated pipeline.
        TODO: Replace jpegenc with custom GStreamer plugin wrapping
              the PL DMA interface once the overlay is deployed.
        Placeholder uses SW encoder; HW plugin to be integrated post-bitstream.
        """
        return (
            f"videotestsrc pattern=smpte ! "
            f"video/x-raw,width={self.width},height={self.height},"
            f"framerate={self.framerate}/1 ! "
            f"videoconvert ! "
            # TODO: replace with hwjpegenc (custom PL DMA plugin)
            f"jpegenc quality=85 ! "
            f"rtpjpegpay ! "
            f"udpsink host={self.host} port={self.port}"
        )

    def start(self, hw_accelerated: bool = False):
        pipeline_str = self.build_hw_pipeline() if hw_accelerated else self.build_sw_pipeline()
        mode = "HW-accelerated" if hw_accelerated else "SW-only"

        log.info(f"Starting {mode} pipeline: {self.width}x{self.height} @ {self.framerate}fps")
        log.info(f"Streaming to {self.host}:{self.port}")
        log.debug(f"Pipeline: {pipeline_str}")

        self.pipeline = Gst.parse_launch(pipeline_str)
        bus = self.pipeline.get_bus()
        bus.add_signal_watch()
        bus.connect("message::error", self._on_error)
        bus.connect("message::eos",   self._on_eos)

        self.pipeline.set_state(Gst.State.PLAYING)
        self.loop = GLib.MainLoop()

        try:
            self.loop.run()
        except KeyboardInterrupt:
            log.info("Interrupted by user.")
        finally:
            self.stop()

    def stop(self):
        if self.pipeline:
            self.pipeline.set_state(Gst.State.NULL)
            log.info("Pipeline stopped.")

    def _on_error(self, bus, message):
        err, debug = message.parse_error()
        log.error(f"GStreamer error: {err.message} | Debug: {debug}")
        self.loop.quit()

    def _on_eos(self, bus, message):
        log.info("End of stream.")
        self.loop.quit()


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="MJPEG HW Accelerator GStreamer Pipeline")
    parser.add_argument("--host",      default="127.0.0.1", help="UDP sink host")
    parser.add_argument("--port",      default=5000, type=int, help="UDP sink port")
    parser.add_argument("--width",     default=640,  type=int)
    parser.add_argument("--height",    default=480,  type=int)
    parser.add_argument("--fps",       default=30,   type=int)
    parser.add_argument("--hw",        action="store_true", help="Use HW-accelerated pipeline")
    args = parser.parse_args()

    pipeline = MJPEGPipeline(
        host=args.host, port=args.port,
        width=args.width, height=args.height,
        framerate=args.fps
    )
    pipeline.start(hw_accelerated=args.hw)
