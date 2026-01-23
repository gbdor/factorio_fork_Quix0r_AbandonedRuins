local constants = require("constants")
local core_utils = require("__core__/lualib/util")

debug_utils = true

local util = {}

util.ruin_half_sizes =
{
  small  = 8  / 2,
  medium = 16 / 2,
  large  = 32 / 2
}

util.ruin_min_distance_multiplier =
{
  small  = 1,
  medium = 2.5,
  large  = 5
}

util.debugprint = __DebugAdapter and __DebugAdapter.print or function() end


-----------------------



---@param chunk_position ChunkPosition
---@return MapPosition
util.get_center_of_chunk = function(chunk_position)
return {x = chunk_position.x * 32 + 16, y = chunk_position.y * 32 + 16}
end


-----------------------


---@param half_size number
---@param center MapPosition
---@return BoundingBox
util.area_from_center_and_half_size = function(half_size, center)
return {{center.x - half_size, center.y - half_size}, {center.x + half_size, center.y + half_size}}
end


-----------------------

---@param haystack string
---@param needles table<string, boolean> The boolean should always be true, it is ignored.
---@return boolean @True if the haystack contains at least one of the needles from the table
util.str_contains_any_from_table = function(haystack, needles)

debug_utils = true


if debug_utils then log(string.format("[str_contains_any_from_table]: haystack='%s',needles[]='%s' - CALLED!", haystack, type(needles))) end
if type(haystack) ~= "string" then
  error(string.format("haystack[]='%s' is not expected type 'string'", type(haystack)))
elseif type(needles) ~= "table" then
  error(string.format("needles[]='%s' is not expected type 'table'", type(needles)))
end

for needle in pairs(needles) do
  if debug_utils then log(string.format("[str_contains_any_from_table]: haystack='%s',needle='%s'", haystack, needle)) end
    if haystack:find(needle, 1, true) then -- plain find, no pattern
    if debug_utils then log(string.format("[str_contains_any_from_table]: Found needle='%s' - EXIT!", needle)) end
    return true
  end
end

if debug_utils then log(string.format("[str_contains_any_from_table]: haystack='%s' does not contain any needles - EXIT!", haystack)) end
return false
end


-----------------------


-- TODO Bilka: this doesn't show in intellisense
---@param entity LuaEntity
---@param item_dict table<string, uint> Dictionary of item names to counts
util.safe_insert = core_utils.insert_safe

---@param entity LuaEntity
---@param fluid_dict table<string, number> Dictionary of fluid names to amounts
util.safe_insert_fluid = function(entity, fluid_dict)

debug_utils = true


if debug_utils then log(string.format("[safe_insert_fluid]: entity[]='%s',fluid_dict[]='%s' - CALLED!", type(entity), type(fluid_dict))) end
if not (entity and entity.valid) then
  log(string.format("[safe_insert_fluid]: entity[]='%s' is not valid!", type(entity)))
  return
elseif not fluid_dict then
  log(string.format("[safe_insert_fluid']: fluid_dict[]='%s' is not valid!", type(fluid_dict)))
  return
end

for name, amount in pairs (fluid_dict) do
  if debug_utils then log(string.format("[safe_insert_fluid]: name='%s',amount=%d", name, amount)) end
  if prototypes.fluid[name] ~= nil and prototypes.fluid[name].valid then
    entity.insert_fluid({
      name   = name,
      amount = amount
    })
  else
    log(string.format("[safe_insert_fluid]: name='%s' is not a valid fluid to insert into entity.name='%s'", name, entity.name))
  end
end

if debug_utils then log("[safe_insert_fluid]: EXIT!") end
end


-----------------------


---@param entity LuaEntity
---@param damage_info Damage
---@param amount number Amount of damage being applied to the entity
util.safe_damage = function(entity, damage_info, amount)

debug_utils = true


