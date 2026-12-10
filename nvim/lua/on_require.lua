-- on_require(name, fn): runs fn(module) the first time `require(name)` loads it, whoever requires it
-- (a keymap, a :Command of the plugin's own, another plugin), before that require returns. For a
-- plugin's setup() to run on first use, not at startup.
--
-- fn may require `name` again (e.g. setup() calling require(name) itself): the module is already in
-- package.loaded by then.
return function(name, fn)
  if package.loaded[name] then
    fn(package.loaded[name])
    return
  end
  package.preload[name] = function(...)
    package.preload[name] = nil
    -- the module itself, from the next searchers (vim.loader's, the runtimepath's)
    local loader
    for i = 2, #package.loaders do
      local found = package.loaders[i](name)
      if type(found) == "function" then
        loader = found
        break
      end
    end
    if not loader then
      error("module '" .. name .. "' not found", 2)
    end
    local mod = loader(...)
    if mod == nil then
      mod = true
    end
    package.loaded[name] = mod
    fn(mod)
    return mod
  end
end
