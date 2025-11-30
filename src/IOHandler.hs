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

readTransactionsFromCSV :: FilePath -> IO [Transaction]
readTransactionsFromCSV path = do
  content <- readFile path
  let ls = lines content
  pure (parseLines ls)

parseLines :: [String] -> [Transaction]
parseLines = foldr parseOne []
  where
    parseOne :: String -> [Transaction] -> [Transaction]
    parseOne line acc =
      case wordsWhen (== ',') line of
        [tStr, cStr, aStr, noteStr] ->
          case (parseTxType tStr, parseCategory cStr, safeReadDouble aStr) of
            (Just tt, Just cat, Just amt) -> Transaction tt cat amt noteStr : acc
            _ -> acc
        _ -> acc

readBudgetPlanInteractive :: IO BudgetPlan
readBudgetPlanInteractive = do
  monthly <- promptDouble "Monthly overall expense limit: "
  perCat <- mapM askCatLimit allCategories
  let limits = foldr collect [] perCat
  pure (BudgetPlan monthly limits)
  where
    askCatLimit :: Category -> IO (Maybe (Category, Double))
    askCatLimit cat = do
      putStr ("Set limit for " ++ show cat ++ " (y/n)? ")
      hFlush stdout
      ans <- getLine
      case ans of
        "y" -> do
          lim <- promptDouble ("Limit for " ++ show cat ++ ": ")
          pure (Just (cat, lim))
        _ -> pure Nothing

    collect :: Maybe (Category, Double) -> [(Category, Double)] -> [(Category, Double)]
    collect (Just x) acc = x : acc
    collect Nothing acc  = acc

readTransactionsInteractive :: IO [Transaction]
readTransactionsInteractive = do
  putStrLn "Enter transactions; type 'done' to finish."
  loop []
  where
    loop :: [Transaction] -> IO [Transaction]
    loop acc = do
      putStr "Type (income/expense or done): "
      hFlush stdout
      tStr <- getLine
      if tStr == "done"
        then pure (reverse acc)
        else do
          case parseTxType tStr of
            Nothing -> do
              putStrLn "Invalid type."
              loop acc
            Just ttype -> do
              cat <- promptCategory
              amt <- promptDouble "Amount: "
              putStr "Note: "
              hFlush stdout
              noteStr <- getLine
              let tx = Transaction ttype cat amt noteStr
              loop (tx : acc)

promptCategory :: IO Category
promptCategory = do
  putStr "Category (food/rent/transport/utilities/shopping/entertainment/other): "
  hFlush stdout
  cStr <- getLine
  case parseCategory cStr of
    Just cat -> pure cat
    Nothing  -> do
      putStrLn "Invalid category."
      promptCategory

promptDouble :: String -> IO Double
promptDouble msg = do
  putStr msg
  hFlush stdout
  s <- getLine
  case safeReadDouble s of
    Just d  -> pure d
    Nothing -> do
      putStrLn "Invalid number."
      promptDouble msg

printSummaryReport :: Summary -> IO ()
printSummaryReport summary = do
  putStrLn "\n==== Budget Summary ===="
  putStrLn $ "Total Income  : " ++ formatMoney (totalIncome summary)
  putStrLn $ "Total Expense : " ++ formatMoney (totalExpense summary)
  putStrLn $ "Net Savings   : " ++ formatMoney (netSavings summary)
                ++ " (" ++ formatPercent (savingsRate summary) ++ ")"
  putStrLn "\nCategory Breakdown (expenses):"
  mapM_ printCat (categoryTotals summary)
  putStrLn "\nOverspent Categories:"
  if null (overspentCats summary)
     then putStrLn "  None"
     else mapM_ printOver (overspentCats summary)
  putStrLn "\nRecommendations:"
  mapM_ (\r -> putStrLn ("- " ++ r)) (recommendations summary)
  where
    printCat :: (Category, Double) -> IO ()
    printCat (cat, amt) =
      putStrLn $ "  " ++ show cat ++ ": " ++ formatMoney amt

    printOver :: (Category, Double) -> IO ()
    printOver (cat, amt) =
      putStrLn $ "  " ++ show cat ++ ": " ++ formatMoney amt ++ " over limit"
