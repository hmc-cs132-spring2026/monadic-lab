module ParserSpec
    ( spec
    ) where


import           CompilerMonad (runCompilerM, (>=>))

import           CompilerTypes (CompilerContext (..), CompilerFlags (..),
                                defaultCompilerState)

import           Expr          (Expr (..))

import           Phases        (parsePhase, tokenizePhase)

import           Test.Hspec    (Spec, describe, it, shouldBe)

-- Helper to run the parser in the CompilerMonad and extract the result
runParserIO :: String -> IO (Either String Expr)
runParserIO input = do
    let context = CompilerContext { configExprString = input, configFlags = (CompilerFlags { flagShowTokens = False, flagShowAST = False, flagOptimize = False, flagShowState = False }) }
    let state = defaultCompilerState
    (result, _) <- runCompilerM context state (tokenizePhase >=> parsePhase) input
    return $ case result of
      Left err        -> Left err
      Right (expr, _) -> Right expr

spec :: Spec
spec = do
  describe "Parser.parse" $ do

    -- Basic literal parsing
    describe "integer literals" $ do
      it "parses zero" $ do
        result <- runParserIO "0"
        result `shouldBe` Right (Int 0)

      it "parses single digit" $ do
        result <- runParserIO "5"
        result `shouldBe` Right (Int 5)

      it "parses multiple digits" $ do
        result <- runParserIO "123"
        result `shouldBe` Right (Int 123)

      it "parses large numbers" $ do
        result <- runParserIO "987654321"
        result `shouldBe` Right (Int 987654321)

    -- Basic operator parsing
    describe "binary operators" $ do
      it "parses addition" $ do
        result <- runParserIO "1 + 2"
        result `shouldBe` Right (Plus (Int 1) (Int 2))

      it "parses multiplication" $ do
        result <- runParserIO "4 * 7"
        result `shouldBe` Right (Times (Int 4) (Int 7))

      it "parses subtraction" $ do
        result <- runParserIO "5 - 3"
        result `shouldBe` Right (Minus (Int 5) (Int 3))

      it "parses division" $ do
        result <- runParserIO "8 / 2"
        result `shouldBe` Right (Div (Int 8) (Int 2))

    -- Whitespace handling
    describe "whitespace handling" $ do
      it "handles no whitespace" $ do
        result <- runParserIO "1+2"
        result `shouldBe` Right (Plus (Int 1) (Int 2))

      it "handles multiple spaces" $ do
        result <- runParserIO "1   +   2"
        result `shouldBe` Right (Plus (Int 1) (Int 2))

    -- Parentheses
    describe "parentheses" $ do
      it "parses parenthesized expression" $ do
        result <- runParserIO "(1 + 2)"
        result `shouldBe` Right (Plus (Int 1) (Int 2))

      it "parses nested parentheses" $ do
        result <- runParserIO "((5))"
        result `shouldBe` Right (Int 5)

      it "parses parentheses with operators" $ do
        result <- runParserIO "(1 + 2) * 3"
        result `shouldBe` Right (Times (Plus (Int 1) (Int 2)) (Int 3))

      it "respects parentheses for precedence override" $ do
        result <- runParserIO "2 * (3 + 4)"
        result `shouldBe` Right (Times (Int 2) (Plus (Int 3) (Int 4)))

    -- Operator precedence tests
    describe "operator precedence" $ do
      it "multiplication has higher precedence than addition" $ do
        result <- runParserIO "1 * 2 + 3"
        result `shouldBe` Right (Plus (Times (Int 1) (Int 2)) (Int 3))

      it "respects precedence in complex expression" $ do
        result <- runParserIO "2 + 3 * 4 + 5"
        result `shouldBe`
          Right (Plus (Plus (Int 2) (Times (Int 3) (Int 4))) (Int 5))

      it "division has higher precedence than subtraction" $ do
        result <- runParserIO "10 / 6 - 2"
        result `shouldBe` Right (Minus (Div (Int 10) (Int 6)) (Int 2))

      it "multiplication has higher precedence than subtraction" $ do
        result <- runParserIO "1 * 2 - 3"
        result `shouldBe` Right (Minus (Times (Int 1) (Int 2)) (Int 3))

      it "division has higher precedence than addition" $ do
        result <- runParserIO "10 / 6 + 2"
        result `shouldBe` Right (Plus (Div (Int 10) (Int 6)) (Int 2))

      it "respects precedence in complex expression" $ do
        result <- runParserIO "2 + 3 * 4 - 5"
        result `shouldBe`
          Right (Minus (Plus (Int 2) (Times (Int 3) (Int 4))) (Int 5))

    -- Operator associativity tests
    describe "operator associativity (should be left-associative)" $ do
      it "addition is left-associative" $ do
        result <- runParserIO "1 + 2 + 3"
        result `shouldBe` Right (Plus (Plus (Int 1) (Int 2)) (Int 3))

      it "multiplication is left-associative" $ do
        result <- runParserIO "2 * 3 * 4"
        result `shouldBe` Right (Times (Times (Int 2) (Int 3)) (Int 4))

      it "subtraction is left-associative" $ do
        result <- runParserIO "10 - 3 - 2"
        result `shouldBe` Right (Minus (Minus (Int 10) (Int 3)) (Int 2))

      it "division is left-associative" $ do
        result <- runParserIO "20 / 4 / 2"
        result `shouldBe` Right (Div (Div (Int 20) (Int 4)) (Int 2))

    -- Complex expressions
    describe "complex expressions" $ do
      it "parses complex nested expression" $ do
        result <- runParserIO "(1 + 2) * (3 + 4)"
        result `shouldBe`
          Right (Times (Plus (Int 1) (Int 2)) (Plus (Int 3) (Int 4)))

      it "parses complex nested expression" $ do
        result <- runParserIO "(1 + 2) * (3 - 4)"
        result `shouldBe`
          Right (Times (Plus (Int 1) (Int 2)) (Minus (Int 3) (Int 4)))
