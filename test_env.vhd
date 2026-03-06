
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
          
end test_env;
architecture Behavioral of test_env is

signal en: std_logic;
signal instruction: std_logic_vector(31 downto 0);
signal pcPlus4: std_logic_vector(31 downto 0);
signal JumpAddrforIFetch: std_logic_vector(31 downto 0);

signal res: std_logic_vector(31 downto 0);

signal RegDstUC : std_logic;
signal ExtOpUC : std_logic;
signal ALUSrcUC : std_logic;
signal BranchUC : std_logic;
signal JumpUC : std_logic;
signal ALUOpUC : std_logic_vector(1 downto 0);
signal MemWriteUC : std_logic;
signal MemtoRegUC : std_logic;
signal RegWriteUC : std_logic ;
signal Br_neUC : std_logic;
signal Br_gezUC : std_logic;

signal RD1ID: std_logic_vector(31 downto 0);
signal RD2ID: std_logic_vector(31 downto 0);
signal Ext_ImmID: std_logic_vector(31 downto 0);
signal funcID: std_logic_vector(5 downto 0);
signal saID: std_logic_vector(4 downto 0);
signal WDID: std_logic_vector(31 downto 0);
signal WAID: std_logic_vector(4 downto 0);
signal rtID: std_logic_vector(4 downto 0);
signal rdID: std_logic_vector(4 downto 0);

signal ZeroBeqEX: std_logic;
signal Br_gezEx: std_logic;
signal AluResEX: std_logic_vector(31 downto 0);
signal BranchAddressEX: std_logic_vector(31 downto 0);
signal rWAEX: std_logic_vector(4 downto 0);


signal MemDataMEM: std_logic_vector(31 downto 0);
signal AluRes_outMEM: std_logic_vector(31 downto 0);

signal Beq_res:std_logic;
signal Br_ne_res:std_logic;
signal Br_gez_res:std_logic;
signal result_branches: std_logic;

--for pipeline:
--IF_ID
signal PCp4_IF_ID: std_logic_vector(31 downto 0);
signal Instruction_IF_ID : std_logic_vector(31 downto 0);
--ID_EX
signal RegDst_ID_EX : std_logic;
signal ALUSrc_ID_EX :std_logic;
signal Branch_ID_EX : std_logic;
signal ALUOp_ID_EX :  std_logic_vector(1 downto 0);
signal MemWrite_ID_EX : std_logic;
signal MemtoReg_ID_EX :std_logic;
signal RegWrite_ID_EX :std_logic;
signal RD1_ID_EX : std_logic_vector(31 downto 0);
signal RD2_ID_EX : std_logic_vector(31 downto 0);
signal Ext_Imm_ID_EX : std_logic_vector(31 downto 0);
signal Func_ID_EX : std_logic_vector(5 downto 0);
signal Sa_ID_EX : std_logic_vector(4 downto 0);
signal Rd_ID_EX : std_logic_vector(4 downto 0);
signal Rt_ID_EX : std_logic_vector(4 downto 0);
signal PcPlus4_ID_EX :  std_logic_vector(31 downto 0);
signal Br_ne_ID_EX : std_logic;
signal Br_gez_ID_EX : std_logic;
--EX_MEM
signal Branch_EX_MEM : std_logic;
signal MemWrite_EX_MEM :  std_logic;
signal MemtoReg_EX_MEM :  std_logic;
signal RegWrite_EX_MEM :  std_logic;
signal Zero_EX_MEM :  std_logic;
signal BranchAddr_EX_MEM :  std_logic_vector(31 downto 0);
signal ALURes_EX_MEM : std_logic_vector(31 downto 0);
signal WA_EX_MEM : std_logic_vector(4 downto 0);
signal Br_gez_EX_MEM : std_logic;
signal Br_gez_EX_MEM_ID_EX: std_logic;
signal Br_ne_EX_MEM: std_logic;
signal RD2_EX_MEM : std_logic_vector(31 downto 0);
--MEM/WB
signal MemToReg_MEM_WB : std_logic;
signal RegWrite_MEM_WB :  std_logic;
signal ALURes_MEM_WB :  std_logic_vector(31 downto 0);
signal MemData_MEM_WB :  std_logic_vector(31 downto 0);
signal WA_MEM_WB :  std_logic_vector(4 downto 0);