if debug_utils then log(string.format("[safe_damage]: entity[]='%s',damage_info[]='%s',amount=%d' - CALLED!", type(entity), type(damage_info), amount)) end
if not (entity and entity.valid) then
  log(string.format("[safe_damage]: entity[]='%s' is not valid!", type(entity)))
  return
elseif type(amount) ~= "number" then
  error(string.format("amount[]='%s' is not expected type 'number'", type(amount)))
end

entity.damage(amount, damage_info.force or "neutral", damage_info.type or "physical")

if debug_utils then log("[safe_damage]: EXIT!") end
end


-----------------------


---@param entity LuaEntity
---@param chance number
util.safe_die = function(entity, chance)


debug_utils = true


if debug_utils then log(string.format("[safe_die]: entity[]='%s',chance=%d - CALLED!", type(entity), chance)) end
if not (entity and entity.valid) then
  log(string.format("[safe_die]: entity[]='%s' is not valid!", type(entity)))
  return
elseif type(chance) ~= "number" then
  error(string.format("chance[]='%s' is not expected type 'number'", type(chance)))
end

if math.random() <= chance then
  entity.die()
end

if debug_utils then log("[safe_die]: EXIT!") end
end

-- Set cease_fire status for all forces.
---@param enemy_force LuaForce
---@param cease_fire boolean
util.set_enemy_force_cease_fire = function(enemy_force, cease_fire)
if debug_utils then log(string.format("[set_enemy_force_cease_fire]: enemy_force[]='%s',cease_fire='%s'", type(enemy_force), cease_fire)) end
if type(cease_fire) ~= "boolean" then
  error(string.format("cease_fire[]='%s' is not of expected type 'boolean'", type(cease_fire)))
end

for _, force in pairs(game.forces) do
  if debug_utils then log(string.format("[set_enemy_force_cease_fire]: force[]='%s'", type(force))) end
  if force ~= enemy_force then
    force.set_cease_fire(enemy_force, cease_fire)
    enemy_force.set_cease_fire(force, cease_fire)
  end
end

if debug_utils then log("[set_enemy_force_cease_fire]: EXIT!") end
end

-- Set cease_fire status for all forces and friend = true for all biter forces.
---@param enemy_force LuaForce
---@param cease_fire boolean
util.set_enemy_force_diplomacy = function(enemy_force, cease_fire)

debug_utils = true

if debug_utils then log(string.format("[set_enemy_force_diplomacy]: enemy_force[]='%s',cease_fire='%s'", type(enemy_force), cease_fire)) end
if type(cease_fire) ~= "boolean" then
  error(string.format("cease_fire[]='%s' is not of expected type 'boolean'", type(cease_fire)))
end

for _, force in pairs(game.forces) do
  if debug_utils then log(string.format("[set_enemy_force_diplomacy]: force[]='%s'", type(force))) end
  if force.ai_controllable then
    force.set_friend(enemy_force, true)
    enemy_force.set_friend(force, true)
  end
end

util.set_enemy_force_cease_fire(enemy_force, cease_fire)

if debug_utils then log("[set_enemy_force_diplomacy]: EXIT!") end
end

-- Setups configured enemy force and returns it
---@return LuaForce
local function setup_enemy_force()
  ---@type LuaForce
  if debug_utils then log("[setup_enemy_force]: CALLED!") end
  local enemy_force = game.forces["AbandonedRuins:enemy"] or game.create_force("AbandonedRuins:enemy")

  if debug_utils then log(string.format("[setup_enemy_force]: Setting enemy_force='%s' ...", enemy_force)) end
  util.set_enemy_force_diplomacy(enemy_force, false)
  storage.enemy_force = enemy_force

  if debug_utils then log(string.format("[setup_enemy_force]: enemy_force[]='%s' - EXIT!", type(enemy_force))) end
  return enemy_force
end

