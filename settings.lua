local constants = require("lua/constants")

data:extend({
  {
    type = "bool-setting",
    name = "ruins-enemy-not-cease-fire",
    setting_type = "runtime-global",
    default_value = true,
    order = "a",
  },{
    type = "bool-setting",
    name = constants.ENABLE_DEBUG_LOG_KEY,
    setting_type = "runtime-global",
    default_value = false,
    order = "aa",
  },{
    type = "bool-setting",
    name = constants.ENABLE_DEBUG_UTILS_KEY,
    setting_type = "runtime-global",
    default_value = false,
    order = "ab",
  },{
    type = "bool-setting",
    name = constants.ENABLE_DEBUG_ON_TICK_KEY,
    setting_type = "runtime-global",
    default_value = false,
    order = "ac",
  },{
    type = "string-setting",
    name = constants.CURRENT_RUIN_SET_KEY,
    setting_type = "runtime-global",
    allowed_values = {constants.NONE, constants.GLOBAL_RUINSET_NAME},
    default_value = constants.GLOBAL_RUINSET_NAME,
    order = "b",
  },{
    type = "int-setting",
    name = "ruins-min-distance-from-spawn",   -- in tiles
    setting_type = "runtime-global",
    default_value = 10,
    minimum_value = 10,
    maximum_value = 1000000,
    order = "ba",
  },{
    type = "int-setting",
    name = constants.SPAWN_TICK_SECONDS_KEY,
    setting_type = "runtime-global",
    default_value = 10,
    minimum_value = 1,
    maximum_value = 20,
    order = "bb",
  },{
    type = "double-setting",
    name = "ruins-small-ruin-chance",   -- per chunk
    setting_type = "runtime-global",
    default_value = 0.7,
    minimum_value = 0.0,
    maximum_value = 1.0,
    order = "c",
  },{
    type = "double-setting",
    name = "ruins-medium-ruin-chance",  -- per chunk
    setting_type = "runtime-global",
    default_value = 0.3,
    minimum_value = 0.0,
    maximum_value = 1.0,
    order = "ca",
  },{
    type = "double-setting",
    name = "ruins-large-ruin-chance",   -- per chunk
    setting_type = "runtime-global",
    default_value = 0.2,
    minimum_value = 0.0,
    maximum_value = 1.0,
    order = "cb",
  }
})
