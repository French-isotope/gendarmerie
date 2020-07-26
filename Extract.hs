module Extract where

import qualified Text.HTML.TagSoup as TagSoup
import qualified Data.Text as Text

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

  mapM_ print res
