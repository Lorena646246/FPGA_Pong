----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 18:46:08
-- Design Name: 
-- Module Name: PongTop - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Unidad top que engloba a todas las demas
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PongTop is
    port (
   CLK100MHZ: in std_logic;
   CPU_RESETN: in std_logic;
   PS2_CLK: in std_logic;
   PS2_DATA: in std_logic;
   VGA_HS: out std_logic;
   VGA_VS: out std_logic;
   VGA_R: out std_logic_vector(3 downto 0);
   VGA_G: out std_logic_vector(3 downto 0);
   VGA_B: out std_logic_vector(3 downto 0)
    );
end PongTop;

architecture Behavioral of PongTop is

    signal clk25: std_logic; --Reloj y reset 
    signal reset: std_logic;
    signal reiniciar: std_logic;

    signal x: unsigned(9 downto 0); --VGA
    signal y: unsigned(9 downto 0);
    signal margen: std_logic;
    signal frame: std_logic;

    signal codigo: std_logic_vector(7 downto 0); --PS2
    signal datovalido: std_logic;
    signal error: std_logic;

    signal subir1: std_logic; --Teclado
    signal bajar1: std_logic;
    signal subir2: std_logic;
    signal bajar2: std_logic;
    signal tecla_inicio: std_logic;
    signal tecla_pausa: std_logic;
    signal tecla_reset: std_logic;

    signal jugar: std_logic;
    signal frenetico: std_logic; --Juego
    signal fin: std_logic;

    signal raqueta1_y: unsigned(9 downto 0);  --Raquetas
    signal raqueta2_y: unsigned(9 downto 0);

    signal pelota_x: unsigned(9 downto 0); --Pelota
    signal pelota_y: unsigned(9 downto 0);
    signal punto1: std_logic;
    signal punto2: std_logic;

    signal puntos1: unsigned(3 downto 0); --Puntuaciones
    signal puntos2: unsigned(3 downto 0);
    
    --INStanciacion de los componentes: 

COMPONENT PongReloj is
port (
  clk: in std_logic;  
  resetcpu: in std_logic;  
  clk25: out std_logic
  );
end component;

component PantallaTraductor is
    port (
        clk25: in std_logic; 
        reset: in std_logic;
        x: out unsigned(9 downto 0); --Bits x 640+16+96+48
        y: out unsigned(9 downto 0); --Bits y 480+10+2+33
        margen: out std_logic; --Señal si esta en el margen de 640x480
        frame: out std_logic; --Pulso de final de frame
        sincrohorizontal: out std_logic; 
        sincrovertical: out std_logic
    );
end component;

component PS2Transductor is
    port (
        clk: in std_logic;
        reset: in std_logic;
        relojPS2: in std_logic;
        datosPS2: in std_logic;
        codigo: out std_logic_vector(7 downto 0);
        datovalido: out std_logic;
        error: out std_logic
    );
end component;

component TecladoTraductor is
    port (
        clk: in std_logic;
        reset: in std_logic;
        codigo: in std_logic_vector(7 downto 0);
        datovalido: in std_logic;
        subir1: out std_logic;
        bajar1: out std_logic;
        subir2: out std_logic;
        bajar2: out std_logic;
        tecla_inicio: out std_logic;
        tecla_pausa: out std_logic;
        tecla_reset: out std_logic
    );
end component;
    
component PongJuego is
port (
     clk: in std_logic;
     reset: in std_logic;
     tecla_inicio: in std_logic;
     tecla_pausa: in std_logic;
     tecla_reset: in std_logic;
     puntos1: in unsigned(3 downto 0);
     puntos2: in unsigned(3 downto 0);
     jugar: out std_logic;
     frenetico: out std_logic;
     reiniciar: out std_logic;
     fin: out std_logic
    );
end component;

component Raqueta is
    port (
        clk25: in std_logic;
        reset: in std_logic;
        frame: in std_logic;
        subir: in std_logic;
        bajar: in std_logic;
        posicion_y: out unsigned(9 downto 0);
        jugar: in std_logic
    );
end component;

component Pelota is
    port (
        clk25: in std_logic;
        reset: in std_logic;
        frame: in std_logic;
        raqueta1_y: in unsigned(9 downto 0);
        raqueta2_y: in unsigned(9 downto 0);
        pelota_x: out unsigned(9 downto 0); --Son los de la esquina superior izq, como con el resto de raquetas, pantalla, numeros etc
        pelota_y: out unsigned(9 downto 0);
        punto1: out std_logic;
        punto2: out std_logic;
        jugar: in std_logic;
        frenetico: in std_logic
    );
