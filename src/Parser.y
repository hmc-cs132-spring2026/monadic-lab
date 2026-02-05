{
module Parser (calc, parse) where
import Lexer (tokenize)
import Tokens (Token(..))
import Expr (Expr(..))
import CompilerMonad (CompilerM, throwError)

}

-- Parser configuration
%name calc
%tokentype { Token }
%error { parseError }
%monad { CompilerM }

%left '+' '-'
%left '*' '/' 

-- Token declarations
%token
  '+'      { TokenPlus }
  '-'      { TokenMinus }
  '*'      { TokenTimes }
  '/'      { TokenDiv }
  '('      { TokenLParen }
  ')'      { TokenRParen }
  INT      { TokenInt $$ }

%%

-- Grammar
Exp : Exp '+' Exp       { Plus  $1 $3 }
    | Exp '-' Exp       { Minus $1 $3 }
    | Exp '*' Exp       { Times $1 $3 }
    | Exp '/' Exp       { Div $1 $3 }
    | '(' Exp ')'       { $2 }
    | INT               { Int $1 }

-- Additional code
{

-- Parse error using CompilerM
parseError :: [Token] -> CompilerM a
parseError tokens = throwError "Parse error"   -- a terrible error message!

-- Parse function using CompilerM
parse :: String -> CompilerM Expr
parse input = tokenize input >>= calc

}
