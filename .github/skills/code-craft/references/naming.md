# Naming (CC ch. 11; Clean Code ch. 2, heuristics N1 to N7)

## Rules
- **Say what it means in the problem's words.** `overdueInvoices`, not `list2`; `retryDelay`, not `d`.
  Use solution-domain terms (queue, visitor, cache) for technical parts and problem-domain terms for business parts.
- **Match length to scope.** A loop index in a three-line loop can be short; anything visible across a file or
  module needs a full, searchable name. Avoid one-letter names outside tiny scopes.
- **One word per concept.** Pick `fetch`, `get` or `load` for the same idea and use it everywhere. Do not use the
  same word for two different ideas.
- **Booleans read as true/false facts:** `isReady`, `hasErrors`, `shouldRetry`. Avoid negatives like `notFound`
  (they produce double negatives in conditions).
- **Functions and methods:** a verb plus object for actions (`sendReceipt`), a description of the result for
  queries (`totalDue`). If a function has a side effect, the name should reveal it (`getOrCreateSession`).
- **Classes and types:** nouns for what they represent (`Invoice`, `RateLimiter`). Avoid vague suffixes like
  `Manager`, `Processor`, `Data`, `Info` unless they really add meaning.
- **Qualifiers go at the end** so related names line up: `revenueTotal`, `revenueAverage`.
- **Constants are named for what they mean,** not their value: `MAX_UPLOAD_BYTES`, not `TEN_MEG`.
- **No encodings or noise.** Skip type prefixes (Hungarian), member prefixes and meaningless distinctions
  (`data` vs `dataInfo`, `a1` vs `a2`). Follow the language's casing conventions.

## Names to avoid
Misleading names (`accountList` that is not a list), names differing by one or two characters, names that sound
alike, names with numerals to tell them apart, cute or joke names, abbreviations that save one letter or are not
used consistently, and names that shadow standard library names.

## Test
Read the name aloud to someone who has not seen the code. If they need a comment to understand it, rename it.
