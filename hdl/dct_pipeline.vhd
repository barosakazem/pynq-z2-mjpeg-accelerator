--------------------------------------------------------------------------------
-- Project  : Hardware-Accelerated MJPEG on PYNQ-Z2
-- File     : dct_pipeline.vhd
-- Author   : Bahar Ates
-- Company  : 
-- Created  : February 2026
--
-- Description:
--   2D Discrete Cosine Transform (DCT) pipeline core.
--   Operates on 8x8 pixel blocks received via AXI4-Stream.
--   Uses fixed-point arithmetic (Q8.8) to maximize DSP48E1 utilization
--   on the Artix-7 fabric of the Zynq-7020.
--
--   Pipeline stages:
--     Stage 1: Row-wise 1D DCT
--     Stage 2: Transpose buffer (8x8 BRAM)
--     Stage 3: Column-wise 1D DCT
--     Stage 4: Output quantization and AXI4-Stream packetization
--
-- Interface:
--   AXI4-Stream slave  : Raw 8-bit pixel data (8x8 block, row-major)
--   AXI4-Stream master : DCT coefficients (16-bit fixed-point Q8.8)
--
-- Resource targets (xc7z020clg400-1):
--   LUT  : < 2,000
--   FF   : < 3,000
--   DSP  : < 32
--   BRAM : 2 (transpose buffer + coefficient buffer)
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity dct_pipeline is
    generic (
        C_DATA_WIDTH     : integer := 8;    -- Input pixel bit width
        C_COEFF_WIDTH    : integer := 16;   -- Output coefficient bit width (Q8.8)
        C_BLOCK_SIZE     : integer := 8     -- DCT block dimension (8x8)
    );
    port (
        -- Clock and reset
        aclk             : in  std_logic;
        aresetn          : in  std_logic;

        -- AXI4-Stream slave (pixel input)
        s_axis_tdata     : in  std_logic_vector(C_DATA_WIDTH - 1 downto 0);
        s_axis_tvalid    : in  std_logic;
        s_axis_tready    : out std_logic;
        s_axis_tlast     : in  std_logic;

        -- AXI4-Stream master (DCT coefficient output)
        m_axis_tdata     : out std_logic_vector(C_COEFF_WIDTH - 1 downto 0);
        m_axis_tvalid    : out std_logic;
        m_axis_tready    : in  std_logic;
        m_axis_tlast     : out std_logic
    );
end entity dct_pipeline;

architecture rtl of dct_pipeline is

    ----------------------------------------------------------------------------
    -- Type definitions
    ----------------------------------------------------------------------------
    type t_pixel_row   is array (0 to C_BLOCK_SIZE - 1) of signed(C_DATA_WIDTH downto 0);
    type t_coeff_block is array (0 to C_BLOCK_SIZE - 1, 0 to C_BLOCK_SIZE - 1)
                          of signed(C_COEFF_WIDTH - 1 downto 0);

    ----------------------------------------------------------------------------
    -- Internal signals
    ----------------------------------------------------------------------------
    signal row_buffer      : t_pixel_row;
    signal coeff_block     : t_coeff_block;
    signal row_count       : unsigned(2 downto 0) := (others => '0');
    signal col_count       : unsigned(2 downto 0) := (others => '0');
    signal pipeline_valid  : std_logic := '0';

begin

    ----------------------------------------------------------------------------
    -- Stage 1: Input capture and row-wise 1D DCT
    -- TODO: Implement 1D DCT butterfly network using DSP48E1 primitives
    ----------------------------------------------------------------------------

    ----------------------------------------------------------------------------
    -- Stage 2: Transpose buffer
    -- TODO: Implement 8x8 BRAM-based transpose
    ----------------------------------------------------------------------------

    ----------------------------------------------------------------------------
    -- Stage 3: Column-wise 1D DCT
    -- TODO: Reuse row DCT logic on transposed data
    ----------------------------------------------------------------------------

    ----------------------------------------------------------------------------
    -- Stage 4: Output packetization
    -- TODO: Serialize coefficient block to AXI4-Stream master
    ----------------------------------------------------------------------------

    -- Placeholder outputs (to be replaced by pipeline implementation)
    s_axis_tready <= '0';
    m_axis_tdata  <= (others => '0');
    m_axis_tvalid <= '0';
    m_axis_tlast  <= '0';

end architecture rtl;
