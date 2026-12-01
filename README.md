# 8086 Assembly Quiz Program

A multiple-choice quiz written in **x86 (8086) assembly** for a Microprocessors course project. It asks 10 general-knowledge questions, checks the answers, and shows the score, percentage and letter grade.

## Features

- 10 questions, each with four options (A, B, C, D)
- **Input validation:** only A–D are accepted, lowercase letters are converted to uppercase, and anything else shows "Invalid!" and asks again
- Answers are stored in an array and compared with the answer key in a loop
- Shows the **score** (out of 10), the **percentage**, and a **letter grade** (A ≥ 90%, B ≥ 80%, C ≥ 70%, D ≥ 60%, otherwise F)

## What it demonstrates

- DOS interrupts (`INT 21H`) for printing text and reading the keyboard
- Arrays with indexed addressing (`SI`, `BX`, `DI`)
- Loops with `LOOP` and `CX`, and conditional jumps (`CMP`, `JE`, `JGE`)
- Subroutines with `CALL`/`RET`, saving and restoring registers on the stack
- Arithmetic with `MUL` and `DIV`, and converting numbers to ASCII for display

## How to run

1. Open `quiz.asm` in emu8086 (or a similar 8086 emulator such as DOSBox with an assembler).
2. Compile it as a **COM** program and run it.
3. Press any key to start, then answer each question with A, B, C or D.

## Project structure

```
quiz.asm    the full program: data, main quiz loop, grading and the SHOW_QUESTION and GET_INPUT subroutines
```