-- Safely returns "cached" enemy force or sets it up if not present
---@return LuaForce
util.get_enemy_force = function()
if debug_utils then log("[get_enemy_force]: CALLED!") end
if (storage.enemy_force and storage.enemy_force.valid) then
  if debug_utils then log(string.format("[get_enemy_force]: storage.enemy_force='%s' - EXIT!", storage.enemy_force)) end
  return storage.enemy_force
end

if debug_utils then log("[get_enemy_force]: Invoking setup_enemy_force() - EXIT!") end
return setup_enemy_force()
end

-----------------------


-- "Registers" this ruin set's name to the selection box
---@param name string
---@param is_default boolean
util.register_ruin_set = function(name, is_default)

debug_utils = true


if debug_utils then log(string.format("[register_ruin_set]: name='%s',is_default='%s' - CALLED!", name, is_default)) end
if type(name) ~= "string" then
  error(string.format("name[]='%s' is not expected type 'string'", type(name)))
elseif type(is_default) ~= "boolean" then
  error(string.format("is_default[]='%s' is not expected type 'boolean'", type(is_default)))
end

  -- First get settings
  local set = data.raw["string-setting"][constants.CURRENT_RUIN_SET_KEY]

  -- Add this ruin set's name to it
  table.insert(set.allowed_values, name)

  -- Set it as default
  if is_default then
    set.default_value = name
  end

  if debug_utils then log("[register_ruin_set]: EXIT!") end
end

-----------------------


-- Returns "unknown" if optional (but recommended) table key `name` isn't found or otherwise it returns that key's value
---@param ruin Ruin
---@return string
util.get_ruin_name = function(ruin)

debug_utils = true


if debug_utils then log(string.format("[get_ruin_name]: ruin[]='%s' - CALLED!", type(ruin))) end
if type(ruin) ~= "table" then
  error(string.format("ruin[]='%s' is not of expected type 'table'", type(ruin)))
end

local name = "unknown"

if type(ruin.name) == "string" then
  if debug_utils then log(string.format("[get_ruin_name]: Setting ruin.name='%s' ...", ruin.name)) end
  name = ruin.name
end

if debug_utils then log(string.format("[get_ruin_name]: name='%s' - EXIT!", type(name))) end
return name
end

-- Outputs game message, if `game` is populated, otherwise it will be logged
---@param message string Message to be printed out or logged
util.output_message = function(message)
if debug_utils then log(string.format("[output_message]: message='%s' - CALLED!", message)) end
if type(message) ~= "string" then
  error(string.format("message[]='%s' is not of expected type 'string'", type(message)))
end

if game then
  game.print(message)
else
  log(message)
end

if debug_utils then log("[output_message]: EXIT!") end
end

-----------------------


-- Checks if given value is found in list
---@param list {} A list of values
---@param value any Any value to be found in list
---@return found bool
util.list_contains = function (list, value)

debug_utils = true


if debug_utils then log(string.format("[list_contains]: list[]='%s',value[]='%s' - CALLED!", type(list), type(value))) end
local found = false

for i=1, #list do
  if list[i] == value then
    if debug_utils then log(string.format("[list_contains]: value[]='%s' was found at i=%d - BREAK!", type(value), i)) end
    found = true
    break
  end
end

if debug_utils then log(string.format("[list_contains]: found=%s - EXIT!", found)) end
return found
end

-----------------------

-- Compares tables (recursive)
---@param a table a
---@param b table b
---@param visited table of already visited elements by caller
---@return equal bool
util.deep_equal = function (a, b, visited)
if a == b then return true end
if type(a) ~= type(b) then return false end
if type(a) ~= "table" then return a == b end

debug_utils = true

visited = visited or {}

    -- cycle handling
    if visited[a] and visited[a] == b then
      return true
    end
    visited[a] = b

    -- compare keys in a
    for k, v in pairs(a) do
      if not util.deep_equal(v, b[k], visited) then
        return false
      end
    end

    -- ensure b has no extra keys
    for k in pairs(b) do
      if a[k] == nil then
        return false
      end
    end

    return true
  end

