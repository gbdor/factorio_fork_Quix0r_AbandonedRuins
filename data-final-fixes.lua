
local ruinpacks_known = {
  {"AbandonedRuins-base" = { version="0.1.5", testFilePath="__AbandonedRuins-base__"}},
  {"FortressRuins" = "1.1.1"},
  {"gbdRuins" = "0.3.0"},
  {"OldAbandonedSettlements" = "1.0.5"},
  {"realistic-ruins-updated" = "0.1.1"},
  {"Silly-AbandonedRuins-2-0" = "0.3.0"},
  -- {"" = ""},
}



local setting_template = 
  {
    type = "number-setting",
    name = "ruins-ruinpack-weight-",
    setting_type = "runtime-global",
    order = "a",
    default_value = 0,
    min_value = 0,
    -- max_value = 1,
  }


local extra_settings = {}

for modname, v in ruinpacks_known do
  -- TODO find the right syntax
  if require(v) ~= nil then
    -- ruinpacks_loaded[#ruinpacks_loaded+1] = modname
    local cur_settings = setting_template
    cur_settings.name = cur_settings.name .. modname
    extra_settings[#extra_settings+1] = cur_settings
  end  
end



data:extend(extra_settings)