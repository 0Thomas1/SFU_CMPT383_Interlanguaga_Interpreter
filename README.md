# Haskell & Rust FFI Interpreter

![Haskell](https://img.shields.io/badge/Haskell-Language-purple) ![Rust](https://img.shields.io/badge/Rust-Systems-orange) ![Docker](https://img.shields.io/badge/Docker-Environment-blue)

## 📖 Project Overview
This project demonstrates the integration of **Haskell** and **Rust** via a Foreign Function Interface (FFI). It implements an interpreter where Haskell serves as the frontend (handling AST parsing and static type checking) and Rust serves as the high-performance backend (handling memory management, runtime evaluation, and vector operations).

The core challenge of this project was bridging the gap between Haskell's managed runtime and Rust's ownership model, ensuring type safety across the language boundary.

## 🚀 Key Features

* **Hybrid Architecture:** Combines Haskell's expressive type system with Rust's zero-cost abstractions.
* **Static Type Checking:** Implements a rigorous `typecheck` phase in Haskell before execution.
* **Foreign Function Interface (FFI):** Uses manual bindings to pass pointers and structures between the two languages.
* **Custom Vector Handling:** Implements `EVec` and `vec_push` logic manually in Rust to handle dynamic arrays within the interpreter.
* **Overloaded Types:** Handles complex evaluation logic for overloaded types like `EDouble`.

## 🛠️ Technical Stack
* **Frontend:** Haskell (AST, Type Checking, FFI Bindings)
* **Backend:** Rust (Runtime Evaluation, Memory Management)
* **Containerization:** Docker (Isolated build environment)

---

## 💻 Setup & Usage

This project is containerized to ensure consistent dependency management between the two language ecosystems.

### 1. Docker Environment
To spin up the development environment:

1.  Navigate to the `docker` directory.
2.  Run the container:
    ```bash
    docker compose up
    ```
    *Note: Ensure no other Docker images are running on the same ports before starting.*

### 2. Compilation Strategy (Critical)
Because Haskell links against Rust binaries, the build order is strict:

1.  **Build Rust first:**
    Navigate to the `rust` directory and compile the release binaries:
    ```bash
    cargo build --release
    ```
2.  **Run Haskell:**
    Once the Rust bindings are generated, navigate to the `haskell` directory to run or compile the interpreter.

> **Development Tip:** If you modify any Rust code (e.g., `helpers.rs`), you **must** rebuild the Rust project before the changes will be visible to the Haskell runtime.

### 3. IDE Configuration
For VS Code users, syntax highlighting and LSP support require opening the specific language subdirectories:
* Open the `/haskell` folder directly for Haskell work.
* Open the `/rust` folder directly for Rust work.
* *Opening the root `synced` directory may break syntax highlighting.*

---

## 🧠 Implementation Details

### Evaluation Pipeline
The interpreter follows a strict pipeline to ensure safety:

1.  **Type Check:** The expression is validated against the Haskell type system. If it fails, `Nothing` is returned immediately.
2.  **FFI Call:** If valid, the typed expression (`TypedExpr`) is passed to a specific helper function with the signature `TypedExpr -> IO (Ptr Value)`.
3.  **Rust Execution:** Rust receives the pointer, executes the logic (e.g., integer addition via `EAdd`, vector manipulation via `mapM` logic), and returns the raw value.
4.  **Display:** The result is marshaled back and displayed using `showValue`.

### Vector Operations
A highlight of this implementation is the vector support (`EVec`). This required:
* Adding custom bindings for `vec_push` in Rust's `helpers.rs`.
* Manually managing the memory allocation for vectors across the FFI boundary.
