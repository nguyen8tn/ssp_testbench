#!/bin/bash

# Simple run script for SPI UVM Testbench

# Default values
SIM=${SIM:-questa}
TEST=${TEST:-spi_basic_test}
VERBOSITY=${VERBOSITY:-UVM_MEDIUM}
GUI=${GUI:-0}

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -sim)
      SIM="$2"
      shift 2
      ;;
    -test)
      TEST="$2"
      shift 2
      ;;
    -v|-verbosity)
      VERBOSITY="$2"
      shift 2
      ;;
    -gui)
      GUI=1
      shift
      ;;
    -h|-help)
      echo "Usage: ./run.sh [options]"
      echo ""
      echo "Options:"
      echo "  -sim <simulator>     Simulator to use (questa/vcs/xcelium)"
      echo "  -test <test_name>    Test to run"
      echo "  -v <verbosity>       UVM verbosity level"
      echo "  -gui                 Run with GUI"
      echo "  -h                   Display this help"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

echo "========================================="
echo "SPI UVM Testbench Simulation"
echo "========================================="
echo "Simulator: $SIM"
echo "Test:      $TEST"
echo "Verbosity: $VERBOSITY"
echo "GUI:       $GUI"
echo "========================================="

# Run make
if [ $GUI -eq 1 ]; then
  make sim SIM=$SIM TEST=$TEST VERBOSITY=$VERBOSITY GUI=1
else
  make sim SIM=$SIM TEST=$TEST VERBOSITY=$VERBOSITY
fi
