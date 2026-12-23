ARNIE ?= ../arnie/build/arnie
TESTS = $(wildcard *_test.arn)

build/tasks: $(wildcard *.arn APP/*.arn LARAVEL/*/*.arn)
	mkdir -p build
	$(ARNIE) build tasks.arn -o $@

.PHONY: test $(TESTS)
test: $(TESTS)
$(TESTS):
	$(ARNIE) test $@