-----------------------


local function indent(level)
  return string.rep("  ", level or 0)
end

local function count_list(t)
  return (type(t) == "table") and #t or 0
end


-- Check if table is a ruin
local function is_ruin(t)

  debug_utils = true

  if type(t) == "table" and (t.entities ~= nil or t.tiles ~= nil or t.items ~= nil) then
    if debug_utils then log(string.format("[is_ruin] TRUE - '%s' is a ruin : found entities or tiles or items ", t.name or type(t))) end
    return true
  else
    if debug_utils then log(string.format("[is_ruin] FALSE - Not a ruin : %s", type(t))) end
    return false
  end
end

-- Check if table is a size wrapper (collection of ruins)
local function is_size_wrapper(t)

  debug_utils = true

  if type(t) == "table" then 

    for k,v in pairs(t) do
      if is_ruin(v) then 
        if debug_utils then log(string.format("[is_size_wrapper] TRUE - '%s' is a size wrapper, it contains a ruin", t.name or type(t))) end
        return true 
      end
    end

    if debug_utils then log(string.format("[is_size_wrapper] FALSE - '%s' is not a size wrapper, it contains no ruin", t.name or type(t))) end
    return false
  end

  if debug_utils then log(string.format("[is_size_wrapper] FALSE - '%s' is not a size wrapper, because not a table", type(t))) end
  return false
end


-- Check if table is a ruinset (collection of size wrappers)
local function is_ruinset(t)

  debug_utils = true

  if type(t) == "table" then 
    for _, k in pairs({"small","medium","large"}) do
      if t[k] then 
        if debug_utils then log(string.format("[is_ruinset] TRUE - '%s' is a ruinset, because it contains a sizewrapper named small/medium/large", t.name or type(t))) end
        return true 
      end
    end

    if debug_utils then log(string.format("[is_ruinset] FALSE - '%s' is not a ruinset, because no suitable sizewrapper", t.name or type(t))) end
    return false

  else
    if debug_utils then log(string.format("[is_ruinset] FALSE - '%s' is not a ruinset, because not a table", type(t))) end
    return false
  end
end





-- pre declaration. this allows call to that function even if implemented lower in the file
local summarize_object = function(...) return nil end

local function summarize_ruin(e, indent_level, opts)
  if indent_level == nil then error("[summarize_ruin] indent_level = '%s'", indent_level) end
  if not opts then error("[summarize_ruin] called without an options structure") end

  debug_utils = true

  local parts = {}

  if e.name then
    table.insert(parts, string.format("'%q'", e.name))
  end
  if e.entities     then table.insert(parts, count_list(e.entities) .. " entities") end
  if e.tiles        then table.insert(parts, count_list(e.tiles) .. " tiles") end
  if e.items        then table.insert(parts, count_list(e.items) .. " items") end
  if e.decoratives  then table.insert(parts, count_list(e.decoratives) .. " decoratives") end

  -- -- append foreign elements using serpent.block (shallow)
  -- for k, v in pairs(e) do
  --   if k ~= "name" and k ~= "entities" and k ~= "tiles" and k ~= "items" and k ~= "decoratives" then
  --     table.insert(parts, string.format("%s=%s", k, serpent.block(v, {maxlevel=1, comment=false})))
  --   end
  -- end

  local foreign_keys = {}
  for k, _ in pairs(e) do
    if k ~= "name" and k ~= "entities" and k ~= "tiles" and k ~= "items" and k ~= "decoratives" then
      table.insert(foreign_keys, tostring(k))
    end
  end
  if #foreign_keys > 0 then
    table.insert(parts, "<" .. table.concat(foreign_keys, ", ") .. ">")
  end

  local out = "{ " .. table.concat(parts, ", ") .. " }"

  if debug_utils then log(string.format("[summarize_ruin] would return '%s' - SERPENT =\n%s", out, serpent.block(e))) end
  return out
