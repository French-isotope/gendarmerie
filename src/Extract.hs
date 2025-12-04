module Extract (extractQuestions) where

import qualified Data.ByteString as BS
import Data.ByteString.Base64 (encode)
import Data.Maybe
import qualified Data.Text as Text
import Data.Text.Encoding
import qualified Text.HTML.TagSoup as TagSoup

filename :: String
filename = "data/edited.html"

-- | Return 'True' if the tag is an image
isImage :: TagSoup.Tag String -> Maybe (String, String)
isImage (TagSoup.TagOpen "img" l) =
  let [path, name] = map snd l
   in Just (path, name)
isImage _ = Nothing

-- | Extract the rangs from html file
extractQuestions :: IO [(String, String)]
extractQuestions = do
  htmlContent <- TagSoup.parseTags <$> readFile filename

  let res = mapMaybe isImage htmlContent

      f (path, name) = do
        content <- BS.readFile ("data/" <> path)
        pure (name, Text.unpack $ decodeUtf8 $ encode content)

  mapM f res
