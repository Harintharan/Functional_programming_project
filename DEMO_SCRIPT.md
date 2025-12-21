# Video Demonstration Script (5-10 minutes)

## Setup Before Recording
1. Open VSCode with the project loaded
2. Have `sample-transactions.csv` ready and visible
3. Open a terminal window for running the app
4. Have a terminal ready for cabal repl to show pure functions
5. Have these files open in tabs: `DataTypes.hs`, `Processing.hs`, `Main.hs`

---

## Part 1: Introduction (30 seconds)

**[Screen: Show project structure in VSCode]**

**Say:**
> "Hello! Today I'm demonstrating our Immutable Budget Tracker built in Haskell. This project showcases functional programming principles including purity, immutability, recursion, and parallel processing. The application tracks income and expenses, analyzes spending patterns, and provides budget recommendations."

**[Show file structure]**
- Main.hs - Entry point
- DataTypes.hs - ADTs
- Processing.hs - Pure business logic
- IOHandler.hs - IO operations
- Utils.hs - Helper functions

---

## Part 2: Algebraic Data Types - Immutability (1 minute)

**[Open DataTypes.hs]**

**Say:**
> "First, let's look at our data types. These are immutable by design - once created, they cannot be changed."

**[Highlight Category]**
```haskell
data Category = Food | Rent | Transport | Utilities | Shopping | Entertainment | Other
```

**Say:**
> "Our Category type uses sum types - a value is exactly one of these options. This eliminates invalid states at compile time."

**[Highlight Transaction]**
```haskell
data Transaction = Transaction
    { txType   :: TxType
    , category :: Category
    , amount   :: Double
    , note     :: String
    }
```

**Say:**
> "Transaction is a product type with four immutable fields. Once created, these values never change - making the code safer and easier to reason about."

---

## Part 3: Pure Functions - Show in REPL (2 minutes)

**[Open terminal]**

**Say:**
> "Let me demonstrate pure functions in the Haskell REPL. Pure functions always return the same output for the same input, with no side effects."
 
**Type in terminal:**
```bash
cabal repl
```