component mpg
    Port ( enable : out STD_LOGIC;
           btn : in STD_LOGIC;
           clk : in STD_LOGIC);
end component;

component SSD
   Port ( clk : in STD_LOGIC;
           digits : in STD_LOGIC_VECTOR(31 downto 0);
           an : out STD_LOGIC_VECTOR(7 downto 0);
           cat : out STD_LOGIC_VECTOR(6 downto 0));
end component;

component IFetch
    Port ( Jump: in std_logic;
         JumpAddress: in std_logic_vector(31 downto 0);
         PCSrc: in std_logic;
         BranchAddress: in std_logic_vector( 31 downto 0);
         en: in std_logic;
         rst: in std_logic;
         clk: in std_logic;
         instruction: out std_logic_vector( 31 downto 0);
         pcPlus4: out std_logic_vector(31 downto 0));
end component;

component UC 
   Port (Instr: in std_logic_vector(5 downto 0);
         RegDst: out std_logic;
         ExtOp: out std_logic;
         ALUSrc: out std_logic;
         Branch: out std_logic;
         Jump: out std_logic;
         ALUOp: out std_logic_vector(1 downto 0);
         MemWrite: out std_logic;
         MemtoReg: out std_logic;
         RegWrite: out std_logic;
         Br_ne: out std_logic;
         Br_gez: out std_logic);
end component;

component ID 
  Port (RegWrite: in std_logic;
        Instr: in std_logic_vector(25 downto 0);
        WA: in std_logic_vector(4 downto 0);
        En: in std_logic ;
        ExtOp: in std_logic;
        WD: in std_logic_vector(31 downto 0);
        RD1: out std_logic_vector(31 downto 0);
        RD2: out std_logic_vector(31 downto 0);
        Ext_Imm: out std_logic_vector( 31 downto 0);
        func: out std_logic_vector(5 downto 0);
        sa: out std_logic_vector(4 downto 0);
        clk: in std_logic;
        rd: out std_logic_vector(4 downto 0);
        rt: out std_logic_vector(4 downto 0));
end component;

component EX 
  Port (RD1: std_logic_vector( 31 downto 0);
        ALUSrc: in std_logic;
        RD2: in std_logic_vector(31 downto 0);
        Ext_Imm: std_logic_vector(31 downto 0);
        sa: in std_logic_vector(4 downto 0);
        func: in std_logic_vector(5 downto 0);
        ALUOp: in std_logic_vector(1 downto 0);
        pcPlus4: in std_logic_vector(31 downto 0);
        ALURes: out std_logic_vector(31 downto 0);
        BranchAddress: out std_logic_vector(31 downto 0);
        Zero_Beq: out std_logic;
        Br_gez: out std_logic;
        
        rt: in std_logic_vector(4 downto 0);
        rd: in std_logic_vector(4 downto 0);
        RegDst: in std_logic;
        rWA: out std_logic_vector(4 downto 0));
end component;

component MEM
  Port (MemWrite: in std_logic;
        ALURes_in: in std_logic_vector(31 downto 0);
        RD2: in std_logic_vector(31 downto 0);
        clk: in std_logic;
        en: in std_logic;
        MemData: out std_logic_vector(31 downto 0);
        ALURes_out: out std_logic_vector(31 downto 0) );
end component;

begin


led(11 downto 0)<=ALUOpUC&RegDstUC&ExtOpUC&ALUSrcUC&BranchUC&JumpUC&MemWriteUC&MemtoRegUC&RegWriteUC&Br_neUC&Br_gezUC;

process(sw(7 downto 5),instruction, pcPlus4,RD1ID,RD2ID,Ext_ImmID,ALUResEX,MemDataMEM,WDID)
  begin
    case sw(7 downto 5) is
        when "000" => res <= instruction;
        when "001" => res <= pcPlus4;
        when "010" => res <= RD1_ID_EX; -- cum fac aici cu RD1EX
        when "011" => res <= RD2_ID_EX;
        when "100" => res <= Ext_imm_ID_EX;
        when "101" => res <= ALUResEX;
        when "110" => res <= MemDataMEM;
        when "111" => res <= WDID;
        when others => res <= X"00000000";
    end case;
end process;

