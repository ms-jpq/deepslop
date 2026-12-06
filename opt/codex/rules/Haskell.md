---
paths:
  - "*.hs"
---

# Haskell

## Defaults

- Typical script prelude:

  ```haskell
  #!/usr/bin/env -S -- runhaskell

  import           System.Exit (exitSuccess)

  main :: IO ()
  main = exitSuccess
  ```
