# 🔐 Digital Lock System (Verilog)

## 📌 Overview
This project implements a **secure digital lock system** using Verilog HDL.

Features:
- 4-digit password authentication
- Sequential input validation
- Timing constraint between inputs (1 second)
- Lockout after 3 incorrect attempts
- Cooldown period (5 seconds)
- Success counter tracking

---

## 🧠 Design Architecture
- Finite State Machine (FSM)
- Counters for timing control
- Synchronous sequential logic

---

## 🔢 Password
Default password: **1-2-3-4**

---

## ⚙️ Simulation Tools
- Icarus Verilog (iverilog)
- GTKWave

---

## ▶️ How to Run

```bash
iverilog -o lock_tb src/digital_lock_system.v tb/tb_digital_lock.v
vvp lock_tb
gtkwave digital_lock.vcd
# digital-lock-system
# digital-lock-system
# digital-lock-system
# digital-lock-system
