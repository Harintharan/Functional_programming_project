<div align="center">

# 💰 Immutable Budget Tracker

### A Functional Finance Tool Built with Haskell

[![Haskell](https://img.shields.io/badge/Haskell-5D4F85?style=for-the-badge&logo=haskell&logoColor=white)](https://www.haskell.org/)
[![GHC](https://img.shields.io/badge/GHC-9.0%2B-blue?style=for-the-badge)](https://www.haskell.org/ghc/)

**An elegant console-based budget tracker demonstrating functional programming principles through pure functions, algebraic data types, and immutable state management.**

[Features](#-features) •
[Quick Start](#-quick-start) •
[Documentation](#-documentation) •
[Architecture](#-architecture)

</div>

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Quick Start](#-quick-start)
- [Installation](#-installation)
- [Usage](#-usage)
- [Project Structure](#-project-structure)
- [Architecture](#-architecture)
- [Functional Programming Highlights](#-functional-programming-highlights)
- [Authors](#-authors)

---

## 🎯 Overview

The **Immutable Budget Tracker** is a sophisticated financial management application built entirely in Haskell, showcasing the power and elegance of functional programming. This project demonstrates how pure functions, algebraic data types, and immutable state can create robust, maintainable, and performant software.

Unlike traditional imperative budget trackers, this application leverages Haskell's type system and functional paradigms to ensure correctness, enable parallel processing, and maintain clean separation of concerns between pure logic and IO operations.

### Why Haskell for Budget Tracking?

- **Type Safety**: Algebraic data types eliminate invalid states at compile-time
- **Immutability**: Transaction data cannot be accidentally modified
- **Parallelism**: Pure functions enable safe concurrent computation without locks
- **Composability**: Small, reusable functions combine to create complex behavior
- **Correctness**: Strong typing and purity guarantee consistent results

---

## ✨ Features

### Core Functionality
- 📊 **Transaction Management**: Load from CSV or enter transactions interactively
- 💵 **Multi-Category Tracking**: 7 predefined categories (Food, Rent, Transport, Utilities, Shopping, Entertainment, Other)
- 📈 **Budget Planning**: Set monthly and per-category spending limits
- 🎯 **Smart Analysis**: Automatic detection of overspending and budget violations
- 💡 **Intelligent Recommendations**: Smart suggestions based on spending patterns
- 📉 **Savings Rate Calculation**: Track financial health with detailed metrics

### Technical Features
- ⚡ **Parallel Processing**: Multi-core computation using `Control.Parallel.Strategies`
- 🔒 **Immutable State**: Functional recursion ensures data integrity
- 🎨 **Clean Architecture**: Clear separation between IO and pure functions
- 📝 **Type-Safe Parsing**: Robust CSV parsing with error handling
- 🧪 **Pure Functions**: All business logic is referentially transparent

---

## 🚀 Quick Start

### Prerequisites

Ensure you have the following installed:
- **GHC** (Glasgow Haskell Compiler) version 9.0 or higher
- **Cabal** build tool (comes with GHC Platform)

### One-Command Setup

```bash
# Build and run
cabal v2-build && cabal v2-run budget-tracker
```

That's it! The application will start and present you with an interactive menu.

---

## 📦 Installation

### Using Cabal (Recommended)

```bash
# 1. Navigate to project directory
cd Functional_programming_project

# 2. Update package index
cabal update

# 3. Build the project
cabal v2-build

# 4. Run the application
cabal v2-run budget-tracker
```

### Using Stack

```bash
# 1. Initialize Stack (if not already configured)
stack init

# 2. Build with Stack
stack build

# 3. Run the application
stack run
```

### Build Options

The application is compiled with optimizations for parallel execution:
- **`-threaded`**: Enables multi-threaded runtime
- **`-rtsopts`**: Allows runtime system options
- **`-with-rtsopts=-N`**: Uses all available CPU cores

To run with custom core allocation:
```bash
cabal v2-run budget-tracker -- +RTS -N4 -RTS  # Use 4 cores
```

---

## 📖 Usage

### Interactive Mode

1. **Start the application**:
   ```bash
   cabal v2-run budget-tracker
   ```

2. **Main Menu Options**:
   ```
   ==== Menu ====
   1) Load transactions from CSV
   2) Enter transactions interactively
   3) Define / update budget plan
   4) Show summary & recommendations
   5) Exit
   ```

3. **Load Sample Data**:
   - Choose option `1`
   - Enter: `sample-transactions.csv`

4. **Set Budget Limits**:
   - Choose option `3`
   - Follow prompts to set monthly and category limits

5. **View Analysis**:
   - Choose option `4`
   - Review your financial summary and recommendations

### CSV File Format

Create a CSV file with the following structure:

```csv
type,category,amount,description
income,other,5000,Monthly Salary
expense,rent,1200,Apartment Rent
expense,food,450,Groceries
expense,transport,120,Bus Pass
expense,utilities,200,Electricity Bill
expense,entertainment,150,Movie Night
```

**Fields**:
- `type`: Either `income` or `expense`
- `category`: One of: `food`, `rent`, `transport`, `utilities`, `shopping`, `entertainment`, `other`
- `amount`: Numeric value (positive)
- `description`: Free text note

---

## 📁 Project Structure

```
Functional_programming_project/
├── app/
│   └── Main.hs                 # Application entry point & main loop
├── src/
│   ├── DataTypes.hs            # Algebraic data types & type definitions
│   ├── Processing.hs           # Pure business logic & calculations
│   ├── IOHandler.hs            # Input/output & side effects
│   └── Utils.hs                # Utility functions & formatters
├── sample-transactions.csv     # Example transaction data
├── immutable-budget-tracker.cabal  # Build configuration
└── README.md                   # This file
```

### Module Responsibilities

| Module | Purpose | Key Functions |
|--------|---------|---------------|
| `DataTypes` | Type definitions | `Transaction`, `BudgetPlan`, `Summary` |
| `Processing` | Pure calculations | `totalIncome`, `categoryTotalsList`, `recommendations` |
| `IOHandler` | IO operations | `loadCSV`, `parseLine`, `printSummary` |
| `Utils` | Helpers | `formatMoney`, `formatPercent` |
| `Main` | Application flow | `mainLoop`, `handleChoice` |

---

## 🏗️ Architecture

### Design Principles

The application follows **functional core, imperative shell** architecture:

```
┌─────────────────────────────────────┐
│         IO Shell (IOHandler)        │
│  • CSV parsing                      │
│  • User input/output                │
│  • Terminal interactions            │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│    Functional Core (Processing)     │
│  • Pure calculations                │
│  • Business logic                   │
│  • Parallel computations            │
│  • No side effects                  │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│      Data Layer (DataTypes)         │
│  • Algebraic data types             │
│  • Type-safe definitions            │
│  • Domain models                    │
└─────────────────────────────────────┘
```

### State Management

The application uses **immutable state threading** through recursion:

```haskell
mainLoop :: [Transaction] -> Maybe BudgetPlan -> IO ()
mainLoop transactions budgetPlan = do
    -- Display menu & get user choice
    choice <- getUserChoice
    
    -- Pattern match on choice
    case choice of
        LoadCSV -> do
            newTxs <- loadTransactionsFromFile
            mainLoop newTxs budgetPlan  -- Recurse with new state
        
        SetBudget -> do
            newPlan <- defineBudgetPlan
            mainLoop transactions (Just newPlan)  -- Recurse with new plan
```

**No mutable variables** – state changes create new recursive calls.

---

## 🎓 Functional Programming Highlights

### 1. Algebraic Data Types (ADTs)

```haskell
-- Sum type for transaction categories
data Category
    = Food | Rent | Transport | Utilities 
    | Shopping | Entertainment | Other
    deriving (Show, Eq, Ord, Enum, Bounded)

-- Product type combining multiple fields
data Transaction = Transaction
    { txType   :: TxType
    , category :: Category
    , amount   :: Double
    , note     :: String
    } deriving (Show, Eq)
```

**Benefits**: Impossible to create invalid categories or malformed transactions.

### 2. Pure Functions & Higher-Order Functions

```haskell
-- Pure function: no side effects, deterministic
totalIncome :: [Transaction] -> Double
totalIncome = foldr addIncome 0.0
  where
    addIncome (Transaction Income _ amt _) acc = amt + acc
    addIncome _ acc = acc

-- Higher-order function: takes function as parameter
categoryTotal :: Category -> [Transaction] -> Double
categoryTotal cat = foldr (matchAndAdd cat) 0.0
```

**Benefits**: Easy to test, reason about, and compose.

### 3. Parallel Processing

```haskell
-- Compute all category totals in parallel
categoryTotalsList :: [Transaction] -> [(Category, Double)]
categoryTotalsList txs = 
    parMap rdeepseq (\c -> (c, categoryTotal c txs)) allCategories
```

**How it works**:
- `parMap` evaluates list elements in parallel
- `rdeepseq` forces complete evaluation (avoids thunks)
- Each category calculation runs on separate CPU core
- No race conditions – functions are pure!

### 4. Immutable State Threading

```haskell
-- State flows through function calls, never mutated
mainLoop :: [Transaction] -> Maybe BudgetPlan -> IO ()
mainLoop txs plan = do
    choice <- getInput
    case choice of
        AddTransaction -> do
            newTx <- readTransaction
            mainLoop (newTx : txs) plan  -- New list, old unchanged
```

**Benefits**: 
- No unexpected side effects
- Easy to trace data flow
- Undo/redo would be trivial to implement

### 5. Separation of Pure & Impure Code

| Pure (Processing) | Impure (IOHandler) |
|-------------------|-------------------|
| `totalIncome` | `loadCSV` |
| `categoryTotal` | `printSummary` |
| `overspentCategories` | `getUserInput` |
| `recommendations` | `writeToFile` |

**Benefits**: Pure functions are testable without mocking IO.


---

## 👥 Authors

**EC8206 Functional Programming Project**  

- **Harintharan N.**    - EG/2020/4355
- **Ahamadh F.S.T.F.**  - EG/2020/3806
- **Thayanan T.**       - EG/2020/4237
- **Vithusan B.**       - EG/2020/4256

**Repository**: [Functional_programming_project](https://github.com/Harintharan/Functional_programming_project)

---


## 📊 Project Statistics

- **Language**: Haskell
- **Build Tool**: Cabal
- **GHC Version**: 9.0+
- **Dependencies**: `base`, `parallel`, `deepseq`
- **Modules**: 5 (Main + 4 library modules)

---

<div align="center">

**Built with ❤️ using Haskell for Academic Excellence**

[⬆ Back to Top](#-immutable-budget-tracker)

</div>
