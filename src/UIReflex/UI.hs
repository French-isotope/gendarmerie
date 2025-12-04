{-# LANGUAGE ViewPatterns #-}
{-# LANGUAGE CPP #-}
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE TupleSections #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE PartialTypeSignatures #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE NoMonomorphismRestriction #-}
{-# OPTIONS -Wno-name-shadowing #-}

module UIReflex.UI (runUI) where

import UIReflex.CSS

import Reflex.Dom.Core hiding (FireCommand, mainWidgetWithCss)
import qualified Data.Text as Text
import Control.Monad (void)
import Data.Bool (bool)
import Data.Text.Encoding
import GHC.Natural

import Data.Text (Text)
import qualified Data.Set as Set
import Data.Set (Set)
import Control.Monad.IO.Class
import Extract
import qualified Data.Map as Map
import Data.Foldable (for_)
import Language.Haskell.TH
import Data.Functor (($>))
import Data.ByteString (ByteString)
-- import Data.Random
import System.Random
import Language.Haskell.TH.Syntax
import System.Random.Shuffle
import Reflex.Dom.Core (mainWidgetWithCss)
import Language.Javascript.JSaddle.Types


#ifndef ghcjs_HOST_OS
import Language.Javascript.JSaddle.Warp (debug)
#endif

data Display = All | Quiz
  deriving Show

data QuizStatus
  = Ask | Answer
  deriving (Show)

data QuizInfo = QuizInfo [(Text, Text)] QuizStatus StdGen
  deriving (Show)

imageSrc content = "data:image/png;base64," <> content

d = map (\(a, b) -> (Text.pack a, Text.pack b)) $foo'

nextQuiz :: QuizInfo -> QuizInfo
nextQuiz (QuizInfo l s rng) = case s of
  Ask -> QuizInfo l Answer rng
  Answer -> case drop 1 l of
    l'@(_:_) -> QuizInfo l' Ask rng
    _ -> let
      (rngA, rngB) = split rng
      l = shuffle' d (length d) rngA
      in QuizInfo l Ask rngB


runUI :: JSM ()
runUI = mainWidgetWithCss css $ mdo
  eMode <- elClass "div" "nav" $ do
    displayAll <- button "All"
    quiz <- button "Quiz"

    pure $ leftmost [displayAll $> All,
                     quiz $> Quiz
                    ]

  rng <- liftIO $ newStdGen

  quizInfo <- foldDyn (\() -> nextQuiz) (nextQuiz $ QuizInfo [] Answer rng) eClickQuiz

  mode <- foldDyn (\y _ -> y) All eMode

  eClickQuiz <- elDynClass "div" (ffor mode $ \case
                       Quiz -> "mode_quiz"
                       All -> "mode_all") $ do
    elClass "div" "all" $ do
      for_ d $ \(name, content) -> do
         el "div" $ do
           el "p" $ text name
           elAttr "img" (Map.fromList [
                          ("src", imageSrc content)
                          ]) $ pure ()


    let
      currentQuiz = ffor quizInfo $ \(QuizInfo (x:_) _ _) -> x
      currentStatus = ffor quizInfo $ \(QuizInfo _ s _) -> s

    (e, _) <- elDynClass' "div" (ffor currentStatus $ \case
                                    Ask -> "quiz ask"
                                    Answer -> "quiz answer")$ do
      let
      elDynAttr "img" (ffor currentQuiz $ \(_, src) -> "src" =: imageSrc src) $ pure ()
      el "p" $ dynText (fst <$> currentQuiz)

    pure $ domEvent Click e

  pure ()

#ifndef ghcjs_HOST_OS
debugUI = debug 8080 runUI
#endif
