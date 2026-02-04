MODEL=$(shell cat sail_files)
# Those 2 are picked up by dune, hence the export
export SAIL_OPTS=--strict-var
export SAIL_COQ_OPTS=--coq-record-update

SAIL_GEN_C_FLAGS = -O
SAIL_FLAGS=$(SAIL_OPTS)
SAIL_LD_FLAGS+=-L/opt/homebrew/lib
SAIL_C_FLAGS+=-I/opt/homebrew/include
SAIL_MAIN=c-main.sail
VERBOSE_FLAG=-verbose 1

default: coq

coq:
	dune build

coq-snapshot:
	@# First build the file and then check that they match
	-dune build @snapshot --auto-promote
	@dune build @snapshot

check: $(MODEL)
	sail $(SAIL_OPTS) --just-check $(MODEL)

interactive: $(MODEL)
	sail $(SAIL_OPTS) -i $(MODEL)

clean:
	dune clean

.PHONY: clean coq coq-snapshot check default interactive gen_c

lean: $(MODEL)
	-mkdir lean-snapshot
	sail --lean-output-dir lean-snapshot --lean $(MODEL)

c/sail-tiny-arm-gen.c: $(MODEL) $(SAIL_MAIN)
	mkdir -p c
	sail -dprofile $(VERBOSE_FLAG) -memo_z3 \
		-c $(SAIL_GEN_C_FLAGS) $(SAIL_FLAGS) $(MODEL) $(SAIL_MAIN) -o c/sail-tiny-arm-gen

gen_c c c.stamp: c/sail-tiny-arm-gen.c
	$(CC) -O2 -DHAVE_SETCONFIG c/sail-tiny-arm-gen.c $(SAIL_DIR)/lib/*.c $(SAIL_C_FLAGS) $(SAIL_LD_FLAGS) -lgmp -lz -I $(SAIL_DIR)/lib/ -o c/sail-tiny-arm-gen
	touch c.stamp
