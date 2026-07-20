{-# LANGUAGE GADTs #-}
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE RankNTypes #-}

module Math.Transfinite (
    Ordinal(..),
    omega,
    addOrdinal,
    mulOrdinal,
    limit,
    isLimit,
    isSuccessor
) where

-- | Representation of Transfinite Ordinals
-- In standard computation, we only compute up to finite numbers (N).
-- To achieve hypercomputation, we must represent limits that reach infinity (ω - Omega)
-- and continue computing BEYOND infinity (ω + 1, ω * 2, ω^ω).

data Ordinal where
    Zero :: Ordinal
    Succ :: Ordinal -> Ordinal
    -- | A Limit ordinal is defined not by a predecessor, but by an infinite sequence
    -- converging to it. We represent this as a function from Nat -> Ordinal.
    Limit :: (Integer -> Ordinal) -> Ordinal

-- | Omega (ω) is the first transfinite ordinal.
-- It is the limit of all finite numbers: 0, 1, 2, 3...
omega :: Ordinal
omega = Limit (\n -> finiteToOrdinal n)
  where
    finiteToOrdinal 0 = Zero
    finiteToOrdinal n = Succ (finiteToOrdinal (n - 1))

-- | Ordinal Addition
addOrdinal :: Ordinal -> Ordinal -> Ordinal
addOrdinal a Zero = a
addOrdinal a (Succ b) = Succ (addOrdinal a b)
addOrdinal a (Limit f) = Limit (\n -> addOrdinal a (f n))

-- | Ordinal Multiplication
mulOrdinal :: Ordinal -> Ordinal -> Ordinal
mulOrdinal _ Zero = Zero
mulOrdinal a (Succ b) = addOrdinal (mulOrdinal a b) a
mulOrdinal a (Limit f) = Limit (\n -> mulOrdinal a (f n))

-- | Checks if an ordinal is a limit ordinal (like ω)
isLimit :: Ordinal -> Bool
isLimit (Limit _) = True
isLimit _         = False

-- | Checks if an ordinal is a successor
isSuccessor :: Ordinal -> Bool
isSuccessor (Succ _) = True
isSuccessor _        = False

-- | Get the limit sequence evaluated up to N (lazy evaluation)
limit :: Ordinal -> Integer -> Ordinal
limit (Limit f) n = f n
limit ord _       = ord
