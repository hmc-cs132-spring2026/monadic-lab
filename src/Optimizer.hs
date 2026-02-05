module Optimizer
    ( optimize
    ) where

import           Expr (Expr (..))

-- | Optimize an expression by applying simple algebraic simplifications
optimize :: Expr -> Expr

optimize (Plus (Int 0) e)  = optimize e
optimize (Plus e (Int 0))  = optimize e

optimize (Minus e (Int 0)) = optimize e

optimize (Times (Int 1) e) = optimize e
optimize (Times e (Int 1)) = optimize e
optimize (Times (Int 0) _) = Int 0
optimize (Times _ (Int 0)) = Int 0

optimize (Div e (Int 1))   = optimize e

optimize (Plus e1 e2)      = Plus (optimize e1) (optimize e2)
optimize (Minus e1 e2)     = Minus (optimize e1) (optimize e2)
optimize (Times e1 e2)     = Times (optimize e1) (optimize e2)
optimize (Div e1 e2)       = Div (optimize e1) (optimize e2)

optimize e                 = e
