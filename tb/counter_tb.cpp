#include "Vcounter.h"
#include "verilated.h"
#include "verilated_fst_c.h"

#include <cstdint>
#include <cstdlib>
#include <iostream>

static void tick(Vcounter* dut, VerilatedFstC* trace, vluint64_t& sim_time) {
  dut->clk = 0;
  dut->eval();
  trace->dump(sim_time++);

  dut->clk = 1;
  dut->eval();
  trace->dump(sim_time++);
}

int main(int argc, char** argv) {
  Verilated::commandArgs(argc, argv);
  Verilated::traceEverOn(true);

  auto* dut = new Vcounter;
  auto* trace = new VerilatedFstC;
  dut->trace(trace, 99);
  trace->open("wave.fst");

  vluint64_t sim_time = 0;
  uint32_t expected = 0;
  constexpr uint32_t mask = 0xFF;

  dut->rst_n = 0;
  dut->en = 0;
  dut->clk = 0;
  dut->eval();
  trace->dump(sim_time++);

  for (int i = 0; i < 2; ++i) {
    tick(dut, trace, sim_time);
  }

  dut->rst_n = 1;
  dut->en = 1;

  for (int i = 0; i < 20; ++i) {
    tick(dut, trace, sim_time);
    expected = (expected + 1) & mask;
    if (dut->count != expected) {
      std::cerr << "Mismatch at cycle " << i
                << ": expected=" << expected
                << " got=" << static_cast<uint32_t>(dut->count) << "\n";
      trace->close();
      delete trace;
      delete dut;
      return EXIT_FAILURE;
    }
  }

  std::cout << "PASS: counter increments as expected\n";
  trace->close();
  delete trace;
  delete dut;
  return EXIT_SUCCESS;
}
