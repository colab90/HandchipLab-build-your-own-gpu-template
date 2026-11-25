LESSON ?= $(shell cat .handchiplab/lesson)
TESTS_REPOSITORY ?= https://github.com/colab90/HandchipLab-build-your-own-gpu-test.git
TESTS_DIR ?= .handchiplab/tests

.PHONY: sim clean

sim: $(TESTS_DIR)/.git
	mkdir -p build
	$(MAKE) -C "$(TESTS_DIR)" sim LESSON="$(LESSON)" STUDENT_RTL_DIR="$(CURDIR)/rtl" STUDENT_BUILD_DIR="$(CURDIR)/build"

$(TESTS_DIR)/.git:
	git clone --depth 1 "$(TESTS_REPOSITORY)" "$(TESTS_DIR)"

clean:
	rm -rf build $(TESTS_DIR)
