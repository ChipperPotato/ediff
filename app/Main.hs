module Main (main) where

import System.Environment (getArgs)
import qualified Data.ByteString.Lazy as BL
import Codec.Archive.Zip
import Data.List (isSuffixOf, sort)
import Crypto.Hash

-- This function parses the filepaths --
readEpub :: FilePath -> IO Archive
readEpub path = do
  bytes <- BL.readFile path
  case toArchiveOrFail bytes of
    Left err -> ioError $ userError err
    Right archive -> pure archive

-- For use with printing the contents (files and directories) inside
-- the archive.
listEntries :: Archive -> [FilePath]
listEntries archive = map eRelativePath (zEntries archive)

-- We want to hash only files. These functions ensures that we only hash
-- the file entries and not directories.
isFile :: Entry -> Bool
isFile entry = not ("/" `isSuffixOf` eRelativePath entry)

fileEntries :: Archive -> [Entry]
fileEntries archive = filter isFile (zEntries archive)

-- listFiles :: Archive -> [FilePath]
-- listFiles archive = map eRelativePath (fileEntries archive)



-- Type synonym representing SHA256 hash of files
type FileHash = Digest SHA256
type Manifest = [(FilePath, FileHash)]

-- Returns the hash of each entry
hashEntry :: Entry -> Digest SHA256
hashEntry entry = hashlazy (fromEntry entry)

-- Gives you the filepath and hash pair
hashFile :: Entry -> (FilePath, FileHash)
hashFile entry = (eRelativePath entry, hashEntry entry)

-- Hashes an entire archive
hashArchive :: Archive -> Manifest
hashArchive archive = sort $ map hashFile (fileEntries archive)

compareEpub :: Archive -> Archive -> Bool
compareEpub book1 book2 = hashArchive book1 == hashArchive book2

main :: IO ()
main = do
  args <- getArgs
  case args of
    -- Correct usage --
    [path1, path2] -> do
      book1 <- readEpub path1
      book2 <- readEpub path2
      putStrLn "Files in each epub: "
      mapM_ putStrLn (listEntries book1)
      mapM_ putStrLn (listEntries book2)
      if compareEpub book1 book2
        then putStrLn "Identical contents"
        else putStrLn "Different contents"

    -- Incorrect usage --
    _              -> putStrLn "Usage: ediff BOOK1 BOOK2"

