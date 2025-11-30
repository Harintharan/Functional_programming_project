# Immutable Budget Tracker - Complete User Guide

A functional Haskell application demonstrating algebraic data types, pure functions, and immutable state management for personal budget tracking.

## 🚀 Quick Start Guide

### Prerequisites
- GHC (Glasgow Haskell Compiler) 9.0+
- Cabal build tool
- Windows PowerShell (or terminal of choice)

### Installation & Setup
1. Clone or download this project
2. Open PowerShell and navigate to the project directory
3. Build the project:
   ```powershell
   cabal v2-build
   ```
4. Run the application:
   ```powershell
   cabal v2-run budget-tracker
   ```

## 📋 Complete Step-by-Step Tutorial

### Step 1: Start the Application
```powershell
# Navigate to project directory
cd "path\to\functinal_programming_miniproject"

# Build and run
cabal v2-build
cabal v2-run budget-tracker
```

You'll see this menu:
```
Immutable Budget Tracker - Haskell

==== Menu ====
1) Load transactions from CSV
2) Enter transactions interactively
3) Define / update budget plan
4) Show summary & recommendations
5) Exit
Choose: 
```

### Step 2: Load Sample Data
**Type:** `1`
**When prompted for CSV path, type:** `demo-transactions.csv`

Expected output:
```
Loaded 6 transactions.
```

### Step 3: Set Up Your Budget Plan
**Type:** `3`

Follow this sequence:
```
Monthly overall expense limit: 4000
Set limit for Food (y/n)? y
Limit for Food: 600
Set limit for Rent (y/n)? y
Limit for Rent: 1300
Set limit for Transport (y/n)? y
Limit for Transport: 200
Set limit for Utilities (y/n)? y
Limit for Utilities: 250
Set limit for Shopping (y/n)? n
Set limit for Entertainment (y/n)? y
Limit for Entertainment: 200
Set limit for Other (y/n)? n
```

### Step 4: View Budget Analysis
**Type:** `4`

You'll see a complete financial summary:
```
==== Budget Summary ====
Total Income  : 5000.00
Total Expense : 2120.00
Net Savings   : 2880.00 (57.60%)

Category Breakdown (expenses):
  Food: 450.00
  Rent: 1200.00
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

### Step 5: Add Manual Transactions (Optional)
**Type:** `2`

Follow the prompts:
```
Enter transactions; type 'done' to finish.
Type (income/expense or done): expense
Category (food/rent/transport/utilities/shopping/entertainment/other): food
Amount: 50
Note: Coffee shop
Type (income/expense or done): done
```

### Step 6: Exit
**Type:** `5`

## 📄 CSV File Format

Create your own CSV files with this format:
```csv
income,other,5000,Monthly Salary
expense,rent,1200,Room rent
expense,food,450,Groceries
expense,transport,120,Bus pass
expense,utilities,200,Electricity bill
expense,entertainment,150,Movies and dining
```

### CSV Structure:
- **Column 1:** Transaction type (`income` or `expense`)
- **Column 2:** Category (`food`, `rent`, `transport`, `utilities`, `shopping`, `entertainment`, `other`)
- **Column 3:** Amount (decimal number)
- **Column 4:** Description/Note

## 🎯 Application Features

### Menu Options Explained:

1. **Load transactions from CSV**
   - Imports financial data from CSV files
   - Supports multiple file loads (cumulative)
   - Validates data format automatically

2. **Enter transactions interactively**
   - Add transactions manually through prompts
   - Real-time validation
   - Supports both income and expenses

3. **Define/update budget plan**
   - Set monthly expense limits
   - Configure per-category spending limits
   - Flexible budget configuration

4. **Show summary & recommendations**
   - Complete financial overview
   - Automated spending analysis
   - Personalized recommendations
   - Overspending alerts

5. **Exit**
   - Safely close the application

## 💡 Usage Tips

### Best Practices:
1. **Always load transactions first** before viewing analysis
2. **Set realistic budget limits** based on your income
3. **Use descriptive notes** for better transaction tracking
4. **Review recommendations** to improve financial health

### Sample Workflow:
1. Load your monthly transactions (`1` → CSV file)
2. Set up budget plan (`3` → set limits)
3. View analysis (`4` → see results)
4. Add any missing transactions (`2` → manual entry)
5. Review updated analysis (`4` → final check)

## 🔧 Functional Programming Concepts Demonstrated

This application showcases:

- **Algebraic Data Types (ADTs):** `Transaction`, `Category`, `BudgetPlan`, `Summary`
- **Pure Functions:** All calculation logic is side-effect free
- **Immutable State:** Data flows through functions without mutation
- **Higher-order Functions:** `map`, `foldr`, `filter` for data processing
- **Recursive Program Flow:** Menu system using tail recursion
- **Clean IO Separation:** File operations separate from business logic

## 📊 Sample Output Analysis

The application provides comprehensive financial insights:

### Income Analysis:
- Total income tracking
- Income source categorization

### Expense Analysis:
- Category-wise breakdown
- Spending pattern identification
- Budget vs. actual comparisons

### Savings Analysis:
- Net savings calculation
- Savings rate percentage
- Financial health assessment

### Recommendations:
- Overspending alerts
- Savings rate guidance
- Category balance suggestions

## 🛠️ Troubleshooting

### Common Issues:

**Build Errors:**
```powershell
# Clean and rebuild
cabal v2-clean
cabal v2-build
```

**File Not Found:**
- Ensure CSV files are in the project directory
- Use relative paths: `demo-transactions.csv`
- Check file format and encoding

**Invalid Input:**
- Follow exact format for CSV files
- Use lowercase for transaction types and categories
- Ensure numeric amounts are valid decimals

**Empty Analysis:**
- Load transactions before viewing summary
- Verify CSV data was imported correctly
- Check that file contains valid transaction data

## 📁 Project Structure

```
functinal_programming_miniproject/
├── app/
│   └── Main.hs              # Application entry point
├── src/
│   ├── DataTypes.hs         # Core data structures
│   ├── IOHandler.hs         # Input/output operations
│   ├── Processing.hs        # Business logic & calculations
│   └── Utils.hs            # Utility functions
├── demo-transactions.csv    # Sample transaction data
├── sample-transactions.csv  # Original sample data
└── immutable-budget-tracker.cabal  # Build configuration
```

## 🎓 Educational Value

This project demonstrates key functional programming principles:

1. **Type Safety:** Strong typing prevents runtime errors
2. **Immutability:** Data cannot be modified after creation
3. **Pure Functions:** Predictable, testable computation
4. **Composability:** Functions combine to create complex behavior
5. **Separation of Concerns:** Clean architecture with distinct modules

Perfect for learning Haskell and functional programming concepts in a practical, real-world context!

---

**Ready to start?** Run `cabal v2-run budget-tracker` and follow the steps above!