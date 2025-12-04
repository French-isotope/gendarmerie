{-# LANGUAGE OverloadedStrings #-}
module UIReflex.CSS where

import Prelude hiding (div, span)

import Data.Text.Lazy (toStrict)
import Data.Text.Encoding (encodeUtf8)
import Clay
import Data.String
import Data.ByteString (ByteString)
import Data.Text (Text)
import Clay.Stylesheet
import Clay.Media (screen)

css :: ByteString
css = (encodeUtf8 . toStrict . render) $ do
  ".mode_all" ? do
    ".quiz" ? do
      display none
  ".mode_quiz" ? do
    ".all" ? do
      display none

  ".quiz.ask" ? "p" ? display none
