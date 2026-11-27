CXX      ?= g++
CXXFLAGS ?= -std=c++17 -O2 -Wall -Wextra

TESTS = python3 public-tests/run_tests.py --iss "./iss"

SRCS = $(wildcard src/*.cpp)
HDRS = $(wildcard src/*.hpp)

iss: $(SRCS) $(HDRS)
	$(CXX) $(CXXFLAGS) -o iss $(SRCS)

test-cp1: iss
	$(TESTS) cp1

test-cp2: iss
	$(TESTS) cp2

test-cp3: iss
	$(TESTS) cp3

test-final: iss
	$(TESTS) final

# our own test programs in tests/
test-ours: iss
	$(TESTS) $(abspath tests)

clean:
	rm -f iss iss.exe *.o

.PHONY: test-cp1 test-cp2 test-cp3 test-final test-ours clean