--pipeline registers
process(clk)
  begin
    if rising_edge(clk) then 
        if en='1' then
        
            --IF_ID
            PCp4_IF_ID<=pcPlus4;
            Instruction_IF_ID<= instruction;
            --ID_EX
            RegDst_ID_EX <= RegDstUC;
            ALUSrc_ID_EX <= ALUSrcUC;
            Branch_ID_EX <= BranchUC;
            ALUOp_ID_EX <=ALUOpUC;
            MemWrite_ID_EX <= MemWriteUC;
            MemtoReg_ID_EX <= MemToRegUC;
            RegWrite_ID_EX <= RegWriteUC;   
            RD1_ID_EX <= RD1ID;
            RD2_ID_EX <= RD2ID;
            Ext_Imm_ID_EX <= Ext_ImmID;
            Func_ID_EX <= funcID;
            Sa_ID_EX <= saID;
            Rd_ID_EX <= rdID;
            Rt_ID_EX <= rtID;
            PcPlus4_ID_EX <= PCp4_IF_ID;
            Br_ne_ID_EX <= Br_neUC;
            Br_gez_ID_EX <= Br_gezUC;
            --Ex/MEM
            Branch_EX_MEM <= Branch_ID_EX;
            Br_gez_EX_MEM <= Br_gezEx;
            Br_gez_EX_MEM_ID_EX <=  Br_gez_ID_EX ;
            Br_ne_EX_MEM <= Br_ne_ID_EX;
            Zero_EX_MEM <= ZeroBeqEX;
            MemWrite_EX_MEM <= MemWrite_ID_EX;
            MemtoReg_EX_MEM <= MemtoReg_ID_EX;
            RegWrite_EX_MEM <= RegWrite_ID_EX;
            BranchAddr_EX_MEM <= BranchAddressEX;
            ALURes_EX_MEM <= AluResEX;
            WA_EX_MEM <= rWAEX;
            RD2_EX_MEM <= RD2_ID_EX;
            --MEM/WB
            MemToReg_MEM_WB <=  MemtoReg_EX_MEM;
            RegWrite_MEM_WB <= RegWrite_EX_MEM;
            ALURes_MEM_WB <= AluRes_outMEM;
            MemData_MEM_WB <= MemDataMEM;
            WA_MEM_WB <=  WA_EX_MEM ;
          
        end if;
    end if;
end process;

JumpAddrforIFetch<=PCp4_IF_ID(31 downto 28)& Instruction_IF_ID(25 downto 0)&"00";

Beq_res<=Branch_EX_MEM and Zero_EX_MEM;
Br_ne_res <= Br_ne_EX_MEM and (not Zero_EX_MEM);
Br_gez_res <= Br_gez_EX_MEM and Br_gez_EX_MEM_ID_EX;
result_branches <= (Beq_res or Br_ne_res) or Br_gez_res;

WDID <=  ALURes_MEM_WB when MemToReg_MEM_WB='0' else  MemData_MEM_WB;

MPG_button_instance: mpg port map(en,btn(0),clk);
display : SSD port map (clk, res, an ,cat);

IFetch_connection : IFetch port map (JumpUC,JumpAddrforIFetch,result_branches, BranchAddr_EX_MEM,en,btn(1),clk,instruction, pcPlus4);
UC_connect: UC port map (Instruction_IF_ID(31 downto 26),RegDstUC,ExtOpUC,ALUSrcUC,BranchUC,JumpUC,ALUOpUC,MemWriteUC,MemtoRegUC,RegWriteUC,Br_neUC,Br_gezUC);
ID_connect: ID port map (RegWrite_MEM_WB,Instruction_IF_ID(25 downto 0),WA_MEM_WB,en,ExtOpUC,WDID,RD1ID,RD2ID,Ext_ImmID,funcID,saID,clk,rdID,rtID);
Ex_connect: EX port map (RD1_ID_EX,ALUSrc_ID_EX,RD2_ID_EX,Ext_Imm_ID_EX,Sa_ID_EX,Func_ID_EX,ALUOp_ID_EX,PCplus4_ID_EX,ALUResEX,BranchAddressEX,ZeroBeqEX,Br_gezEX,Rt_ID_EX,Rd_ID_EX,RegDst_ID_EX,rWAEX);
MEM_connect: MEM port map (MemWrite_EX_MEM, ALURes_EX_MEM , RD2_EX_MEM ,clk,en,MemDataMEM,AluRes_outMEM);

end Behavioral;
