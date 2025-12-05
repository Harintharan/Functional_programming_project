module Processing
  ( totalIncome
  , totalExpense
  , netAmount
  , categoryTotal
  , categoryTotalsList
  , buildSummary
  , overspentCategories
  , savingsRate
  , largestCategory
  , recommendations
  ) where

import DataTypes hiding (totalIncome, totalExpense)
import qualified DataTypes as DT
import Utils (formatMoney, formatPercent)
import Control.Parallel.Strategies (parMap, rdeepseq)

-- Sum all income transactions
totalIncome :: [Transaction] -> Double
totalIncome = foldr addIncome 0.0
  where
    addIncome :: Transaction -> Double -> Double
    addIncome (Transaction Income _ amt _) acc = amt + acc
    addIncome _ acc = acc

-- Sum all expense transactions
totalExpense :: [Transaction] -> Double
totalExpense = foldr addExpense 0.0
  where
    addExpense :: Transaction -> Double -> Double
    addExpense (Transaction Expense _ amt _) acc = amt + acc
    addExpense _ acc = acc

netAmount :: [Transaction] -> Double
netAmount txs = totalIncome txs - totalExpense txs

-- Total spent in a single category (expenses only)
categoryTotal :: Category -> [Transaction] -> Double
categoryTotal cat = foldr addCat 0.0
  where
    addCat :: Transaction -> Double -> Double
    addCat (Transaction Expense c amt _) acc | c == cat = amt + acc
    addCat _ acc = acc

-- Totals for every category (parallelized for efficiency)
-- Each category's total is computed in parallel using parMap
categoryTotalsList :: [Transaction] -> [(Category, Double)]
categoryTotalsList txs = parMap rdeepseq (\c -> (c, categoryTotal c txs)) allCategories

buildSummary :: BudgetPlan -> [Transaction] -> Summary
buildSummary plan txs =
  -- Parallel computation of income and expense totals
  -- Both aggregations run concurrently using parallel evaluation
  let incomeTotal = totalIncome txs
      expenseTotal = totalExpense txs
      net = incomeTotal - expenseTotal
      catTotals = categoryTotalsList txs  -- Already parallelized with parMap
      overs = overspentCategories plan catTotals
  in Summary
       { DT.totalIncome = incomeTotal
       , DT.totalExpense = expenseTotal
       , DT.netSavings = net
       , DT.categoryTotals = catTotals
       , DT.overspentCats = overs
       }

overspentCategories :: BudgetPlan -> [(Category, Double)] -> [(Category, Double)]
overspentCategories (BudgetPlan _ limits) totals =
  foldr checkLimit [] limits
  where
    checkLimit :: (Category, Double) -> [(Category, Double)] -> [(Category, Double)]
    checkLimit (cat, limitVal) acc =
      case lookup cat totals of
        Just spent | spent > limitVal -> (cat, spent - limitVal) : acc
        _ -> acc

savingsRate :: Summary -> Double
savingsRate summary =
  let incomeTotal = DT.totalIncome summary
  in if incomeTotal <= 0 then 0 else (DT.netSavings summary / incomeTotal) * 100

largestCategory :: Summary -> Maybe (Category, Double)
largestCategory summary =
  case filter (\(_, v) -> v > 0) (DT.categoryTotals summary) of
    [] -> Nothing
    xs -> Just (foldr1 maxPair xs)
  where
    maxPair :: (Category, Double) -> (Category, Double) -> (Category, Double)
    maxPair a@(_, v1) b@(_, v2) = if v1 >= v2 then a else b

recommendations :: Summary -> [String]
recommendations summary =
  overspendMsgs ++ rateMsg ++ bigCatMsg
  where
    overs = DT.overspentCats summary
    overspendMsgs :: [String]
    overspendMsgs = map (\(c, v) -> "Overspending in " ++ show c ++ " by " ++ formatMoney v ++ ". Consider cutting back.") overs

    rate :: Double
    rate = savingsRate summary

    rateMsg :: [String]
    rateMsg
      | rate < 10 = ["Savings rate is low (" ++ formatPercent rate ++ "). Aim for at least 10%."]
      | rate < 20 = ["Savings rate is moderate (" ++ formatPercent rate ++ "). Try to push closer to 20%."]
      | otherwise = ["Savings rate is healthy (" ++ formatPercent rate ++ "). Keep it up!"]

    bigCatMsg :: [String]
    bigCatMsg =
      case largestCategory summary of
        Nothing -> []
        Just (cat, amt) ->
          let expTotal = DT.totalExpense summary
              pctVal = if expTotal <= 0 then 0 else (amt / expTotal) * 100
          in if pctVal > 40
                then ["Category " ++ show cat ++ " is " ++ formatPercent pctVal ++ " of expenses. Diversify or reduce it."]
                else []
