module Main
    ( main
    ) where

import           Args                   (expr, options, showState)

import           CompilerMonad          (runCompilerM)

import           CompilerTypes          (buildContext, defaultCompilerState)

import           Control.Monad          (unless, when)

import           Phases                 (phases)

import           System.Console.CmdArgs (cmdArgs)

main :: IO ()
main = do
    -- Get command line options
    opts <- cmdArgs options
    let input = expr opts

    -- Build compiler context from options
    let context = buildContext opts

    -- Run the compiler monad with the given context
    (result, finalLog) <- runCompilerM context defaultCompilerState phases input

    -- Output the final log
    unless (null finalLog) $
        print finalLog

    -- Print the result of the compilation
    case result of
        Left errMsg -> putStrLn $ "Compilation failed: " ++ errMsg
        Right (value, finalState) -> do
            putStrLn ("Compilation succeeded with result: " ++ show value)
            when (showState opts) $
                putStrLn ("Final compiler state: " ++ show finalState)

