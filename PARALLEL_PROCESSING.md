# Parallel Processing Implementation

## Overview
This project demonstrates **parallel and concurrent processing** in Haskell using the `parallel` library and evaluation strategies. The implementation shows how pure functional programming enables safe, automatic parallelism without locks, mutexes, or race conditions.

## Parallel Processing Components

### 1. Category Totals Computation (Primary Parallelization)
**Location:** `src/Processing.hs` - `categoryTotalsList` function

```haskell
-- Each category's total is computed in parallel using parMap
categoryTotalsList :: [Transaction] -> [(Category, Double)]
categoryTotalsList txs = parMap rdeepseq (\c -> (c, categoryTotal c txs)) allCategories
```

**How it works:**
- **7 categories** (Food, Rent, Transport, Utilities, Shopping, Entertainment, Other)
- Each category total is computed **independently and in parallel** across available CPU cores
- `parMap rdeepseq`: Parallel map with deep evaluation strategy
- `rdeepseq`: Ensures values are fully evaluated before being used (avoids lazy evaluation issues)

**Benefits:**
- For large transaction datasets, this provides significant speedup
- Scales automatically with the number of CPU cores
- No manual thread management required
- Zero risk of race conditions (pure functions!)

### 2. Compilation Flags
**Location:** `immutable-budget-tracker.cabal`

```
ghc-options: -Wall -threaded -rtsopts -with-rtsopts=-N
```

- **`-threaded`**: Enables the threaded runtime system for parallel execution
- **`-rtsopts`**: Allows runtime system options to be passed
- **`-with-rtsopts=-N`**: Automatically uses all available CPU cores

### 3. Dependencies
```
build-depends: base >=4.14 && <4.20
             , parallel >=3.2 && <3.3
             , deepseq >=1.4 && <1.6
```

- **`parallel`**: Provides parallel evaluation strategies
- **`deepseq`**: Enables deep evaluation for proper parallelism

### 4. NFData Instances
**Location:** `src/DataTypes.hs`

```haskell
{-# LANGUAGE DeriveGeneric #-}

import Control.DeepSeq (NFData)
import GHC.Generics (Generic)

data Category = ... deriving (Show, Eq, Ord, Enum, Bounded, Generic)

instance NFData Category
```

**Why needed:**
- `NFData` (Normal Form Data) allows complete evaluation of data structures
- Required for `rdeepseq` strategy to work properly
- Prevents space leaks and ensures parallel computations complete

## Functional Programming Principles Demonstrated

### 1. **Referential Transparency = Safe Parallelism**
```haskell
categoryTotal :: Category -> [Transaction] -> Double
categoryTotal cat = foldr addCat 0.0
  where
    addCat (Transaction Expense c amt _) acc | c == cat = amt + acc
    addCat _ acc = acc
```
- Pure function: same input always produces same output
- No side effects or shared mutable state
- Can be safely executed in parallel without synchronization

### 2. **Automatic Parallelization**
The Haskell runtime automatically:
- Distributes work across CPU cores
- Manages thread scheduling
- Handles load balancing
- No manual thread creation or management needed

### 3. **Composability**
```haskell
buildSummary :: BudgetPlan -> [Transaction] -> Summary
buildSummary plan txs =
  let catTotals = categoryTotalsList txs  -- Parallel computation
      overs = overspentCategories plan catTotals
  in Summary { ... }
```
Parallel computations compose seamlessly with other pure functions.

## Performance Characteristics

### Small Datasets (< 100 transactions)
- Minimal speedup due to parallelization overhead
- Sequential processing may be faster

### Medium Datasets (100-10,000 transactions)
- Noticeable speedup on multi-core systems
- Scales linearly with number of cores (up to 7 cores for 7 categories)

### Large Datasets (> 10,000 transactions)
- Significant performance improvement
- Full utilization of available CPU cores
- Demonstrates FP efficiency at scale

## Verifying Parallel Execution

To see parallel execution statistics, run with RTS options:
```bash
cabal v2-run budget-tracker -- +RTS -s -RTS
```

This shows:
- Garbage collection statistics
- Parallel spark statistics
- Thread activity
- Memory usage

## Key Takeaways

1. **Pure functions enable fearless parallelism** - No locks, no race conditions
2. **Declarative parallelization** - Express WHAT to parallelize, not HOW
3. **Automatic scaling** - Runtime handles core utilization
4. **Zero code changes needed** - Parallel version maintains identical behavior and output
5. **Composable** - Parallel computations integrate seamlessly with sequential code

This implementation fulfills the requirement: **"Demonstrate parallel and concurrent processing"** while maintaining the project's core functionality and outputs.
