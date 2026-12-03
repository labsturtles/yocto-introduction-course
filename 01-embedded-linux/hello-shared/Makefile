
# Homework 01 - Cross-Compiled C Application and Shared Library

# Cross-compilation toolchain
CROSS_COMPILE ?= aarch64-linux-gnu-
CC = $(CROSS_COMPILE)gcc

# Compiler and linker flags
CFLAGS = -Wall -Wextra -O2
PICFLAGS = -fPIC
LDFLAGS = -L.
LDLIBS = -lmessage

# Output files
TARGET = hello
LIBRARY = libmessage.so

# Default target
.PHONY: all clean
all: $(TARGET) $(LIBRARY)

# Compile the shared library source
message.o: message.c message.h
	$(CC) $(CFLAGS) $(PICFLAGS) -c message.c -o message.o

# Link the shared library
$(LIBRARY): message.o
	$(CC) -shared -o $(LIBRARY) message.o

# Compile the main application
main.o: main.c message.h
	$(CC) $(CFLAGS) -c main.c -o main.o

# Link the executable against the shared library
$(TARGET): main.o $(LIBRARY)
	$(CC) -o $(TARGET) main.o $(LDFLAGS) $(LDLIBS) -Wl,-rpath,'$$ORIGIN'

# Remove generated files
clean:
	rm -f $(TARGET) $(LIBRARY) *.o
