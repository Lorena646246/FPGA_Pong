----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:31:56
-- Design Name: 
-- Module Name: PantallaTraductor - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Envia la informacio de dibujado y bits a la pantalla
-- Dependencies: 
-- Va por VGA
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PantallaTraductor is
    port (
        clk25: in std_logic; 
        reset: in std_logic;
        x: out unsigned(9 downto 0); --Bits x 640+16+96+48
        y: out unsigned(9 downto 0); --Bits y 480+10+2+33
        margen: out std_logic; --Señal si esta en el margen de 640x480
        margentick: out std_logic; --Pulso de final de margen
        sincrohorizontal: out std_logic; 
        sincrovertical: out std_logic
    );
end PantallaTraductor;

architecture Behavioral of PantallaTraductor is

    signal cnt_h : unsigned(9 downto 0) := (others => '0'); --Contadores internos de posicion
    signal cnt_v : unsigned(9 downto 0) := (others => '0');

begin

    process(clk25)
    begin
        if rising_edge(clk25) then

          margentick <= '0';
          
           if reset = '1' then
              cnt_h <= (others => '0');
              cnt_v <= (others => '0');
           else
                if cnt_h = 799 then
                   cnt_h <= (others => '0');

                    if cnt_v = 524 then
                    cnt_v <= (others => '0');
                    else
                    cnt_v <= cnt_v + 1;
                    end if;
            
                if cnt_v = 479 then
                margentick <= '1';
                end if;
            
                else
                cnt_h <= cnt_h + 1;
                end if;
            end if;
        end if;
    end process;

    
    sincrohorizontal <= '0' when cnt_h >= 656 and cnt_h < 752  else '1'; --Activar las sincronizaciones si se han alcanzado los bits correspondientes
    sincrovertical <= '0' when cnt_v >= 490 and cnt_v < 492 else '1';
            
    x <= cnt_h;  --Ir colocando la posicion del bit por el que voy
    y <= cnt_v;

    margen <= '1' when cnt_h < 640 and cnt_v < 480 else '0'; --Si estoy dentro

end Behavioral;