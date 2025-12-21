module Main where

import DataTypes
import IOHandler
import Processing
import System.IO (hFlush, stdout)

main :: IO ()
main = do
  putStrLn "\n╔═══════════════════════════════════════════════════════╗"
  putStrLn "║                                                       ║"
  putStrLn "║     💰 IMMUTABLE BUDGET TRACKER - HASKELL 💰          ║"
  putStrLn "║                                                       ║"
  putStrLn "╚═══════════════════════════════════════════════════════╝\n"
  mainLoop [] Nothing

mainLoop :: [Transaction] -> Maybe BudgetPlan -> IO ()
mainLoop txs mBudget = do
  -- Show current status
  let txCount = length txs
  let budgetStatus = case mBudget of
        Nothing -> "Not set"
        Just _ -> "Configured"
  
  putStrLn "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn "                    📋 MAIN MENU"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn $ "  Status: " ++ show txCount ++ " transactions | Budget: " ++ budgetStatus
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStrLn "  1) 📁 Load transactions from CSV file"
  putStrLn "  2) ✏️  Enter transactions manually"
  putStrLn "  3) 💵 Define/update budget plan"
  putStrLn "  4) 📊 Show summary & recommendations"
  putStrLn "  5) 🚪 Exit"
  putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  putStr "\nEnter your choice (1-5): "
  hFlush stdout
  choice <- getLine
  case choice of
    "1" -> do
      putStrLn "\n📂 LOAD TRANSACTIONS FROM CSV"
      putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
      putStr "Enter CSV file path (e.g., sample-transactions.csv): "
      hFlush stdout
      path <- getLine
      loaded <- readTransactionsFromCSV path
      let newTxs = txs ++ loaded
      when (not (null loaded)) $
        putStrLn $ "\n✓ Total transactions in system: " ++ show (length newTxs)
      mainLoop newTxs mBudget
      where
        when :: Bool -> IO () -> IO ()
        when True action = action
        when False _ = pure ()
    "2" -> do
      putStrLn "\n✏️  ENTER TRANSACTIONS MANUALLY"
      putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
      entered <- readTransactionsInteractive
      let newTxs = txs ++ entered
      if null entered
        then putStrLn "\nNo transactions added."
        else do
          putStrLn $ "\n✓ Successfully added " ++ show (length entered) ++ " transaction(s)!"
          putStrLn $ "✓ Total transactions in system: " ++ show (length newTxs)
      mainLoop newTxs mBudget
    "3" -> do
      budget <- readBudgetPlanInteractive
      putStrLn "\n✓ Budget plan saved! You can now view your summary.\n"
      mainLoop txs (Just budget)
    "4" -> do
      case mBudget of
        Nothing -> do
          putStrLn "\n⚠ Warning: No budget plan configured!"
          putStrLn "   Please choose option 3 to set up your budget first."
          putStrLn "   You need a budget plan to generate recommendations.\n"
        Just budget -> do
          if null txs
            then do
              putStrLn "\n⚠ Warning: No transactions loaded!"
              putStrLn "   Please add transactions first (options 1 or 2).\n"
            else do
              let summary = buildSummary budget txs
              printSummaryReport summary
      mainLoop txs mBudget
    "5" -> do
      putStrLn "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
      putStrLn "  👋 Thank you for using Immutable Budget Tracker!"
      putStrLn "  💡 Your financial journey towards better budgeting!"
      putStrLn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
    _   -> do
      putStrLn "\n✗ Invalid choice. Please enter a number between 1 and 5.\n"
      mainLoop txs mBudget
