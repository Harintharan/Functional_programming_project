module IOHandler
  ( readTransactionsFromCSV
  , readBudgetPlanInteractive
  , readTransactionsInteractive
  , printSummaryReport
  ) where

import DataTypes
import Processing (savingsRate, recommendations)
import Utils
import System.IO (hFlush, stdout)
import Control.Exception (catch, IOException)

readTransactionsFromCSV :: FilePath -> IO [Transaction]
readTransactionsFromCSV path = do
  result <- catch (Just <$> readFile path) handleError
  case result of
    Nothing -> do
      putStrLn $ "\n✗ Error: Could not read file '" ++ path ++ "'"
      putStrLn "  Please check the file path and try again."
      pure []
    Just content -> do
      let parsed = parseLines (lines content)
      if null parsed && not (null content)
        then do
          putStrLn "\n⚠ Warning: No valid transactions found in file."
          putStrLn "  Check CSV format: type,category,amount,description"
          pure []
        else do
          putStrLn $ "\n✓ Successfully loaded " ++ show (length parsed) ++ " transaction(s)"
          showTransactionSummary parsed
          pure parsed
  where
    handleError :: IOException -> IO (Maybe String)
    handleError _ = pure Nothing

    showTransactionSummary :: [Transaction] -> IO ()
    showTransactionSummary txs = do
      let incomes = length [t | t <- txs, txType t == Income]
      let expenses = length [t | t <- txs, txType t == Expense]
      putStrLn $ "  - Income entries: " ++ show incomes
      putStrLn $ "  - Expense entries: " ++ show expenses

parseLines :: [String] -> [Transaction]
parseLines = foldr parseOne []
  where
    parseOne :: String -> [Transaction] -> [Transaction]
    parseOne line acc
      -- Skip empty lines and comment lines starting with #
      | null (filter (not . isSpace) line) = acc
      | not (null line) && head line == '#' = acc
      | otherwise = case wordsWhen (== ',') line of
          [tStr, cStr, aStr, noteStr] ->
            case (parseTxType tStr, parseCategory cStr, safeReadDouble aStr) of
              (Just tt, Just cat, Just amt) | amt >= 0 -> 
                Transaction tt cat amt noteStr : acc
              (Just _, Just _, Just amt) | amt < 0 -> acc  -- Skip negative amounts
              _ -> acc  -- Skip invalid entries
          _ -> acc  -- Skip malformed lines
    
    isSpace :: Char -> Bool
    isSpace c = c == ' ' || c == '\t' || c == '\n' || c == '\r'

readBudgetPlanInteractive :: IO BudgetPlan
readBudgetPlanInteractive = do
  putStrLn "\n╔═══════════════════════════════════════╗"
  putStrLn "║     BUDGET PLAN CONFIGURATION         ║"
  putStrLn "╚═══════════════════════════════════════╝"
  monthly <- promptDouble "\nEnter your monthly expense limit: $"
  putStrLn "\nNow set limits for individual categories."
  putStrLn "(Type 'y' to set a limit, or 'n' to skip)\n"
  perCat <- mapM askCatLimit allCategories
  let limits = foldr collect [] perCat
  let numLimits = length limits
  putStrLn "\n✓ Budget plan configured successfully!"
  putStrLn $ "  - Monthly limit: $" ++ show monthly
  putStrLn $ "  - Category limits set: " ++ show numLimits ++ " out of " ++ show (length allCategories)
  pure (BudgetPlan monthly limits)
  where
    askCatLimit :: Category -> IO (Maybe (Category, Double))
    askCatLimit cat = do
      putStr ("  " ++ show cat ++ " - Set limit? (y/n): ")
      hFlush stdout
      ans <- getLine
      case map toLowerSafe ans of
        "y" -> do
          lim <- promptDouble ("    Enter limit for " ++ show cat ++ ": $")
          pure (Just (cat, lim))
        "n" -> pure Nothing
        _ -> do
          putStrLn "    Invalid input. Please enter 'y' or 'n'."
          askCatLimit cat

    collect :: Maybe (Category, Double) -> [(Category, Double)] -> [(Category, Double)]
    collect (Just x) acc = x : acc
    collect Nothing acc  = acc

    toLowerSafe :: Char -> Char
    toLowerSafe c
      | 'A' <= c && c <= 'Z' = toEnum (fromEnum c + 32)
      | otherwise = c

