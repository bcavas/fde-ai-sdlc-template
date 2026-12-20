# Code smell catalogue

Each smell is a signal to look closer, not an automatic defect. Tags point to the source: CC = Code Complete 2nd ed.
ch. 24 "reasons to refactor"; CL = Clean Code ch. 17 heuristic codes. Wording is a paraphrase.

## Functions
| Smell | Typical fix | Source |
|---|---|---|
| Function too long or does several jobs | Extract functions, one per job | CC 24.2; CL G30 |
| Mixed abstraction levels in one body | Extract the low-level detail | CL G6, G34 |
| Too many parameters | Introduce a parameter type; pass the object | CC 24.2; CL F1 |
| Boolean flag or selector parameter | Split into two functions | CL F3, G15 |
| Output parameters | Return a value instead | CL F2 |
| Dead function or unused parameter | Delete | CL F4, G9 |
| Callers must do setup before or cleanup after a call | Move that into the function or a wrapper | CC 24.2 |
| Hidden ordering between calls | Make the dependency explicit in arguments or types | CL G31 |

## Classes and modules
| Smell | Typical fix | Source |
|---|---|---|
| Class has poor cohesion or more than one reason to change | Split into focused classes | CC 24.2; CL ch. 10 |
| Interface mixes abstraction levels | Move members to where they belong | CC 24.2 |
| One change needs edits in many classes | Gather the varying part into one place | CC 24.2 |
| Parallel switch statements or parallel hierarchies | Polymorphism or one lookup table | CC 24.2; CL G23 |
| Feature envy: a method uses another class's data more than its own | Move the method | CC 24.2; CL G14 |
| Inappropriate intimacy between classes | Narrow the interface; hide internals | CC 24.2 |
| Middle man that only forwards | Remove it, call the target directly | CC 24.2 |
| Lazy class that does almost nothing | Inline it | CC 24.2 |
| Data clump: values that always travel together | Make them a type | CC 24.2 |
| Primitive obsession: a string or int carrying a domain meaning | Introduce a small type or enum | CC 24.2 |
| Public data members | Encapsulate behind methods | CC 24.2 |
| Subclass uses little of its parent | Replace inheritance with composition | CC 24.2 |
| Base class depends on its subclasses | Invert the dependency | CL G7 |
| Train wrecks: a.b().c().d() | Ask the nearest collaborator to do it | CL G36; CL ch. 6 |
| Tramp data passed through layers that don't use it | Restructure, or give it a proper home | CC 24.2 |
| Global variables | Pass explicitly or hide behind access functions | CC 24.2 |
| Configurable values buried deep | Lift them to the top level or config | CL G35 |

## General
| Smell | Typical fix | Source |
|---|---|---|
| Duplicated code or logic | Extract once, reuse | CC 24.2; CL G5 |
| Magic numbers or strings | Named constants | CL G25 |
| Obscure intent, clever code | Explanatory variables and names | CL G16, G19 |
| Negative or complex conditionals | Positive, encapsulated conditions | CL G28, G29 |
| Inconsistent naming or conventions | Pick one and apply it | CL G11, G24 |
| Speculative generality: code for "someday" | Delete until needed | CC 24.2 |
| Comments explaining confusing code | Rewrite the code, then drop the comment | CC 24.2; CL C1 to C5 |
| Commented-out or dead code | Delete; git keeps it | CL C5, G9 |
| Boundary conditions handled in scattered places | Encapsulate the boundary once | CL G33 |
| Safety checks or warnings turned off | Turn them back on and fix the cause | CL G4 |
| Build or tests need more than one step | One command (`scripts/verify.sh`) | CL E1, E2 |
