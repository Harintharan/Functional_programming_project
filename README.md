# Immutable Budget Tracker – A Functional Finance Tool in Haskell

Console-based budget tracker that highlights algebraic data types, pure functions, recursion, and clean IO separation.

## Build & Run (Cabal)
1) Ensure GHC 9+ and Cabal are installed.  
2) From the project root run:
```
cabal v2-build
cabal v2-run budget-tracker
```
The executable uses `app/Main.hs` with sources in `src/`.

**Note:** The application is compiled with `-threaded` and `-rtsopts` flags, enabling parallel execution across multiple CPU cores. The runtime automatically distributes parallel computations using the `-N` flag (uses all available cores).

### Stack (optional)
If you prefer Stack, a simple `stack.yaml` with an LTS resolver that matches your GHC version will work; point `packages` to `.` and run `stack run`.

## Usage Flow
1) Start the app.  
2) Load CSV transactions (e.g., `sample-transactions.csv`) or enter them interactively.  
3) Define monthly and per-category limits.  
4) View the summary & recommendations.  
5) Repeat actions; program state is threaded immutably via recursion.

## Example CSV
```
income,other,5000,Salary
expense,rent,1200,Room rent
expense,food,450,Groceries
expense,transport,120,Bus pass
expense,utilities,200,Electricity
expense,entertainment,150,Movies
```

## Example Output
```
==== Budget Summary ====
Total Income  : 5000.00
Total Expense : 2120.00
Net Savings   : 2880.00 (57.60%)

Category Breakdown (expenses):
  Rent: 1200.00
  Food: 450.00
  Transport: 120.00
  Utilities: 200.00
  Shopping: 0.00
  Entertainment: 150.00
  Other: 0.00

Overspent Categories:
  None

Recommendations:
- Savings rate is healthy (57.60%). Keep it up!
- Category Rent is 56.60% of expenses. Diversify or reduce it.
```

## Functional Programming Highlights
- **ADTs (Algebraic Data Types)**: `Category`, `TxType`, `Transaction`, `BudgetPlan`, `Summary` (`src/DataTypes.hs`)
- **Pure folds/recursion**: totals, breakdowns, and limits (`src/Processing.hs`)
- **Higher-order functions**: `map`, `foldr`, `filter` for parsing and aggregation
- **IO separation**: parsing/printing lives in `IOHandler`; numeric logic is pure
- **Immutable state threading**: `mainLoop :: [Transaction] -> Maybe BudgetPlan -> IO ()` recurses with updated state
- **Parallel processing**: Category totals computed in parallel using `parMap` for improved performance
  - `categoryTotalsList` uses `parMap rdeepseq` to compute all 7 category totals concurrently
  - Income/expense aggregations evaluated with parallel strategies
  - Built with `-threaded` and `-rtsopts` flags for multi-core execution

### Parallel Processing Example
```haskell
-- Each category total computed in parallel across multiple cores
categoryTotalsList :: [Transaction] -> [(Category, Double)]
categoryTotalsList txs = parMap rdeepseq (\c -> (c, categoryTotal c txs)) allCategories
```
This demonstrates how FP enables safe parallelism through pure functions—no locks or race conditions needed!