readTransactionsInteractive :: IO [Transaction]
readTransactionsInteractive = do
  putStrLn "\nEnter your transactions one by one."
  putStrLn "Type 'done' when finished.\n"
  loop []
  where
    loop :: [Transaction] -> IO [Transaction]
    loop acc = do
      putStrLn "\n─────────────────────────────────────────────────────"
      putStrLn "Select transaction type:"
      putStrLn "  1) Income"
      putStrLn "  2) Expense"
      putStrLn "  0) Done (finish entering transactions)"
      putStr "\nYour choice: "
      hFlush stdout
      choice <- getLine
      case choice of
        "0" -> do
          putStrLn $ "\n✓ Finished entering transactions. Total: " ++ show (length acc)
          pure (reverse acc)
        "1" -> do
          cat <- promptCategoryNumbered
          amt <- promptDouble "  Amount: $"
          putStr "  Description/Note: "
          hFlush stdout
          noteStr <- getLine
          let tx = Transaction Income cat amt noteStr
          putStrLn "  ✓ Transaction recorded!"
          loop (tx : acc)
        "2" -> do
          cat <- promptCategoryNumbered
          amt <- promptDouble "  Amount: $"
          putStr "  Description/Note: "
          hFlush stdout
          noteStr <- getLine
          let tx = Transaction Expense cat amt noteStr
          putStrLn "  ✓ Transaction recorded!"
          loop (tx : acc)
        _ -> do
          putStrLn "  ✗ Invalid choice. Please enter 0, 1, or 2."
          loop acc

promptCategoryNumbered :: IO Category
promptCategoryNumbered = do
  putStrLn "\n  Select category:"
  putStrLn "    [1] Food  [2] Rent  [3] Transport  [4] Utilities  [5] Shopping  [6] Entertainment  [7] Other"
  putStr "\n  Your choice (1-7): "
  hFlush stdout
  choice <- getLine
  case choice of
    "1" -> pure Food
    "2" -> pure Rent
    "3" -> pure Transport
    "4" -> pure Utilities
    "5" -> pure Shopping
    "6" -> pure Entertainment
    "7" -> pure Other
    _ -> do
      putStrLn "  ✗ Invalid choice. Please enter a number between 1 and 7."
      promptCategoryNumbered

promptDouble :: String -> IO Double
promptDouble msg = do
  putStr msg
  hFlush stdout
  s <- getLine
  case safeReadDouble s of
    Just d | d >= 0 -> pure d  -- Accept only non-negative amounts
    Just _ -> do
      putStrLn "Error: Amount must be positive or zero."
      promptDouble msg
    Nothing -> do
      putStrLn "Error: Invalid number format. Please enter a valid number."
      promptDouble msg

printSummaryReport :: Summary -> IO ()
printSummaryReport summary = do
  putStrLn "\n╔═══════════════════════════════════════════════════════╗"
  putStrLn "║              📊 BUDGET SUMMARY REPORT 📊              ║"
  putStrLn "╚═══════════════════════════════════════════════════════╝\n"
  putStrLn "💰 Financial Overview:"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn $ "  Total Income     : $" ++ formatMoney (totalIncome summary)
  putStrLn $ "  Total Expenses   : $" ++ formatMoney (totalExpense summary)
  putStrLn $ "  Net Savings      : $" ++ formatMoney (netSavings summary)
                ++ " (" ++ formatPercent (savingsRate summary) ++ ")"
  putStrLn "\n📈 Category Breakdown (Expenses):"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  mapM_ printCat (categoryTotals summary)
  putStrLn "\n⚠️  Budget Alert:"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  if null (overspentCats summary)
     then putStrLn "  ✓ No overspending detected. Great job!"
     else do
       putStrLn "  ✗ Categories exceeding budget:"
       mapM_ printOver (overspentCats summary)
  putStrLn "\n💡 Smart Recommendations:"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  mapM_ (\r -> putStrLn ("  • " ++ r)) (recommendations summary)
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
  where
    printCat :: (Category, Double) -> IO ()
    printCat (cat, amt) =
      let catStr = show cat
          padding = replicate (15 - length catStr) ' '
      in putStrLn $ "  " ++ catStr ++ padding ++ ": $" ++ formatMoney amt

    printOver :: (Category, Double) -> IO ()
    printOver (cat, amt) =
      putStrLn $ "    • " ++ show cat ++ " - Exceeded by $" ++ formatMoney amt
