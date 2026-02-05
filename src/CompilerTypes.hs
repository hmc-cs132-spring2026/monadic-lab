module CompilerTypes
    ( CompilerContext (..)
    , CompilerError
    , CompilerFlags (..)
    , CompilerLog
    , CompilerState (..)
    , LogEntry
    , buildContext
    , defaultCompilerState
    ) where

import           Args   (Options (..))

import           Expr   (Expr (..))

import           Tokens (Token (..))

-----------------------------------------------------------------------------------------
-- Context (readable)
-----------------------------------------------------------------------------------------
-- | Stores the values of the compiler flags and options.
data CompilerFlags
  = CompilerFlags
      { flagShowTokens :: Bool
        -- ^ Whether to show tokens during compilation
      , flagShowAST    :: Bool
        -- ^ Whether to show the AST during compilation
      , flagOptimize   :: Bool
        -- ^ Whether to optimize the AST
      , flagShowState  :: Bool
        -- ^ Whether to show the compiler state at the end of the program
      }
  deriving (Eq, Show)

-- | Stores information that the compiler can use to do its work
data CompilerContext
  = CompilerContext
      { configExprString :: String
        -- ^ The input string to compile
      , configFlags      :: CompilerFlags
        -- ^ The compiler flags
      }
  deriving (Eq, Show)

-- | Build a 'CompilerContext' from command line 'Options'
buildContext :: Options -> CompilerContext
buildContext opts =
  CompilerContext
    { configExprString = expr opts
    , configFlags =
        CompilerFlags
          { flagShowTokens = printTokens opts
          , flagShowAST = printAst opts
          , flagOptimize = optimize opts
          , flagShowState = showState opts
          }
    }

-----------------------------------------------------------------------------------------
-- State (writeable)
-----------------------------------------------------------------------------------------

data CompilerState
  = CompilerState
      { stateTokens :: [Token]
        -- ^ The list of tokens generated during lexing
      , stateAST    :: Maybe Expr
        -- ^ The AST generated during parsing
      }
  deriving (Eq, Show)

-- | The default initial compiler state
defaultCompilerState :: CompilerState
defaultCompilerState =
  CompilerState
    { stateTokens = []
    , stateAST = Nothing
    }

-----------------------------------------------------------------------------------------
-- Logging
-----------------------------------------------------------------------------------------

type LogEntry = String
type CompilerLog = [LogEntry]

-----------------------------------------------------------------------------------------
-- Errors
-----------------------------------------------------------------------------------------

type CompilerError = String
