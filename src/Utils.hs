module Utils
  ( parseCategory
  , parseTxType
  , safeReadDouble
  , formatMoney
  , formatPercent
  , wordsWhen
  ) where

import DataTypes
import Text.Printf (printf)

parseCategory :: String -> Maybe Category
parseCategory s =
  case map toLowerSafe s of
    "food" -> Just Food
    "rent" -> Just Rent
    "transport" -> Just Transport
    "utilities" -> Just Utilities
    "shopping" -> Just Shopping
    "entertainment" -> Just Entertainment
    "other" -> Just Other
    _ -> Nothing

parseTxType :: String -> Maybe TxType
parseTxType s =
  case map toLowerSafe s of
    "income" -> Just Income
    "expense" -> Just Expense
    _ -> Nothing

safeReadDouble :: String -> Maybe Double
safeReadDouble s =
  case reads s of
    [(v, "")] -> Just v
    _         -> Nothing

formatMoney :: Double -> String
formatMoney v = printf "%.2f" v

formatPercent :: Double -> String
formatPercent v = printf "%.2f%%" v

wordsWhen :: (Char -> Bool) -> String -> [String]
wordsWhen p str = case dropWhile p str of
  "" -> []
  s -> w : wordsWhen p s'
    where
      (w, s') = break p s

toLowerSafe :: Char -> Char
toLowerSafe c
  | 'A' <= c && c <= 'Z' = toEnum (fromEnum c + 32)
  | otherwise = c
