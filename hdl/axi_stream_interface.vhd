--------------------------------------------------------------------------------
-- Project  : Hardware-Accelerated MJPEG on PYNQ-Z2
-- File     : axi_stream_interface.vhd
-- Author   : Bahar Ates
-- Company  : 
-- Created  : February 2026
--
-- Description:
--   Top-level AXI4-Stream wrapper connecting the DCT pipeline and
--   Huffman encoder to the Zynq PS via AXI DMA.
--   Instantiates and connects:
--     - dct_pipeline
--     - huffman_encoder
--   Provides a single AXI4-Stream slave input and AXI4-Stream master
--   output for integration with the Vivado block design.
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity axi_stream_interface is
    port (
        aclk             : in  std_logic;
        aresetn          : in  std_logic;

        -- From PS DMA (raw pixel data)
        s_axis_tdata     : in  std_logic_vector(7 downto 0);
        s_axis_tvalid    : in  std_logic;
        s_axis_tready    : out std_logic;
        s_axis_tlast     : in  std_logic;

        -- To PS DMA (compressed bitstream)
        m_axis_tdata     : out std_logic_vector(7 downto 0);
        m_axis_tvalid    : out std_logic;
        m_axis_tready    : in  std_logic;
        m_axis_tlast     : out std_logic
    );
end entity axi_stream_interface;

architecture structural of axi_stream_interface is

    -- Internal signals between DCT pipeline and Huffman encoder
    signal dct_to_huff_tdata  : std_logic_vector(15 downto 0);
    signal dct_to_huff_tvalid : std_logic;
    signal dct_to_huff_tready : std_logic;
    signal dct_to_huff_tlast  : std_logic;

    component dct_pipeline is
        generic (C_DATA_WIDTH : integer := 8; C_COEFF_WIDTH : integer := 16; C_BLOCK_SIZE : integer := 8);
        port (
            aclk : in std_logic; aresetn : in std_logic;
            s_axis_tdata : in std_logic_vector(7 downto 0);
            s_axis_tvalid : in std_logic; s_axis_tready : out std_logic; s_axis_tlast : in std_logic;
            m_axis_tdata : out std_logic_vector(15 downto 0);
            m_axis_tvalid : out std_logic; m_axis_tready : in std_logic; m_axis_tlast : out std_logic
        );
    end component;

    component huffman_encoder is
        generic (C_COEFF_WIDTH : integer := 16; C_OUTPUT_WIDTH : integer := 8);
        port (
            aclk : in std_logic; aresetn : in std_logic;
            s_axis_tdata : in std_logic_vector(15 downto 0);
            s_axis_tvalid : in std_logic; s_axis_tready : out std_logic; s_axis_tlast : in std_logic;
            m_axis_tdata : out std_logic_vector(7 downto 0);
            m_axis_tvalid : out std_logic; m_axis_tready : in std_logic; m_axis_tlast : out std_logic;
            s_axi_awaddr : in std_logic_vector(7 downto 0); s_axi_awvalid : in std_logic; s_axi_awready : out std_logic;
            s_axi_wdata : in std_logic_vector(31 downto 0); s_axi_wvalid : in std_logic; s_axi_wready : out std_logic;
            s_axi_bresp : out std_logic_vector(1 downto 0); s_axi_bvalid : out std_logic; s_axi_bready : in std_logic
        );
    end component;

begin

    u_dct : dct_pipeline
        generic map (C_DATA_WIDTH => 8, C_COEFF_WIDTH => 16, C_BLOCK_SIZE => 8)
        port map (
            aclk => aclk, aresetn => aresetn,
            s_axis_tdata => s_axis_tdata, s_axis_tvalid => s_axis_tvalid,
            s_axis_tready => s_axis_tready, s_axis_tlast => s_axis_tlast,
            m_axis_tdata => dct_to_huff_tdata, m_axis_tvalid => dct_to_huff_tvalid,
            m_axis_tready => dct_to_huff_tready, m_axis_tlast => dct_to_huff_tlast
        );

    u_huff : huffman_encoder
        generic map (C_COEFF_WIDTH => 16, C_OUTPUT_WIDTH => 8)
        port map (
            aclk => aclk, aresetn => aresetn,
            s_axis_tdata => dct_to_huff_tdata, s_axis_tvalid => dct_to_huff_tvalid,
            s_axis_tready => dct_to_huff_tready, s_axis_tlast => dct_to_huff_tlast,
            m_axis_tdata => m_axis_tdata, m_axis_tvalid => m_axis_tvalid,
            m_axis_tready => m_axis_tready, m_axis_tlast => m_axis_tlast,
            s_axi_awaddr => (others => '0'), s_axi_awvalid => '0', s_axi_awready => open,
            s_axi_wdata => (others => '0'), s_axi_wvalid => '0', s_axi_wready => open,
            s_axi_bresp => open, s_axi_bvalid => open, s_axi_bready => '1'
        );

end architecture structural;
