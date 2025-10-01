# RV32I CPU (SystemVerilog)

이 프로젝트는 **RISC-V RV32I ISA**를 지원하는 단일 사이클(single-cycle) CPU를 **SystemVerilog**로 설계한 것입니다.  
주요 구성 요소(Instruction Memory, Data Memory, ALU, Register File, Control Unit, Datapath, PC 등)를 직접 설계 및 연결하여 기본적인 **연산, 로드/스토어, 분기, 점프 명령어**를 실행할 수 있습니다.  

---

## 🏗 프로젝트 구조
<img width="1747" height="1300" alt="image" src="https://github.com/user-attachments/assets/36e807d9-9122-4627-b453-dcac0c2aff7f" />

- RX32I_TOP.sv // Top module (CPU + Memory 연결)
- RV32I_Core.sv // CPU Core (Control + Datapath)
- instr_mem.sv // Instruction Memory (ROM)
- data_mem.sv // Data Memory (RAM)
- control_unit.sv // 명령어 해석 및 제어 신호 생성
- datapath.sv // 데이터 경로 (ALU, Register File, PC, Mux 등)
- program_counter.sv // PC 레지스터
- register_file.sv // 32개 레지스터 파일
- ALU.sv // 산술/논리 연산 + Branch 판정
- extend.sv // Immediate 값 확장
- mux_2x1.sv / mux_5x1.sv // MUX 유닛
- pc_adder.sv // PC + 4, PC + imm 계산

---

## ⚡ 지원하는 명령어

- **R-type**: `ADD, SUB, SLL, SRL, SRA, SLT, SLTU, XOR, OR, AND`
- **I-type**: `ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI, JALR`
- **S-type**: `SB, SH, SW`
- **B-type**: `BEQ, BNE, BLT, BGE, BLTU, BGEU`
- **U-type**: `LUI, AUIPC`
- **J-type**: `JAL`

---

## 🧪 테스트 방법

1. `instr_mem.sv` 내부의 ROM 배열에 원하는 명령어를 직접 넣어 테스트할 수 있습니다.  
   ```verilog
   rom[0] = 32'h00208333; // add x6, x1, x2
   rom[1] = 32'h404183B3; // sub x7, x3, x4
초기 레지스터 값은 register_file.sv에서 설정 가능합니다.

verilog
코드 복사
reg_file[1] = 32'd1;
reg_file[2] = 32'd2;
reg_file[6] = 32'h1234_5678; // 예: Load/Store test용
시뮬레이션은 Vivado/Xilinx XSIM, ModelSim, Verilator 등 SystemVerilog 지원 툴에서 실행할 수 있습니다.

📌 특징
단일 사이클 구조 → 직관적 이해와 검증에 적합

Immediate Extend 모듈 → 명령어 타입별 상수 확장

Byte Addressing 지원 → LB/LH/LW, SB/SH/SW 명령어 동작

Branch/Jump 명령어 구현 → BEQ/BNE/BLT..., JAL/JALR 실행 가능

모듈화 설계 → 각 기능을 독립적으로 테스트 가능

🚧 Limitations & Future Work
현재는 단일 사이클 구조이므로 성능 한계 존재

Hazard 처리 미지원 (데이터/제어 Hazard 고려 X)

캐시(Cache) 미구현 → 메모리 접근 성능 제한

향후 개선 방향:

파이프라인 구조 적용

Hazard detection & forwarding 추가

RV32M (곱셈/나눗셈) 등 ISA 확장

캐시 및 고급 메모리 시스템 도입

📖 참고
RISC-V 공식 스펙 (RV32I)

Computer Organization and Design RISC-V Edition
(David A. Patterson, John L. Hennessy)