**Then import the modules (cabal repl loads them but doesn't import):**
```haskell
import DataTypes
import qualified Processing as P
```

**Create sample data:**
```haskell
let tx1 = Transaction Expense Food 100.0 "Groceries"
let tx2 = Transaction Expense Rent 1200.0 "Monthly rent"
let tx3 = Transaction Income Other 3000.0 "Salary"
let txList = [tx1, tx2, tx3]
```

**Test pure functions:**
```haskell
-- Always returns same result - pure!
P.totalExpense txList
-- Output: 1300.0

P.totalIncome txList
-- Output: 3000.0

-- Call again - same result, guaranteed!
P.totalExpense txList
-- Output: 1300.0 (exactly the same)

-- Category specific total
P.categoryTotal Food txList
-- Output: 100.0
```

**Say:**
> "Notice these functions are completely predictable. No matter how many times we call them, we get the exact same result. There's no hidden state, no database calls, no random behavior. This is referential transparency - the foundation of reliability in functional programming."

**Show immutability:**
```haskell
let txList2 = txList  -- Not a copy, just references the same list
P.totalExpense txList2
-- Still 1300.0

-- The original list cannot be modified - it's immutable!
```

---

## Part 4: Recursion Instead of Loops (1.5 minutes)

**[Open Processing.hs in the editor, scroll to and highlight totalIncome function]**

**Say:**
> "FP uses recursion instead of mutable loops. Here's our income calculation using foldr - a higher-order recursive function."

**[Show the code in the editor - don't type this in REPL]:**
```haskell
totalIncome :: [Transaction] -> Double
totalIncome = foldr addIncome 0.0
  where
    addIncome :: Transaction -> Double -> Double
    addIncome (Transaction Income _ amt _) acc = amt + acc
    addIncome _ acc = acc
```

**Say:**
> "This is safer than imperative loops because:
> 1. No mutable counter variable
> 2. No index-out-of-bounds errors
> 3. No accidentally modifying the list while iterating
> 4. The list remains unchanged - immutability guaranteed"

**[Scroll down in Processing.hs to show categoryTotalsList function]**

**[Show the code in the editor - don't type this in REPL]:**
```haskell
categoryTotalsList :: [Transaction] -> [(Category, Double)]
categoryTotalsList txs = parMap rdeepseq (\c -> (c, categoryTotal c txs)) allCategories
```

**Say:**
> "We use map - another recursive operation - to transform each category into its total. And because these are pure functions with no side effects, we can safely parallelize them with parMap. The GHC runtime automatically distributes this across CPU cores - no manual thread management needed!"

---

## Part 5: Live Application Demo (3 minutes)

**[Open terminal, run the application]**

**Say:**
> "Now let's see the complete input-computation-output pipeline in action."

```bash
cabal v2-run budget-tracker
```

### Step 1: Load CSV Data
**Say:**
> "First, I'll load transactions from a CSV file. Notice the IO is completely separated from pure logic."

**Choose option 1**
```
1
sample-transactions.csv
```

**Say:**
> "The IOHandler reads the file, parses it, and creates immutable Transaction values. Once loaded, these cannot be modified - we can only create new ones."

### Step 2: Define Budget Plan
**Say:**
> "Now let's define budget limits. Again, this creates an immutable BudgetPlan value."

**Choose option 3**
```
3
5000        # Monthly limit
y
600         # Food limit
y
1500        # Rent limit
n           # Transport
y
300         # Utilities
n           # Shopping
y
200         # Entertainment
n           # Other
```

**Say:**
> "Each answer creates part of our immutable plan. No variables are being reassigned."

### Step 3: View Summary
**Say:**
> "Now the magic happens - pure computation on immutable data."

**Choose option 4**
```
4
```

**Say:**
> "Watch the output. The buildSummary function:
> 1. Aggregates income and expenses using pure folds
> 2. Computes category totals in parallel
> 3. Checks budget limits
> 4. Generates recommendations
> 
> All without mutating a single variable!"

**[Point to the output]**
- "Total Income/Expense - pure aggregation"
- "Category Breakdown - parallel computation"
- "Overspent Categories - pure comparison logic"
- "Recommendations - pure analysis based on thresholds"

---

## Part 6: Immutable State Threading (1 minute)

**[Open Main.hs, show mainLoop]**

**Say:**
> "Finally, let's see how we manage state without mutation. Here's our main loop:"

```haskell
mainLoop :: [Transaction] -> Maybe BudgetPlan -> IO ()
mainLoop txs mBudget = do
  -- ... menu ...
  case choice of
    "1" -> do
      loaded <- readTransactionsFromCSV path
      let newTxs = txs ++ loaded  -- Create NEW list, don't modify old one
      mainLoop newTxs mBudget     -- Recurse with new state
    "3" -> do
      budget <- readBudgetPlanInteractive
      mainLoop txs (Just budget)  -- Thread new budget through recursion
```

**Say:**
> "Notice we never reassign variables. Instead:
> 1. We create NEW lists with `txs ++ loaded`
> 2. We thread state through RECURSION instead of mutation
> 3. The old state remains unchanged - anyone using it sees consistent data
> 
> This is immutable state threading - we 'update' state by passing new values recursively."

---

## Part 7: Conclusion - Why This Matters (1 minute)

**[Show side-by-side: code and running app]**

**Say:**
> "Let me summarize why functional programming made this safer and simpler:

**PURITY:**
- Functions are predictable - same input always gives same output
- Easy to test - no mocking databases or setting up state
- Easy to debug - no hidden side effects
- Safe to parallelize - no race conditions

**IMMUTABILITY:**
- No unexpected changes to data
- Thread-safe by default
- Time-travel debugging possible
- Can safely share data structures

**RECURSION:**
- No mutable loop counters
- No off-by-one errors
- Naturally expresses list processing
- Enables powerful abstractions like map, fold, filter

**RESULT:**
A budget tracker that's correct by construction, safe for concurrent execution, and easy to reason about. The compiler catches errors, not users."

**[Show one last REPL example]**
```haskell
-- This is impossible in Haskell:
-- txList[0].amount = 999  -- COMPILE ERROR! Immutable!

-- Instead, we create new values:
let tx1Updated = tx1 { amount = 999.0 }
-- tx1 remains unchanged, tx1Updated is a new value
```

---

## Part 8: Closing (30 seconds)

**Say:**
> "This project demonstrates how functional programming principles - purity, immutability, and recursion - create software that's:
> - Easier to understand
> - Safer to modify  
> - Naturally parallel
> - Correct by design
>
> Thank you for watching!"

---

## Quick Tips for Recording:

1. **Pace yourself** - Don't rush through GHCi demonstrations
2. **Show, don't just tell** - Run functions multiple times to prove purity
3. **Highlight contrasts** - Compare to imperative approaches when possible
4. **Keep terminal text large** - Make sure viewers can read
5. **Practice the REPL section** - It's easy to make typos live
6. **Have a backup** - Screenshot outputs in case something goes wrong

## Time Allocation:
- Intro: 0:30
- ADTs: 1:00
- Pure functions (REPL): 2:00
- Recursion: 1:30
- Live demo: 3:00
- State threading: 1:00
- Conclusion: 1:00
- **Total: ~10 minutes**

## Alternative: Shorter 5-Minute Version
If you need to cut time:
- Skip the detailed REPL demonstration
- Focus on live app demo (2 min)
- Quick code walkthrough (2 min)
- Conclusion highlighting 3 key benefits (1 min)
