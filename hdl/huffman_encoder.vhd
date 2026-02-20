--------------------------------------------------------------------------------
-- Project  : Hardware-Accelerated MJPEG on PYNQ-Z2
-- File     : huffman_encoder.vhd
-- Author   : Bahar Ates
-- Company  : 
-- Created  : February 2026
--
-- Description:
--   Huffman entropy encoder for JPEG/MJPEG bitstream generation.
--   Accepts quantized DCT coefficients from the DCT pipeline and
--   produces a variable-length coded (VLC) bitstream compliant with
--   the JPEG standard (ISO/IEC 10918-1).
--
--   Implements separate Huffman tables for:
--     - DC coefficients (differential coding)
--     - AC coefficients (run-length + Huffman coding)
--
--   Tables are loaded from BRAM and can be updated at runtime via
--   AXI4-Lite register interface for adaptive quality control.
--
-- Interface:
--   AXI4-Stream slave  : Quantized DCT coefficients (16-bit, Q8.8)
--   AXI4-Stream master : Variable-length coded bitstream (8-bit aligned)
--   AXI4-Lite slave    : Huffman table configuration registers
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity huffman_encoder is
    generic (
        C_COEFF_WIDTH    : integer := 16;
        C_OUTPUT_WIDTH   : integer := 8
    );
    port (
        aclk             : in  std_logic;
        aresetn          : in  std_logic;

        -- AXI4-Stream slave (DCT coefficients)
        s_axis_tdata     : in  std_logic_vector(C_COEFF_WIDTH - 1 downto 0);
        s_axis_tvalid    : in  std_logic;
        s_axis_tready    : out std_logic;
        s_axis_tlast     : in  std_logic;

        -- AXI4-Stream master (compressed bitstream)
        m_axis_tdata     : out std_logic_vector(C_OUTPUT_WIDTH - 1 downto 0);
        m_axis_tvalid    : out std_logic;
        m_axis_tready    : in  std_logic;
        m_axis_tlast     : out std_logic;

        -- AXI4-Lite (table configuration) -- TODO
        s_axi_awaddr     : in  std_logic_vector(7 downto 0);
        s_axi_awvalid    : in  std_logic;
        s_axi_awready    : out std_logic;
        s_axi_wdata      : in  std_logic_vector(31 downto 0);
        s_axi_wvalid     : in  std_logic;
        s_axi_wready     : out std_logic;
        s_axi_bresp      : out std_logic_vector(1 downto 0);
        s_axi_bvalid     : out std_logic;
        s_axi_bready     : in  std_logic
    );
end entity huffman_encoder;

architecture rtl of huffman_encoder is
begin

    -- TODO: Implement DC coefficient differential coder
    -- TODO: Implement AC run-length encoder (RLE)
    -- TODO: Implement VLC lookup table (BRAM-based)
    -- TODO: Implement bit-packing shift register
    -- TODO: Implement AXI4-Lite table update interface

    -- Placeholder outputs
    s_axis_tready  <= '0';
    m_axis_tdata   <= (others => '0');
    m_axis_tvalid  <= '0';
    m_axis_tlast   <= '0';
    s_axi_awready  <= '0';
    s_axi_wready   <= '0';
    s_axi_bresp    <= "00";
    s_axi_bvalid   <= '0';

end architecture rtl;
