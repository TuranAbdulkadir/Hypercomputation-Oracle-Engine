{-# LANGUAGE RecordWildCards #-}

module Engine.Turing (
    Tape(..),
    State(..),
    Symbol(..),
    Action(..),
    Direction(..),
    Machine(..),
    step,
    runMachine,
    emptyTape
) where

import qualified Data.Map as Map

data Symbol = Blank | Zero | One deriving (Eq, Ord, Show)
newtype State = State Int deriving (Eq, Ord, Show)
data Direction = L | R | Stay deriving (Eq, Show)

-- | Turing Machine Tape: Infinite in both directions
data Tape = Tape [Symbol] Symbol [Symbol]

instance Show Tape where
    show (Tape lefts focus rights) =
        let l = reverse (take 10 lefts)
            r = take 10 rights
        in show l ++ " [" ++ show focus ++ "] " ++ show r

emptyTape :: Tape
emptyTape = Tape (repeat Blank) Blank (repeat Blank)

-- | Read the current symbol
readTape :: Tape -> Symbol
readTape (Tape _ focus _) = focus

-- | Write a symbol and move
writeMove :: Symbol -> Direction -> Tape -> Tape
writeMove sym Stay (Tape ls _ rs) = Tape ls sym rs
writeMove sym L (Tape [] _ rs) = Tape [] Blank (sym:rs) -- Generate infinite blanks
writeMove sym L (Tape (l:ls) _ rs) = Tape ls l (sym:rs)
writeMove sym R (Tape ls _ []) = Tape (sym:ls) Blank [] -- Generate infinite blanks
writeMove sym R (Tape ls _ (r:rs)) = Tape (sym:ls) r rs

data Action = Action Symbol Direction State deriving (Show)
type TransitionFunction = Map.Map (State, Symbol) Action

-- | Formal definition of a Turing Machine
data Machine = Machine {
    currentState :: State,
    tape :: Tape,
    transitions :: TransitionFunction,
    haltStates :: [State]
}

-- | Execute a single step of the Turing machine
step :: Machine -> Maybe Machine
step m@Machine{..}
    | currentState `elem` haltStates = Nothing -- Halted
    | otherwise = case Map.lookup (currentState, readTape tape) transitions of
        Nothing -> Nothing -- Crashed (Undefined transition)
        Just (Action writeSym dir nextState) ->
            Just $ m {
                currentState = nextState,
                tape = writeMove writeSym dir tape
            }

-- | Run the machine until it halts (Warning: May not halt!)
runMachine :: Machine -> [Machine]
runMachine m = m : case step m of
    Nothing -> []
    Just m' -> runMachine m'
