{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE CPP #-}
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE PartialTypeSignatures #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE RecursiveDo #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TupleSections #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE ViewPatterns #-}
{-# LANGUAGE NoMonomorphismRestriction #-}

{-# OPTIONS -Wno-name-shadowing #-}

module UIReflex.UI (runUI, debugUI) where

import Control.Monad.IO.Class
import Data.Foldable (for_)
import Data.Functor (($>))
import qualified Data.Map as Map
import Data.Text (Text)
import qualified Data.Text as Text
import Extract
-- import Data.Random

import Language.Javascript.JSaddle.Types
import Reflex.Dom.Core (mainWidgetWithCss)
import Reflex.Dom.Core hiding (FireCommand, mainWidgetWithCss)
import System.Random
import System.Random.Shuffle
import UIReflex.CSS

#ifndef ghcjs_HOST_OS
import Language.Javascript.JSaddle.Warp (debug)
import Language.Haskell.TH (runIO)
import Language.Haskell.TH.Syntax (Lift(..))
import Data.List.NonEmpty (NonEmpty (..))
import qualified Data.List.NonEmpty as NonEmpty
import Data.Maybe (fromMaybe)
#endif

-- | Display status of the main view
data Display
  = -- | All of the entries
    All
  | -- | Quiz mode, one entry per page
    Quiz
  deriving (Show)

-- | What step are we in the quiz
data QuizStatus
  = -- | Asking a question
    Ask
  | -- | Providing the answer
    Answer
  deriving (Show)

-- | Current status of the quiz
data QuizInfo = QuizInfo {
  -- | All the questions
  questions :: NonEmpty (Text, Text),
  status :: QuizStatus,
  randomGenerator :: StdGen
  }
  deriving (Show)

imageSrc :: Text -> Text
imageSrc content = "data:image/png;base64," <> content

-- | List all the questions, imported from the reference html file
-- TODO: this is a bit over kill to use template haskell for that, and we could
-- actually instead do a preprocessing in the build system to extract these
-- information in a json file
allQuestions :: [(Text, Text)]
allQuestions = map (\(a, b) -> (Text.pack a, Text.pack b)) $(runIO extractQuestions >>= lift)

-- | Sample a new quiz
newQuiz :: StdGen -> QuizInfo
newQuiz rng = 
      let (rngA, rngB) = split rng
          l = shuffle' allQuestions (length allQuestions) rngA
       in QuizInfo (fromMaybe (error "no available questions") (NonEmpty.nonEmpty l)) Ask rngB

-- | Move to next question
nextQuestion :: QuizInfo -> QuizInfo
nextQuestion (QuizInfo l s rng) = case s of
  Ask -> QuizInfo l Answer rng
  Answer -> case NonEmpty.nonEmpty (NonEmpty.drop 1 l) of
    Just l' -> QuizInfo l' Ask rng
    _ -> newQuiz rng

-- | Build the main interface
runUI :: JSM ()
runUI = mainWidgetWithCss css $ mdo
  eMode <- elClass "div" "nav" $ do
    displayAll <- button "All"
    quiz <- button "Quiz"

    pure $
      leftmost
        [ displayAll $> All,
          quiz $> Quiz
        ]

  rng <- liftIO $ newStdGen

  quizInfo <- foldDyn (\() -> nextQuestion) (newQuiz rng) eClickQuiz

  mode <- foldDyn (\y _ -> y) All eMode

  eClickQuiz <- elDynClass
    "div"
    ( ffor mode $ \case
        Quiz -> "mode_quiz"
        All -> "mode_all"
    )
    $ do
      elClass "div" "all" $ do
        for_ allQuestions $ \(name, content) -> do
          el "div" $ do
            el "p" $ text name
            elAttr
              "img"
              ( Map.fromList
                  [ ("src", imageSrc content)
                  ]
              )
              $ pure ()

      let currentQuestion = ffor quizInfo $ \(QuizInfo (x :| _) _ _) -> x
          currentStatus = ffor quizInfo $ \(QuizInfo _ s _) -> s

      (e, _) <- elDynClass'
        "div"
        ( ffor currentStatus $ \case
            Ask -> "quiz ask"
            Answer -> "quiz answer"
        )
        $ do
          let
          elDynAttr "img" (ffor currentQuestion $ \(_, src) -> "src" =: imageSrc src) $ pure ()
          el "p" $ dynText (fst <$> currentQuestion)

      pure $ domEvent Click e

  pure ()

#ifndef ghcjs_HOST_OS
debugUI :: IO ()
debugUI = debug 8080 runUI
#endif
