module Main where

import Engine.Turing
import Engine.Oracle
import qualified Data.Map as Map

-- | A machine that halts
machineHalts :: Machine
machineHalts = Machine {
    currentState = State 0,
    tape = emptyTape,
    haltStates = [State 2],
    transitions = Map.fromList [
        ((State 0, Blank), Action One R (State 1)),
        ((State 1, Blank), Action Zero L (State 2))
    ]
}

-- | A machine that loops infinitely (Busy Beaver infinite loop variant)
machineLoops :: Machine
machineLoops = Machine {
    currentState = State 0,
    tape = emptyTape,
    haltStates = [State 99],
    transitions = Map.fromList [
        ((State 0, Blank), Action One R (State 1)),
        ((State 1, Blank), Action One R (State 0)) -- Infinite ping-pong
    ]
}

main :: IO ()
main = do
    putStrLn "================================================================================"
    putStrLn "                 HYPERCOMPUTATION ORACLE ENGINE (Haskell)"
    putStrLn "      Solving Undecidable Problems via Transfinite Ordinal Limits"
    putStrLn "================================================================================\n"

    putStrLn ">>> TEST 1: Analyzing Turing Machine A (Finite State Space)"
    _ <- solveHaltingProblem machineHalts
    
    putStrLn "\n>>> TEST 2: Analyzing Turing Machine B (Infinite State Space)"
    _ <- solveHaltingProblem machineLoops

    putStrLn "\n[System] Oracle operations completed. Reality remains stable."
