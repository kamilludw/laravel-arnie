ARNIE ?= ../arnie/build/arnie
TESTS = $(wildcard *_test.arn)
SOURCES = $(wildcard APP/*.arn LARAVEL/*/*.arn)

all: build/tasks build/artisan

build/%: %.arn $(SOURCES)
	mkdir -p build
	$(ARNIE) build $< -o $@

.PHONY: all test $(TESTS)
test: $(TESTS)
$(TESTS):
	$(ARNIE) test $@
