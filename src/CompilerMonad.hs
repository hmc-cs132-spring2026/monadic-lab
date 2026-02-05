module CompilerMonad
    ( CompilerM
    , runCompilerM
    , throwError
    , (>=>)
    ) where

import           CompilerTypes        (CompilerContext, CompilerError, CompilerLog,
                                       CompilerState)

import           Control.Monad        ((>=>))
import           Control.Monad.Except (ExceptT, runExceptT, throwError)
import           Control.Monad.RWS    (RWST, runRWST)

-----------------------------------------------------------------------------------------
-- | Definition of the compiler monad
--
--  - Except: error handling
--  - Reader: immutable CompilerContext
--  - Writer: accumulated LogEntries
--  - State: mutable CompilerState
--  - IO: for file I/O and other side effects
--
-- Using RWST to combine Reader, Writer, and State into a single transformer
-----------------------------------------------------------------------------------------
type CompilerM = ExceptT CompilerError (RWST CompilerContext CompilerLog CompilerState IO)

-- | Run the compiler monad with a given context and initial state
runCompilerM :: CompilerContext -> CompilerState -> (a -> CompilerM b) -> a -> IO (Either CompilerError (b, CompilerState), CompilerLog)
runCompilerM context state m input = do
    (result, finalState, finalLog) <- runRWST (runExceptT (m input)) context state
    return $ case result of
        Left err    -> (Left err, finalLog)
        Right value -> (Right (value, finalState), finalLog)
