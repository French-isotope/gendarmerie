module Extract (foo') where

import qualified Text.HTML.TagSoup as TagSoup
import qualified Data.Text as Text
import Data.ByteString.Base64 (encode)
import qualified Data.ByteString as BS
import Data.Text.Encoding
import Language.Haskell.TH.Syntax
import Language.Haskell.TH

f = "data/edited.html"

-- isImportant (TagSoup.TagText t) = not (Text.null (Text.strip (Text.pack t)))
isImportant (TagSoup.TagOpen "img" _) = True
isImportant _ = False

foo = do
  content <- TagSoup.parseTags <$> readFile f

  let content' = filter isImportant content

      res = map (\(TagSoup.TagOpen "img" l) -> let
                [a, b] = map snd l
                in (a, b)) content'

      f (path, name) = do
        content <- BS.readFile ("data/" <> path)
        pure (name, Text.unpack $ decodeUtf8 $ encode content)

  mapM f res

foo' = do
  res <- runIO foo
  lift res
