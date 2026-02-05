module Phases
    ( evalPhase
    , optimizePhase
    , parsePhase
    , phases
    , tokenizePhase
    ) where

import           CompilerMonad (CompilerM, (>=>))

import           Expr          (Expr (..))

import           Tokens        (Token)

-- | The compilation phases
phases :: String -> CompilerM Int
phases = tokenizePhase >=> parsePhase >=> optimizePhase >=> evalPhase

-- | Tokenization phase
tokenizePhase :: String -> CompilerM [Token]
tokenizePhase sourceCode = return [] -- placeholder implementation

-- | Parsing phase
parsePhase :: [Token] -> CompilerM Expr
parsePhase tokens = return (Int 0) -- placeholder implementation

-- | Optimization phase
optimizePhase :: Expr -> CompilerM Expr
optimizePhase ast = return  ast -- placeholder implementation

-- | Evaluation phase
evalPhase :: Expr -> CompilerM Int
evalPhase ast = return 42 -- placeholder implementation


