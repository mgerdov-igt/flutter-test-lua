# Lua Cheat Sheet (Summary)

## Overview
Lua is a lightweight, embeddable scripting language with a small core and powerful extensibility.
Its primary data structure is the **table**, which can represent arrays, dictionaries, objects, and modules.

---

## Comments
- Single line: `-- comment`
- Multiline:
  ```lua
  --[[
    multiline
    comment
  ]]
  ```

---

## Values and Types
- `nil`, `false`, `true`
- Numbers
- Strings
- Tables
- Functions
- Threads (coroutines)
- Userdata

Use `type(x)` to inspect a value.

---

## Variables
- Global by default
- Use `local` for block-scoped variables

```lua
local x = 10
a, b = 1, 2
```

---

## Functions
### Definition
```lua
function add(a, b)
  return a + b
end
```

### Anonymous functions
```lua
fn = function(x) return x * 2 end
```

### Variadic arguments
```lua
function log(action, ...)
  print(action, ...)
end
```

---

## Tables
Tables unify arrays, objects, and maps.

```lua
t = {1, 2, 3}
m = { key = "value" }
```

- Indexing starts at **1**
- Length operator: `#t`

### Access
```lua
t[1]
m.key     -- same as m["key"]
```

---

## Control Flow
### Conditionals
```lua
if a > b then
  print("yes")
elseif a == b then
  print("maybe")
else
  print("no")
end
```

### Loops
```lua
while cond do end
repeat ... until cond

for i = 1, 5 do end
for k, v in pairs(tbl) do end
```

---

## Iteration Helpers
- `pairs(table)` → key/value
- `ipairs(table)` → indexed sequence

---

## Operators
### Arithmetic
`+  -  *  /  %  ^`

### Relational
`==  ~=  <  >  <=  >=`

### Logical
Only `nil` and `false` are falsy.

```lua
a and b
a or b
not a
```

---

## Strings
Strings are immutable.

Common methods:
- `:upper()`, `:lower()`
- `:len()` (same as `#s`)
- `:sub()`, `:find()`, `:match()`
- `string.format()`

Concatenation uses `..`.

---

## Tables (Standard Library)
- `table.insert`
- `table.remove`
- `table.sort`
- `table.concat`

---

## Metatables
Metatables customize table behavior.

Key metamethods:
- `__index`, `__newindex`
- `__add`, `__mul`
- `__tostring`

```lua
setmetatable(obj, meta)
```

---

## Method Syntax (`:`)
`:` implicitly passes `self`.

```lua
obj:run(x)
-- same as
obj.run(obj, x)
```

---

## Simple OOP Pattern
```lua
Account = {}

function Account:new(balance)
  local t = { balance = balance or 0 }
  setmetatable(t, { __index = Account })
  return t
end

function Account:withdraw(x)
  self.balance = self.balance - x
end
```

---

## File and IO Basics
- `dofile`, `loadfile`
- `io.open`, `io.read`, `io.write`
- Iterate lines with `io.lines`

---

## Math Library
- `math.abs`, `math.floor`, `math.ceil`
- `math.random`, `math.randomseed`
- `math.sqrt`, `math.pow`

---

## Globals and Environment
- `_G` global environment
- `rawget` / `rawset` bypass metatables
- `assert(condition, message)`

---

## Key Takeaways
- Tables are the core data structure
- Syntax is minimal and expressive
- Metatables enable advanced abstractions
