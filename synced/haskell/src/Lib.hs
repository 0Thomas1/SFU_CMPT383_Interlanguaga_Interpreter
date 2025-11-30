module Lib (typecheck,evaluate) where

import Foreign
import Language
import Helpers


{-
>>>

-}

typecheck :: Expr () -> Maybe TypedExpr
typecheck (EInt ((),b)) = Just (EInt (TInt,b))
typecheck (EAdd(_,b,c)) = 
    do
      b' <- typecheck b
      c' <- typecheck c
      case (typeOf b', typeOf c') of
        (TInt,TInt) -> Just (EAdd (TInt,b',c'))
        _            -> Nothing
typecheck (EDouble(_,b)) =
    do
      b' <- typecheck b
      case typeOf b' of
        a -> Just (EDouble (a,b'))
typecheck (EHead(_,b)) =
    do
        b' <- typecheck b
        case typeOf b' of
          TVec -> Just (EHead (TInt,b'))
          _    -> Nothing

typecheck (EVec((),h:t)) = 
    do
      h' <- typecheck h
      let ht = typeOf h'
      t' <- mapM typecheck t
      let tt = map typeOf t'
      if ht == TInt && all (==ht) tt then
        Just (EVec (TVec,h':t'))
      else
        Nothing
typecheck (EVec((),[])) = Just (EVec (TVec,[]))


evaluate :: Expr () -> IO (Maybe String)
evaluate expr =
    case typecheck expr of
      Just typedExpr -> 
          do
            valPtr <- evalTypedExpr typedExpr
            let t = typeOf typedExpr
            s <- showValue t valPtr
            return (Just s)
      Nothing -> return Nothing

foreign import ccall "vec_push" vec_push :: Ptr Value -> Ptr Value -> IO ()
foreign import ccall "int_val_c" int_val_c :: Ptr Value -> IO Int
evalTypedExpr :: TypedExpr -> IO (Ptr Value)
evalTypedExpr (EInt (TInt,b)) = newInt (fromIntegral b)
evalTypedExpr (EVec (TVec,es)) = do
    vecPtr <- newVec
    mapM_ (evalAndAddToVec vecPtr) es
    return vecPtr
  where
    evalAndAddToVec vecPtr e = do
      valPtr <- evalTypedExpr e
      vec_push vecPtr valPtr

evalTypedExpr (EAdd(TInt,e1,e2)) = do
    v1 <- evalTypedExpr e1
    v2 <- evalTypedExpr e2
    i1 <- int_val_c v1
    i2 <- int_val_c v2
    newInt (fromIntegral (i1 + i2))

evalTypedExpr (EDouble(TInt,e)) = evalTypedExpr (EAdd (TInt,e,e))
evalTypedExpr (EDouble(TVec,EVec(TVec,l))) = do
    vecPtr <- newVec
    mapM_ (evalAndAddToVec vecPtr) l
    return vecPtr
  where
    evalAndAddToVec vecPtr e = do
      doubleElemPtr <- evalTypedExpr (EDouble (TInt,e))
      vec_push vecPtr doubleElemPtr

evalTypedExpr (EHead(TInt,EVec(TVec,(h:_)))) = do
    vecPtr <- evalTypedExpr h
    return vecPtr

