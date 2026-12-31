📌 Description

This c program calculates:

- Average grade
- Maximum grade
- Minimum grade
- Letter grade (A–F)
- Pass/Fail status

🚀 Features

- Input validation (0–100)
- Uses loops, conditions, and functions
- Clean and structured logic


📷 Example

Enter number of grades: 3
Enter marks of grade 1: 80
Enter marks of grade 2: 90
Enter marks of grade 3: 70

Maximum: 90.00
Minimum: 70.00
Average: 80.00
Grade: B
Pass
## Tests

Run the test script:

```bash
./run_tests.sh
```

It needs only `bash` and `gcc`. It compiles `main.c` with `-Wall -Wextra -std=c11`, checks valid marks, failing marks, invalid count, invalid grade, non-numeric input and end of input, prints one PASS or FAIL line, and exits non-zero if a test fails.
