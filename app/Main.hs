module Main (main) where

import System.Environment (getArgs)
import qualified Data.ByteString.Lazy as BL
import Codec.Archive.Zip

-- This function parses the filepaths --
readEpub :: FilePath -> IO Archive
readEpub path = do
  bytes <- BL.readFile path
  case toArchiveOrFail bytes of
    Left err -> ioError $ userError err
    Right archive -> pure archive

-- For use with printing the files inside the archive --
listFiles :: Archive -> [FilePath]
listFiles archive = map eRelativePath (zEntries archive)


main :: IO ()
main = do
  args <- getArgs
  case args of
    -- Correct usage --
    [path1, path2] -> do
      book1 <- readEpub path1
      book2 <- readEpub path2
      mapM_ putStrLn (listFiles book1)
      mapM_ putStrLn (listFiles book2)
    -- Incorrect usage --
    _              -> putStrLn "Usage: ediff BOOK1 BOOK2"








-- isFile      :: Entry -> Bool
-- hashEntry   :: Entry -> (FilePath, FileHash)
-- hashArchive :: Archive -> Manifest
-- compareEpub :: FilePath -> FilePath -> IO Bool
