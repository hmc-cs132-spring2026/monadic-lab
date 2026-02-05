module Phases
    ( evalPhase
    , optimizePhase
    , parsePhase
    , phases
    , tokenizePhase
    ) where

import           CompilerMonad (CompilerM, (>=>))

import           Eval          (eval)

import           Expr          (Expr (..))

import           Lexer         (tokenize)

import           Optimizer     (optimize)

import           Parser        (calc)

import           Tokens        (Token)

-- | The compilation phases
phases :: String -> CompilerM Int
phases = tokenizePhase >=> parsePhase >=> optimizePhase >=> evalPhase

-- | Tokenization phase
tokenizePhase :: String -> CompilerM [Token]
tokenizePhase = tokenize

-- | Parsing phase
parsePhase :: [Token] -> CompilerM Expr
parsePhase = calc

-- | Optimization phase
optimizePhase :: Expr -> CompilerM Expr
optimizePhase = return . optimize

-- | Evaluation phase
evalPhase :: Expr -> CompilerM Int
evalPhase = return . eval

-- NOTE: We could get fancier with phases by adding logging, state-change, etc., in the
-- definitions of our passes.
