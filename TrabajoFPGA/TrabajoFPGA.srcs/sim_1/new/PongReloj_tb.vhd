----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.12.2026 19:02:47
-- Design Name: 
-- Module Name: PongReloj_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity PongReloj_tb is
end PongReloj_tb;

architecture Behavioral of PongReloj_tb is

    component PongReloj
        PORT (
            clk : in std_logic;
            resetcpu : in std_logic;
            clk25 : out std_logic
        );
    end component;

    signal clk : std_logic := '0';
    signal resetcpu : std_logic := '1';
    signal clk25 : std_logic;

    constant clk_period : time := 10 ns;

begin

    instanciareloj: PongReloj PORT MAP (
        clk => clk,
        resetcpu => resetcpu,
        clk25 => clk25
    );

    clk_process : process --Para simular el clk del FPGA
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

 
    process
    begin

        --Activamos reset
        resetcpu <= '0';
        wait for 3*clk_period;

        --Desactivamos  reset
        resetcpu <= '1';
        wait for 12*clk_period;

        --Volvemos a activar reset
        resetcpu <= '0';
        wait for 3*clk_period;

        --Desactivamos  reset
        resetcpu <= '1';
        wait for 12*clk_period;
        
 assert false report "Fin de la simulacion" severity failure; --Damos por terminada la simulacion

 end process;

end Behavioral;