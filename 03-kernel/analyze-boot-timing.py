#!/usr/bin/env python3

import csv
import statistics
from pathlib import Path

path = Path(__file__).with_name("boot-timing.csv")

with path.open() as file:
    rows = list(csv.DictReader(file))

results = {}

print("Module 03 - The Linux Kernel")
print("UART Boot Performance Benchmark")
print("Kernel: 6.18.68-v8-javier-mainar")

for baudrate in (115200, 9600):

    tests = [
        row for row in rows
        if int(row["Baudrate"]) == baudrate
    ]

    kernel = [float(row["Kernel_s"]) for row in tests]
    userspace = [float(row["Userspace_s"]) for row in tests]
    total = [float(row["Total_s"]) for row in tests]

    mean = statistics.mean(total)
    deviation = statistics.stdev(total)

    results[baudrate] = mean

    print(f"\n=== UART {baudrate} baud ===")
    print(f"Tests: {len(tests)}")
    print(f"Mean kernel: {statistics.mean(kernel):.3f} s")
    print(f"Mean userspace: {statistics.mean(userspace):.3f} s")
    print(f"Mean total: {mean:.3f} s")
    print(f"Median: {statistics.median(total):.3f} s")
    print(f"Minimum: {min(total):.3f} s")
    print(f"Maximum: {max(total):.3f} s")
    print(f"Range: {max(total)-min(total):.3f} s")
    print(f"Sample standard deviation: {deviation:.3f} s")
    print(f"Coefficient of variation: {100*deviation/mean:.2f}%")

    failed = sum(int(row["Failed_services"]) for row in tests)
    print(f"Failed services: {failed}")

fast = results[115200]
slow = results[9600]

print("\n=== COMPARISON ===")
print(f"Additional boot time: {slow-fast:.3f} s")
print(f"Slowdown factor: {slow/fast:.2f}x")
print(f"Boot time increase: {(slow/fast-1)*100:.2f}%")
