{-# LANGUAGE DeriveGeneric #-}

module DataTypes where

import Control.DeepSeq (NFData)
import GHC.Generics (Generic)

data Category
    = Food
    | Rent
    | Transport
    | Utilities
    | Shopping
    | Entertainment
    | Other
    deriving (Show, Eq, Ord, Enum, Bounded, Generic)

instance NFData Category

data TxType = Income | Expense
  deriving (Show, Eq)

data Transaction = Transaction
    { txType   :: TxType
    , category :: Category
    , amount   :: Double
    , note     :: String
    } deriving (Show, Eq)

data BudgetPlan = BudgetPlan
    { monthlyLimit   :: Double
    , categoryLimits :: [(Category, Double)]
    } deriving (Show, Eq)

data Summary = Summary
    { totalIncome    :: Double
    , totalExpense   :: Double
    , netSavings     :: Double
    , categoryTotals :: [(Category, Double)]
    , overspentCats  :: [(Category, Double)]
    } deriving (Show, Eq)

allCategories :: [Category]
allCategories = [minBound .. maxBound]
