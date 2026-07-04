BACKEND ?= opencl
RUNS ?= 10

SEED ?= 17
ROWS ?= 10
COLS ?= 10000000
DENSITIES ?= 1 2 3 4 5 10 15 20

DATA := $(addprefix smvm_data/smvm_tst,$(addsuffix .in,$(DENSITIES)))
BENCH_OPTIONS := --backend=$(BACKEND) --runs=$(RUNS) 

.DEFAULT_GOAL := all

.PHONY: all
all: regenerate-data
	$(MAKE) benchmark

.PHONY: data
data: $(DATA)

smvm_generate: smvm_generate.fut
	futhark c -o $@ $<

smvm_data/smvm_tst%.in: smvm_generate
	mkdir -p smvm_data
	echo '$(SEED) $(ROWS) $(COLS) $*' | \
		./smvm_generate -e generate -b > $@


.PHONY: benchmark
benchmark: $(DATA)

	rm -f data/smvm:main-smvm_data_smvm_tst*.in.out
	rm -f data/smvm_expand:main-smvm_data_smvm_tst*.in.out
	rm -f smvm.fut.actual smvm.fut.expected

	@echo '=== futhark: natural  ==='
	futhark bench smvm.fut $(BENCH_OPTIONS)
	@echo '==================================='

	@echo '=== futhark-old: expand_reduce  ==='
	futhark-old bench smvm_expand.fut $(BENCH_OPTIONS)
	@echo '==================================='
		
	@echo '=== futhark-old: natural  ==='
	futhark-old bench smvm.fut $(BENCH_OPTIONS)
	@echo '==================================='
	
	@echo '=== futhark-old: natural (c) ==='
	futhark-old bench smvm.fut --backend=c --runs=$(RUNS) 
	@echo '==================================='

.PHONY: clean
clean:
	rm -f smvm smvm_expand smvm_generate 

.PHONY: clean-data
clean-data:
	rm -f $(DATA)

.PHONY: regenerate-data
regenerate-data:
	$(MAKE) clean clean-data
	$(MAKE) data
