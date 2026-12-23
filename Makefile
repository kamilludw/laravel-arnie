ARNIE ?= ../arnie/build/arnie
TESTS = $(wildcard *_test.arn)
SOURCES = $(wildcard APP/*.arn APP/*/*.arn LARAVEL/*/*.arn)

all: build/tasks build/artisan

build/%: %.arn $(SOURCES)
	mkdir -p build
	$(ARNIE) build $< -o $@

# Generate the models from their definitions.
models:
	$(ARNIE) run models.arn

# Generate the views from their templates.
views:
	$(ARNIE) run views.arn

.PHONY: all models views test $(TESTS)
test: $(TESTS)
$(TESTS):
	@mkdir -p build
	$(ARNIE) test $@
