# uEASE for Raspberry Pi 4 -- build with `make`, test with `make test`.

CC      ?= gcc
CFLAGS  ?= -O2 -g
CFLAGS  += -std=gnu11 -Wall -Wextra -Wno-unused-parameter -MMD -MP
LDLIBS  += -lpthread
PYTHON  ?= python3
BUILD   := build

CORE_SRC := src/link.c
SIM_SRC  := src/sim/sim_target.c src/sim/sim_link.c
RPI_SRC  := src/rpi/gpio.c src/rpi/rpi_common.c src/rpi/link_gpio.c src/rpi/link_spi.c
TEST_SRC := tests/test_main.c tests/test_link.c tests/test_rpi_gpio.c

obj = $(patsubst %.c,$(BUILD)/%.o,$(1))

.PHONY: all test clean
all: $(BUILD)/run_tests $(BUILD)/bb_trace

$(BUILD)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/run_tests: $(call obj,$(TEST_SRC) $(CORE_SRC) $(SIM_SRC) $(RPI_SRC))
	$(CC) $(CFLAGS) $^ -o $@ $(LDLIBS)

$(BUILD)/bb_trace: $(call obj,tests/bb_trace.c)
	$(CC) $(CFLAGS) $^ -o $@ $(LDLIBS)

test: all
	$(BUILD)/run_tests
	$(PYTHON) tests/pio_equiv.py $(BUILD)/bb_trace

clean:
	rm -rf $(BUILD)

-include $(shell find $(BUILD) -name '*.d' 2>/dev/null)