end



local function summarize_size_wrapper(t, key, indent_level, opts)
  if indent_level == nil then error("[summarize_size_wrapper] indent_level = nil") end
  if not opts then error("[summarize_size_wrapper] called without options") end

  if debug_utils then log(string.format("[summarize_size_wrapper] ENTER key=%s indent=%s verbose=%s", tostring(key), tostring(indent_level), tostring(opts.verbose))) end
  debug_utils = true
  key = key or "wrapper"

  if not opts.verbose then
    if debug_utils then log(string.format("[summarize_size_wrapper] verbose=false, returning empty display for size wrapper")) end
    return ""
  end

  -- Separate named vs anonymous entries internally
  local named_entries = {}
  local anon_entries = {}

  for k,v in pairs(t) do
    if type(k) == "number" then
      table.insert(anon_entries, v)
    else
      named_entries[k] = v
    end
  end

  local out = {}

  -- Print named entries first
  if opts.verbose then
    for k,v in pairs(named_entries) do
      local count = #v
      if debug_utils then log(string.format("[summarize_size_wrapper]: named entry key=%s type(v)=%s #v=%d", k, type(v), #v)) end
      table.insert(out, string.format("%s%s[%d] = {", indent(indent_level), k, count))
      for i, ruin in ipairs(v) do
        local my_indent = indent(indent_level + 1)
        local ruin_summary = summarize_ruin(ruin, indent_level + 1, opts)
        local comma = (i < #v and "," or "")
        table.insert(out, my_indent .. ruin_summary .. comma)
      end
      table.insert(out, indent(indent_level) .. "}")
    end

    -- Merge all anonymous entries under single label
    if #anon_entries > 0 then
      local count = #anon_entries
      table.insert(out, string.format("%sanonymous[%d] = {", indent(indent_level), count))
      for i, ruin in ipairs(anon_entries) do
        local my_indent = indent(indent_level + 1)
        local ruin_summary = summarize_ruin(ruin, indent_level + 1, opts)
        local comma = (i < #anon_entries and "," or "")
        table.insert(out, my_indent .. ruin_summary .. comma)
      end
      table.insert(out, indent(indent_level) .. "}")
    end
  else
    -- Non-verbose: nothing displayed under ruins
    return ""
  end

  if debug_utils then log(string.format("[summarize_size_wrapper] RETURNING lines=%d", #out)) end
  return table.concat(out, "\n")
end

local function summarize_ruinset(obj, indent_level, opts)
  if indent_level == nil then error("[summarize_ruinset] indent_level = nil") end
  if not opts then error("[summarize_ruinset] called without options") end

  if debug_utils then log(string.format("[summarize_ruinset] ENTER indent=%s verbose=%s", tostring(indent_level), tostring(opts.verbose))) end
  debug_utils = true

  local out = {}
  local counts = {}
  local anon_count = 0

  -- Count named/anonymous size wrappers
  for k,v in pairs(obj) do
    if type(k) == "number" then
      anon_count = anon_count + 1
    elseif type(v) == "table" then
      counts[#counts + 1] = string.format("%s=%d", k, #v)
    end
  end
  if anon_count > 0 then
    counts[#counts + 1] = string.format("anonymous=%d", anon_count)
  end

  -- Always display summary line
  table.insert(out, indent(indent_level) .. "-- #" .. table.concat(counts, ", "))

  if opts.verbose then
    table.insert(out, indent(indent_level) .. "{")
    for k,v in pairs(obj) do
      if type(v) == "table" then
        table.insert(out, summarize_object(v, indent_level + 1, opts))
      end
    end
    table.insert(out, indent(indent_level) .. "}")
  end

  if debug_utils then log(string.format("[summarize_ruinset] RETURNING lines=%d", #out)) end
  return table.concat(out, "\n")
end



local function sanitize_table(t)
    local copy = {}
    local issues_found = 0

    for k,v in pairs(t) do

        if type(k) ~= "string" and type(k) ~= "number" then
            log(string.format("[sanitize_table]WARN: key issue #%i in table -\nPROBLEM (k<%s> => v<%s>) is ('%s' => '%s')", issues_found, type(k), type(v), serpent.block(k), serpent.block(v)))
            log(string.format("[sanitize_table]WARN: COPY so far is ", serpent.block(copy)))
            log(string.format("[sanitize_table]WARN: FULL data is ", serpent.block(t)))
            issues_found = issues_found+1
        end

        if type(v) == "table" then
            copy[k] = sanitize_table(v)
        elseif type(v) == "function" or type(v) == "thread" or type(v) == "userdata" then
            log(string.format("[sanitize_table]WARN: value issue #i in table -\nPROBLEM (k<%s> => v<%s>) is ('%s' => '%s')", issues_found, type(k), type(v), serpent.block(k), serpent.block(v)))
            log(string.format("[sanitize_table]WARN: COPY so far is ", serpent.block(copy)))
            log(string.format("[sanitize_table]WARN: FULL data is ", serpent.block(t)))
            issues_found = issues_found+1

            log(string.format("[sanitize_table]WARN: Going on anyway "))
            copy[k] = v
        else
            copy[k] = v
        end
    end

    if issues_found > 0 then
      log(string.format("[sanitize_table]PROCESSED WITH %i issues", issues_found))
    end
    return copy
end




local function summarize_foreign(obj, indent_level, opts)
  if indent_level == nil then error("[summarize_foreign] indent_level = nil") end
  if not opts then error("[summarize_foreign] called without options") end
  local out = {}
  local keypart = ""

  -- -- if debug_utils then
  --   obj = sanitize_table(obj)
  -- -- end


  if debug_utils then log(string.format("[summarize_foreign] ENTER obj_type=%s indent=%s - SERPENT=%s", type(obj), tostring(indent_level), serpent.block(obj))) end



  table.insert(out, indent(indent_level) .. "{")

  for k,v in pairs(obj) do
    keypart = (type(k) == "string") and k .. " = " or ""
    local my_indent = indent(indent_level+1)

    if debug_utils then log(string.format("[summarize_foreign] will call summarize_object from %s", serpent.block(v))) end
    local my_summary = summarize_object(v, indent_level+1, opts)

    if my_summary == nil then
      if debug_utils then log(string.format("[summarize_foreign]WARN:  summarize_object returned nil from %s", serpent.block(v))) end
      my_summary = "<nil>"
    end
    if debug_utils then log(string.format("[summarize_foreign] will cat '%s', '%s', '%s'", tostring(my_indent), tostring(keypart), tostring(my_summary))) end
    table.insert(out, my_indent .. keypart .. my_summary .. ",")
  end

  if #out > 1 then
    out[#out] = out[#out]:gsub(",$", "") -- remove trailing comma
  end

  table.insert(out, indent(indent_level) .. "}")
  if debug_utils then log(string.format("[summarize_foreign] RETURNING lines=%d\n%s", #out, table.concat(out, "\n") )) end
  return table.concat(out, "\n")
end

local function summarize_superset(obj, indent_level, opts)

  local all_ruinsets = true

  for _,v in pairs(obj) do
    if not is_ruinset(v) then
      all_ruinsets = false
      break
    end
  end

  if all_ruinsets then
    if debug_utils then log(string.format("[summarize_superset] TABLE OF RUINSETS detected, using superset-style summarization")) end
    result = summarize_foreign(obj, indent_level, opts)
    if result == nil then
      if debug_utils then log(string.format("[summarize_superset] TABLE OF RUINSETS returns nil? INPUT was %s", serpent.block(obj))) end
      result = "<nil>"
    end

  else
    if debug_utils then log(string.format("[summarize_object] MIXED TABLE detected, using FOREIGN summarization")) end
    result = summarize_foreign(obj, indent_level, opts)
    if result == nil then
      if debug_utils then log(string.format("[summarize_object] MIXED TABLE/FOREIGN returns nil? INPUT was %s", serpent.block(obj))) end
      result = "<nil>"
    end
  end

  return result
end


local function summarize_object(obj, indent_level, opts)
  if debug_utils then log(string.format("[summarize_object] ENTER obj_type=%s indent=%s verbose=%s", type(obj), tostring(indent_level), opts.verbose)) end
  if indent_level == nil then error("[summarize_object] indent_level = nil") end
  if not opts then error("[summarize_object] called without options") end

  

  if debug_utils then log(string.format("[summarize_object] ENTER (%s, %i, verbose=%s) - INPUT IS ", 
    type(obj), indent_level, opts.verbose, serpent.block(obj))) end

  local result

  if is_ruin(obj) then
    result = summarize_ruin(obj, indent_level, opts)
    if result == nil then
      if debug_utils then log(string.format("[summarize_object] RUIN PATH returns nil? INPUT was %s", serpent.block(obj))) end
      result = "<nil>"
    end

  elseif is_size_wrapper(obj) then
    result = summarize_size_wrapper(obj, nil, indent_level, opts)
    if result == nil then
      if debug_utils then log(string.format("[summarize_object] SZ PATH returns nil? INPUT was %s", serpent.block(obj))) end
      result = "<nil>"
    end

  elseif is_ruinset(obj) then
    result = summarize_ruinset(obj, indent_level, opts)
    if result == nil then
      if debug_utils then log(string.format("[summarize_object] RS PATH returns nil? INPUT was %s", serpent.block(obj))) end
      result = "<nil>"
    end


  elseif type(obj) == "table" then

    -- local count = 0
    -- for _ in pairs(obj) do
    --   count = count+1
    --   break
    -- end

    -- if count == 0 then
    if next(obj) then
      result = summarize_superset(obj, indent_level, opts)
      if result == nil then
        if debug_utils then log(string.format("[summarize_object] RS PATH returns nil? INPUT was %s", serpent.block(obj))) end
      end
    else
      result = "{}"
      if debug_utils then log(string.format("[summarize_object] EMPTY TABLE . Will return static '{}'")) end
    end
  else
    result = tostring(obj)
    if result == nil then
      if debug_utils then log(string.format("[summarize_object] TOSTRING PATH returns nil? INPUT was %s", serpent.block(obj))) end
      result = "<nil>"
    end

  end

  if debug_utils then log(string.format("[summarize_object] RETURNING type=%s value='%s'", type(result), tostring(result) )) end
  return result or tostring(result)
end




-----------------------


--[[ 
Builds a printable string summing up a ruins table content
Unified Ruin/Size-wrapper/Ruinset/Collection formatter
Rules:
- ruins: contain at least one of entities, tiles, items, decoratives
- size wrappers: collection of ruins, keyed or anonymous
- ruinsets: collection of size wrappers, at least one small/medium/large
- collections of ruinsets: printed as lists/dicts
- foreign elements: printed top-level only
- indentation depends on nesting level
--]]
---@param tbl table to be printed
---@param opts {} options. {indent_index=<int root indentation level or 0>, verbose=<true to print each ruin>}
---@return string printable description
util.dump_ruin_set = function(tbl, opts)
  opts = opts or {}
  local callee_opts = 
  {
    verbose = opts.verbose or false,
  }
  local indent_level = opts.indent_index or 0


  debug_utils = true

  local out = summarize_object(tbl, indent_level, callee_opts)

  if debug_utils then log(string.format("[dump_ruin_set] (<serpent>, {indent_index=%s, verbose=%s}) RETURNING <DUMP>\n<SERPENT>=%s\n\n<DUMP>=\n%s\n", 
    opts.indent_index, 
    opts.verbose, 
    serpent.block(tbl),
    out)) end

  return out
end


-----------------------

return util
