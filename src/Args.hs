{-# LANGUAGE DeriveDataTypeable #-}

module Args
    ( Options (..)
    , options
    ) where

import           Data.Data              (Data, Typeable)

import           System.Console.CmdArgs (argPos, def, help, name, program, summary, typ,
                                         (&=))

-- | Data structure to hold command line options
data Options
  = Options
      { expr        :: String
        -- ^ The expression to evaluate
      , printTokens :: Bool
        -- ^ Whether to print the token list
      , printAst    :: Bool
        -- ^ Whether to print the AST
      , optimize    :: Bool
        -- ^ Whether to optimize the AST
      , showState   :: Bool
        -- ^ Whether to show the compiler state at the end of the program
      }
  deriving (Data, Show, Typeable)

-- | Command line options
options :: Options
options =
    Options
        { expr = def &= argPos 0 &= typ "EXPR"
        , printTokens = False &= name "t" &= help "Print the token list"
        , printAst = False &= name "a" &= help "Print the AST"
        , optimize = False &= name "o" &= help "Optimize the AST"
        , showState = False &= name "s" &= help "Show the compiler state at the end of the program"
        }
        &= program "calc"
        &= summary "calc - expression evaluator"