end component;

component Puntuacion is
    port (
        clk25: in std_logic;
        reset: in std_logic;
        punto1: in std_logic;
        punto2: in std_logic;
        puntos1: out unsigned(3 downto 0);
        puntos2: out unsigned(3 downto 0)
    );
end component;

component PixelsPantalla is
    port (
        x: in unsigned(9 downto 0);
        y: in unsigned(9 downto 0);
        margen: in std_logic; --Son los valores que le va a dar el traductor
        raqueta1_y: in unsigned(9 downto 0);
        raqueta2_y: in unsigned(9 downto 0); --Solo hay y por que la x nunca cambia, se desplazan en vertical
        pelota_x: in unsigned(9 downto 0);
        pelota_y: in unsigned(9 downto 0); --unisged porque si no despues no se puede operar con ellos
        puntos1: in unsigned(3 downto 0);
        puntos2: in unsigned(3 downto 0);
        fin_juego: in std_logic;
        rojo: out std_logic_vector(3 downto 0); --Son los  bits por color que ponia en las especificaciones de la plcaa
        verde: out std_logic_vector(3 downto 0);
        azul: out std_logic_vector(3 downto 0)
    );
end component;

begin

    reset <= not CPU_RESETN;

--Reloj de 25
    Reloj: PongReloj PORT MAP (
            clk => CLK100MHZ,
            resetcpu => CPU_RESETN,
            clk25 => clk25
        );

 --VGA
   Pantalla: PantallaTraductor PORT MAP (
            clk25 => clk25,
            reset => reset,
            x => x,
            y => y,
            margen => margen,
            frame => frame,
            sincrohorizontal => VGA_HS,
            sincrovertical => VGA_VS
        );

--Ps2
    PS2: PS2Transductor PORT MAP (
            clk => CLK100MHZ,
            reset => reset,
            relojPS2 => PS2_CLK,
            datosPS2 => PS2_DATA,
            codigo => codigo,
            datovalido => datovalido,
            error => error
        );

  --Teclado
    Teclado: TecladoTraductor PORT MAP (
            clk => CLK100MHZ,
            reset => reset,
            codigo => codigo,
            datovalido => datovalido,
            subir1 => subir1,
            bajar1 => bajar1,
            subir2 => subir2,
            bajar2 => bajar2,
            tecla_inicio => tecla_inicio,
            tecla_pausa => tecla_pausa,
            tecla_reset => tecla_reset
        );

--Maquinaestados
    Juego: PongJuego PORT MAP (
            clk => CLK100MHZ,
            reset => reset,
            tecla_inicio => tecla_inicio,
            tecla_pausa => tecla_pausa,
            tecla_reset => tecla_reset,
            puntos1 => puntos1,
            puntos2 => puntos2,
            jugar => jugar,
            frenetico => frenetico,
            reiniciar => reiniciar,
            fin => fin
        );
        
--Raqueta1
    Raqueta1: Raqueta PORT MAP (
            clk25 => clk25,
            reset => reiniciar,
            frame => frame,
            subir => subir1,
            bajar => bajar1,
            posicion_y => raqueta1_y,
            jugar => jugar
        );

--Raqueta2
    Raqueta2: Raqueta PORT MAP (
            clk25 => clk25,
            reset => reiniciar,
            frame => frame,
            subir => subir2,
            bajar => bajar2,
            posicion_y => raqueta2_y,
            jugar => jugar
        );

--Balon
    Bola: Pelota PORT MAP (
            clk25 => clk25,
            reset => reiniciar,
            frame => frame,
            raqueta1_y => raqueta1_y,
            raqueta2_y => raqueta2_y,
            pelota_x => pelota_x,
            pelota_y => pelota_y,
            punto1 => punto1,
            punto2 => punto2,
            jugar => jugar,
            frenetico => frenetico
        );

--Puntuacion
    Marcador: Puntuacion PORT MAP (
            clk25 => clk25,
            reset => reiniciar,
            punto1 => punto1,
            punto2 => punto2,
            puntos1 => puntos1,
            puntos2 => puntos2
        );

 --Pixeles y colores
    Pixels: PixelsPantalla PORT MAP (
            x => x,
            y => y,
            margen => margen,
            raqueta1_y => raqueta1_y,
            raqueta2_y => raqueta2_y,
            pelota_x => pelota_x,
            pelota_y => pelota_y,
            puntos1 => puntos1,
            puntos2 => puntos2,
            fin_juego => fin,
            rojo => VGA_R,
            verde => VGA_G,
            azul => VGA_B
        );

end Behavioral;
