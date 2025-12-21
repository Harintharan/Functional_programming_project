module Main where

import DataTypes
import IOHandler
import Processing
import System.IO (hFlush, stdout)

main :: IO ()
main = do
  putStrLn "Immutable Budget Tracker - Haskell"
  mainLoop [] Nothing

mainLoop :: [Transaction] -> Maybe BudgetPlan -> IO ()
mainLoop txs mBudget = do
  putStrLn "\n==== Menu ===="
  putStrLn "1) Load transactions from CSV"
  putStrLn "2) Enter transactions interactively"
  putStrLn "3) Define / update budget plan"
  putStrLn "4) Show summary & recommendations"
  putStrLn "5) Exit"
  putStr "Choose: "
  hFlush stdout  -- Ensure prompt displays before waiting for input
  choice <- getLine
  case choice of
    "1" -> do
      putStr "CSV path: "
      hFlush stdout
      path <- getLine
      loaded <- readTransactionsFromCSV path
      let newTxs = txs ++ loaded
      putStrLn ("Loaded " ++ show (length loaded) ++ " transactions.")
      mainLoop newTxs mBudget
    "2" -> do
      entered <- readTransactionsInteractive
      let newTxs = txs ++ entered
      putStrLn ("Added " ++ show (length entered) ++ " transactions.")
      mainLoop newTxs mBudget
    "3" -> do
      budget <- readBudgetPlanInteractive
      mainLoop txs (Just budget)
    "4" -> do
      case mBudget of
        Nothing -> putStrLn "No budget set. Please set a budget first."
        Just budget -> do
          let summary = buildSummary budget txs
          printSummaryReport summary
      mainLoop txs mBudget
    "5" -> putStrLn "Goodbye!"
    _   -> do
      putStrLn "Invalid choice."
      mainLoop txs mBudget
